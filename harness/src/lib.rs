//! Shared by the simulator and the board check.
//!
//! A driver speaks one permutation per line: 12 canonical field elements as
//! lowercase hex, separated by single spaces. The response is the same shape.

use std::io::{BufRead, Write};
use std::process::{Command, Stdio};
use std::time::Instant;

use poseidon_reference::{
    conformance_vectors, INITIAL_RC, INTERNAL_RC, MATRIX_DIAG, TERMINAL_RC, WIDTH,
};

pub fn format_state(state: &[u64; WIDTH]) -> String {
    state
        .iter()
        .map(|limb| format!("{limb:016x}"))
        .collect::<Vec<_>>()
        .join(" ")
}

pub fn parse_state(line: &str) -> Option<[u64; WIDTH]> {
    let words: Vec<&str> = line.split(' ').collect();
    if words.len() != WIDTH {
        return None;
    }
    let mut state = [0u64; WIDTH];
    for (slot, word) in state.iter_mut().zip(words) {
        if word.len() != 16
            || !word
                .chars()
                .all(|c| c.is_ascii_hexdigit() && !c.is_ascii_uppercase())
        {
            return None;
        }
        *slot = u64::from_str_radix(word, 16).ok()?;
    }
    Some(state)
}

pub fn constants_sv() -> String {
    let mut out = String::from("// Generated from the Rust reference. Do not edit.\n");
    out.push_str(&index_fn("internal_rc", &INTERNAL_RC));
    out.push_str(&index_fn("matrix_diag", &MATRIX_DIAG));
    out.push_str(&round_fn("initial_rc", &INITIAL_RC));
    out.push_str(&round_fn("terminal_rc", &TERMINAL_RC));
    out
}

fn index_fn(name: &str, values: &[u64]) -> String {
    let mut out = format!("function automatic logic [63:0] {name}(input integer i);\n  case (i)\n");
    for (i, value) in values.iter().enumerate() {
        out.push_str(&format!("    {i}: {name} = 64'h{value:016x};\n"));
    }
    out.push_str(&format!(
        "    default: begin $error(\"constant index\"); {name} = 64'h0; end\n  endcase\nendfunction\n"
    ));
    out
}

fn round_fn(name: &str, rounds: &[[u64; WIDTH]; 4]) -> String {
    let mut out = format!("function automatic logic [63:0] {name}(input integer round, input integer i);\n  case (round * 12 + i)\n");
    for (round, row) in rounds.iter().enumerate() {
        for (i, value) in row.iter().enumerate() {
            let index = round * 12 + i;
            out.push_str(&format!("    {index}: {name} = 64'h{value:016x};\n"));
        }
    }
    out.push_str(&format!(
        "    default: begin $error(\"constant index\"); {name} = 64'h0; end\n  endcase\nendfunction\n"
    ));
    out
}

pub fn vectors_sv() -> String {
    let vectors = conformance_vectors();
    let mut out = format!("localparam NVEC = {};\n", vectors.len());
    out.push_str(&format!(
        "reg [63:0] vec_in [0:{}][0:11];\n",
        vectors.len() - 1
    ));
    out.push_str(&format!(
        "reg [63:0] vec_out [0:{}][0:11];\n",
        vectors.len() - 1
    ));
    out.push_str("initial begin\n");
    for (v, (input, output)) in vectors.iter().enumerate() {
        for i in 0..WIDTH {
            out.push_str(&format!(
                "  vec_in[{v}][{i}] = 64'h{val:016x};\n",
                val = input[i]
            ));
            out.push_str(&format!(
                "  vec_out[{v}][{i}] = 64'h{val:016x};\n",
                val = output[i]
            ));
        }
    }
    out.push_str("end\n");
    out
}

#[derive(Debug)]
pub struct BoardReport {
    pub permutations: usize,
    pub seconds: f64,
}

/// Drive `command` with the conformance vectors and check every answer.
pub fn check_driver(command: &str) -> Result<BoardReport, String> {
    let mut child = Command::new("sh")
        .arg("-c")
        .arg(command)
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::inherit())
        .spawn()
        .map_err(|err| format!("spawn driver: {err}"))?;
    let mut stdin = child.stdin.take().unwrap();
    let stdout = child.stdout.take().unwrap();
    let mut lines = std::io::BufReader::new(stdout).lines();
    let vectors = conformance_vectors();
    let started = Instant::now();
    for (index, (input, expect)) in vectors.iter().enumerate() {
        writeln!(stdin, "{}", format_state(input))
            .map_err(|err| format!("write vector {index}: {err}"))?;
        let _ = stdin.flush();
        let line = lines
            .next()
            .ok_or_else(|| format!("driver closed before vector {index}"))?
            .map_err(|err| format!("read vector {index}: {err}"))?;
        let got = parse_state(line.trim())
            .ok_or_else(|| format!("vector {index}: malformed answer `{line}`"))?;
        if got != *expect {
            return Err(format!("vector {index}: hash mismatch"));
        }
    }
    drop(stdin);
    let seconds = started.elapsed().as_secs_f64();
    let status = child.wait().map_err(|err| format!("wait driver: {err}"))?;
    if !status.success() {
        return Err(format!("driver exited {status}"));
    }
    Ok(BoardReport {
        permutations: vectors.len(),
        seconds,
    })
}

/// Reference driver used to test the checker. Not a substitute for the FPGA.
pub fn serve<R: BufRead, W: Write>(input: R, mut output: W) -> Result<(), String> {
    for (index, line) in input.lines().enumerate() {
        let line = line.map_err(|err| format!("read {index}: {err}"))?;
        if line.is_empty() {
            continue;
        }
        let state =
            parse_state(&line).ok_or_else(|| format!("line {index}: malformed `{line}`"))?;
        let result = poseidon_reference::permute(&state);
        writeln!(output, "{}", format_state(&result))
            .map_err(|err| format!("write {index}: {err}"))?;
    }
    Ok(())
}
