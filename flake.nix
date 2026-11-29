{
  description = "jcsure, an RFC 8785 library.";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      beamPackages = pkgs.beam.packages.erlang_28;
    in
    {
      packages.${system}.default = pkgs.callPackage ./package.nix {
        inherit beamPackages;
        inherit (beamPackages) rebar3;
        inherit (pkgs) gleam;
      };

      devShells.${system}.default = pkgs.mkShell {
        packages = [
          pkgs.gleam
          beamPackages.erlang
          pkgs.just
          pkgs.pre-commit
          pkgs.nixfmt
        ];
        shellHook = ''
          if top="$(git rev-parse --show-toplevel 2>/dev/null)"; then
            export GIT_CEILING_DIRECTORIES="$top/build''${GIT_CEILING_DIRECTORIES:+:$GIT_CEILING_DIRECTORIES}"
          fi
        '';
      };

      formatter.${system} = pkgs.nixfmt;
    };
}
