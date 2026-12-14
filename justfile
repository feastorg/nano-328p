# nano-dev-boards task runner

set dotenv-load := false

# kicad-cli to run. For a Flatpak KiCad:
#   KICAD_CLI="flatpak run --command=kicad-cli org.kicad.KiCad" just check
kicad_cli := env("KICAD_CLI", "kicad-cli")

# Show available recipes
default:
    @just --list

# ERC and DRC on the boards in testing; fails on any error-level violation
check: (board "nano_original") (board "nano_shield")

# ERC and DRC on one board, e.g. `just board nano_every`
board name: (erc name) (drc name)

# ERC on one board; report in build/<name>-erc.rpt
erc name:
    mkdir -p build
    {{kicad_cli}} sch erc --severity-error --exit-code-violations -o build/{{name}}-erc.rpt {{name}}/{{name}}.kicad_sch

# DRC with schematic parity on one board; report in build/<name>-drc.rpt
drc name:
    mkdir -p build
    {{kicad_cli}} pcb drc --schematic-parity --severity-error --exit-code-violations -o build/{{name}}-drc.rpt {{name}}/{{name}}.kicad_pcb

# Remove reports
clean:
    rm -rf build
