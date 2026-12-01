use std::env;
use std::fs;
use std::io::{self, BufReader};
use std::process::ExitCode;

use poseidon_harness::{check_driver, constants_sv, serve, vectors_sv};

fn main() -> ExitCode {
    let mut args = env::args().skip(1);
    match args.next().as_deref() {
        Some("vectors") => {
            let path = args.next().unwrap_or_else(|| usage());
            fs::write(&path, vectors_sv()).unwrap_or_else(|err| fail(&format!("{path}: {err}")));
        }
        Some("constants") => {
            let flag = args.next().unwrap_or_else(|| usage());
            let path = args.next().unwrap_or_else(|| usage());
            let text = constants_sv();
            if flag == "--check" {
                let found =
                    fs::read_to_string(&path).unwrap_or_else(|err| fail(&format!("{path}: {err}")));
                if found != text {
                    fail("submission/poseidon2_const.svh does not match the reference");
                }
            } else if flag == "--write" {
                fs::write(&path, text).unwrap_or_else(|err| fail(&format!("{path}: {err}")));
            } else {
                usage();
            }
        }
        Some("serve") => {
            if let Err(err) = serve(BufReader::new(io::stdin()), io::stdout()) {
                fail(&err);
            }
        }
        Some("board") => {
            let command = env::var("POSEIDON_BOARD_CMD").unwrap_or_else(|_| {
                fail("POSEIDON_BOARD_CMD is unset. Point it at the host program that loads the AFI and speaks the permutation protocol.")
            });
            match check_driver(&command) {
                Ok(report) => {
                    let rate = report.permutations as f64 / report.seconds.max(1e-9);
                    println!(
                        "board ok: {} permutations in {:.3} s ({:.0} /s)",
                        report.permutations, report.seconds, rate
                    );
                }
                Err(err) => fail(&err),
            }
        }
        _ => usage(),
    }
    ExitCode::SUCCESS
}

fn usage() -> ! {
    eprintln!(
        "usage:\n  harness vectors <file>\n  harness constants --check|--write <file>\n  harness serve\n  harness board"
    );
    std::process::exit(2);
}

fn fail(message: &str) -> ! {
    eprintln!("{message}");
    std::process::exit(1);
}
