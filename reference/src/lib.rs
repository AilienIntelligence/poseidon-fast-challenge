//! Quantus Poseidon2 over Goldilocks, width 12.
//!
//! The permutation and the sponge match `qp-poseidon`: rate 8, capacity 4,
//! padding `1, 0, 0, ...`, digest the first 4 state elements. Field elements
//! are canonical `u64` values in `0..P`.

mod constants;

pub use constants::{INITIAL_RC, INTERNAL_RC, MATRIX_DIAG, TERMINAL_RC};

pub const P: u64 = 0xFFFF_FFFF_0000_0001;
pub const WIDTH: usize = 12;
pub const RATE: usize = 8;
pub const DIGEST: usize = 4;

/// Reduce a nonnegative integer modulo `P`.
pub fn canonical(mut x: u128) -> u64 {
    // 2^64 ≡ 2^32 - 1 (mod P), so fold the high half until it fits in 64 bits.
    for _ in 0..6 {
        let hi = x >> 64;
        if hi == 0 {
            break;
        }
        let lo = u128::from(x as u64);
        x = lo + hi * u128::from(0xFFFF_FFFFu32);
    }
    while x >= u128::from(P) {
        x -= u128::from(P);
    }
    x as u64
}

pub fn add(a: u64, b: u64) -> u64 {
    let sum = u128::from(a) + u128::from(b);
    if sum >= u128::from(P) {
        (sum - u128::from(P)) as u64
    } else {
        sum as u64
    }
}

pub fn mul(a: u64, b: u64) -> u64 {
    canonical(u128::from(a) * u128::from(b))
}

fn exp7(x: u64) -> u64 {
    let x2 = mul(x, x);
    let x4 = mul(x2, x2);
    let x3 = mul(x2, x);
    mul(x3, x4)
}

fn mat4(x: &mut [u64; 4]) {
    let t01 = add(x[0], x[1]);
    let t23 = add(x[2], x[3]);
    let t0123 = add(t01, t23);
    let t01123 = add(t0123, x[1]);
    let t01233 = add(t0123, x[3]);
    x[3] = add(t01233, add(x[0], x[0]));
    x[1] = add(t01123, add(x[2], x[2]));
    x[0] = add(t01123, t01);
    x[2] = add(t01233, t23);
}

fn external_linear(state: &mut [u64; WIDTH]) {
    for chunk in 0..3 {
        let i = chunk * 4;
        let mut block = [state[i], state[i + 1], state[i + 2], state[i + 3]];
        mat4(&mut block);
        state[i..i + 4].copy_from_slice(&block);
    }
    let mut sums = [0u64; 4];
    for k in 0..4 {
        sums[k] = add(add(state[k], state[k + 4]), state[k + 8]);
    }
    for i in 0..WIDTH {
        state[i] = add(state[i], sums[i % 4]);
    }
}

fn external_round(state: &mut [u64; WIDTH], rc: &[u64; WIDTH]) {
    for i in 0..WIDTH {
        state[i] = exp7(add(state[i], rc[i]));
    }
    external_linear(state);
}

fn internal_round(state: &mut [u64; WIDTH], rc: u64) {
    state[0] = exp7(add(state[0], rc));
    let mut sum = 0u64;
    for limb in *state {
        sum = add(sum, limb);
    }
    for i in 0..WIDTH {
        state[i] = add(sum, mul(state[i], MATRIX_DIAG[i]));
    }
}

pub fn permute(state: &[u64; WIDTH]) -> [u64; WIDTH] {
    let mut state = state.map(|limb| canonical(u128::from(limb)));
    external_linear(&mut state);
    for rc in &INITIAL_RC {
        external_round(&mut state, rc);
    }
    for &rc in &INTERNAL_RC {
        internal_round(&mut state, rc);
    }
    for rc in &TERMINAL_RC {
        external_round(&mut state, rc);
    }
    state
}

/// Sponge hash of field elements. Padding is a 1 followed by zeros to the rate.
pub fn hash_felts(input: &[u64]) -> [u64; DIGEST] {
    let mut state = [0u64; WIDTH];
    let mut buf = [0u64; RATE];
    let mut len = 0usize;
    let push = |felt: u64, state: &mut [u64; WIDTH], buf: &mut [u64; RATE], len: &mut usize| {
        buf[*len] = canonical(u128::from(felt));
        *len += 1;
        if *len == RATE {
            for i in 0..RATE {
                state[i] = add(state[i], buf[i]);
            }
            *state = permute(state);
            *buf = [0; RATE];
            *len = 0;
        }
    };
    for &felt in input {
        push(felt, &mut state, &mut buf, &mut len);
    }
    push(1, &mut state, &mut buf, &mut len);
    while len != 0 {
        push(0, &mut state, &mut buf, &mut len);
    }
    [state[0], state[1], state[2], state[3]]
}

/// Fixed vectors the simulator and the board check both use.
pub fn conformance_vectors() -> Vec<([u64; WIDTH], [u64; WIDTH])> {
    let mut out = Vec::new();
    let mut push = |state: [u64; WIDTH]| out.push((state, permute(&state)));
    push([0; WIDTH]);
    let mut one = [0; WIDTH];
    one[0] = 1;
    push(one);
    let mut seed = 0x3141_5926_5358_9793u64;
    for _ in 0..6 {
        let mut state = [0; WIDTH];
        for limb in &mut state {
            seed ^= seed << 13;
            seed ^= seed >> 7;
            seed ^= seed << 17;
            *limb = canonical(u128::from(seed));
        }
        push(state);
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn zero_permutation_matches_qp_poseidon() {
        let got = permute(&[0; WIDTH]);
        let expect = [
            0xc9bc9432e1686884,
            0x03ecbab0dcdd2189,
            0x5e7ac885b3dc1215,
            0x6ac07513801d191f,
            0xca5c593fb184dcfc,
            0x414dec5f3e455287,
            0x1a17df170127ae41,
            0xe7e592bd0af9b0a5,
            0xc71a9b27edc66a4c,
            0x2728671759ac43c2,
            0xb9969c20f7f672f9,
            0xc5140b586823b92f,
        ];
        assert_eq!(got, expect);
    }

    #[test]
    fn empty_hash_is_the_padded_permutation() {
        let mut state = [0; WIDTH];
        state[0] = 1;
        let perm = permute(&state);
        assert_eq!(hash_felts(&[]), perm[..DIGEST]);
        assert_eq!(
            hash_felts(&[]),
            [
                0x5ba48280c9d2721c,
                0xf4d36fc08bc59df4,
                0x674292bca35a15a5,
                0x349bd5cd5c73a3fe,
            ]
        );
    }

    #[test]
    fn hash_of_three_matches_qp_poseidon() {
        assert_eq!(
            hash_felts(&[1, 2, 3]),
            [
                0xb0d2371f1ddc88f4,
                0x41adc2727b76c663,
                0x076570a6abe280f2,
                0xafdb7a0f206d7070,
            ]
        );
    }

    #[test]
    fn field_edges() {
        assert_eq!(add(P - 1, 1), 0);
        assert_eq!(add(P - 1, 2), 1);
        assert_eq!(
            mul(P - 1, P - 1),
            canonical(u128::from(P - 1) * u128::from(P - 1))
        );
        assert_eq!(mul(0, 123), 0);
        assert_eq!(canonical(u128::from(P) + 5), 5);
    }
}
