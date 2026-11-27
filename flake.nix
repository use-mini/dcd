{
  description = "A Dynamic Change Directory (dcd)";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };
        dcd = pkgs.stdenv.mkDerivation {
          pname = "dcd";
          version = "0.1.0";
          src = ./.;
          nativeBuildInputs = [ pkgs.zig_0_16 ];
          dontConfigure = true;
          buildPhase = ''
            zig build install \
              --prefix $out \
              -Doptimize=ReleaseSafe \
              --global-cache-dir $(mktemp -d)
            mkdir -p $out/share/bash-completion/completions
            $out/bin/dcd completions bash > $out/share/bash-completion/completions/dcd
          '';
          dontInstall = true;
        };
        dc = pkgs.runCommand "dc" { } ''
          mkdir -p $out/bin
          ln -s ${dcd}/bin/dcd $out/bin/dc
          mkdir -p $out/share/bash-completion/completions
          $out/bin/dc completions bash > $out/share/bash-completion/completions/dc
        '';
      in
      {
        packages.default = dcd;
        packages.dcd = dcd;
        packages.dc = dc;

        devShells.default = pkgs.mkShell {
          buildInputs = [
            pkgs.nixfmt
            pkgs.zig_0_16
            pkgs.zls_0_16
          ];
        };
      }
    );
}
