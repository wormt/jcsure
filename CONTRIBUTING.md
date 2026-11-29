# Contribute to jcsure

This page explains how to build and test jcsure

## Build and test

Enter the devshell (`nix develop`) for the pinned Gleam and Erlang/OTP
toolchain, then:

```sh
gleam build
gleam check
gleam test
```

`just test` and `just check` run the same things.

## Code

- Cite the spec where behavior comes from it, by section:
  `// 3.2.2 serialization of primitive data types`.
- Comments say why, not what.

## Commits

Write conventional commits in the form `type: description`
