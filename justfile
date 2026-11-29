test:
    gleam test

check:
    gleam check

format:
    gleam format src test
    nix fmt
