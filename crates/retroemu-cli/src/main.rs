use std::env;

use retroemu_core::Emulator;


const HELP_STRING: &str = "Usage: cargo run -p retroemu-cli -- <ROM>";

fn main() -> Result<(), Box<dyn std::error::Error>> {
    if env::args().len() != 2{
        println!("{}", HELP_STRING);
        return Ok(());
    }
    let mut emulator = Emulator::new();
    Ok(emulator.step()?)
}
