test:
    gleam run -m birdie

check:
    gleam check

format:
    gleam format src test
    nix fmt
