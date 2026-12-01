use std::io::Cursor;

use poseidon_harness::{check_driver, format_state, parse_state, serve};

#[test]
fn protocol_rejects_a_short_line() {
    assert!(parse_state("00").is_none());
}

#[test]
fn reference_driver_satisfies_the_checker() {
    let bin = env!("CARGO_BIN_EXE_harness");
    let report = check_driver(&format!("{bin} serve")).expect("checker");
    assert_eq!(report.permutations, 8);
}

#[test]
fn checker_rejects_a_wrong_answer() {
    let zeros = ["0000000000000000"; 12].join(" ");
    // Stay open and answer. A command that prints once and exits races the
    // first write and dies with a broken pipe before the mismatch is checked.
    let command = format!("while IFS= read -r _line; do printf '%s\\n' '{zeros}'; done");
    let err = check_driver(&command).expect_err("wrong answer");
    assert!(err.contains("mismatch"), "{err}");
}

#[test]
fn serve_writes_one_line() {
    let zero = "0000000000000000 ".repeat(11) + "0000000000000000";
    let mut out = Vec::new();
    serve(Cursor::new(zero.clone() + "\n"), &mut out).unwrap();
    let line = String::from_utf8(out).unwrap();
    let state = parse_state(line.trim()).unwrap();
    assert_eq!(format_state(&state), line.trim());
    assert_ne!(line.trim(), zero);
}
