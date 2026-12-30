{
  description = "Nix flake for ripgrep — fast recursive grep replacement";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    std = {
      url = "github:Daaboulex/nix-packaging-standard/release";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.git-hooks.follows = "git-hooks";
    };
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      imports = [ inputs.std.flakeModules.base ];

      perSystem =
        { pkgs, self', ... }:
        {
          packages.default = pkgs.callPackage ./package.nix { };

          checks.smoke =
            pkgs.runCommand "ripgrep-smoke"
              {
                nativeBuildInputs = [
                  pkgs.brotli
                  pkgs.lz4
                  pkgs.zstd
                ];
              }
              ''
                rg=${self'.packages.default}/bin/rg
                printf 'abc\nbcd\n(a(aa)aa)\n' >text
                [ "$($rg --line-number '^b.d$' text)" = "2:bcd" ]
                [ "$($rg --line-number --pcre2 '\((a*|(?R))*\)' text)" = "3:(a(aa)aa)" ]

                gzip --keep text
                bzip2 --keep text
                xz --keep text
                lz4 -q text text.lz4
                brotli --keep text
                zstd -q text
                for file in text.*; do
                  if [ "$(PATH= $rg --search-zip --no-filename '^b.d$' "$file")" != bcd ]; then
                    echo "rg --search-zip finds nothing in $file with nothing on PATH"
                    exit 1
                  fi
                done
                for file in man/man1/rg.1.gz bash-completion/completions/rg.bash \
                  fish/vendor_completions.d/rg.fish zsh/site-functions/_rg; do
                  if [ ! -s "${self'.packages.default}/share/$file" ]; then
                    echo "the package has no share/$file"
                    exit 1
                  fi
                done
                touch "$out"
              '';
        };

      flake.overlays.default = final: _prev: {
        ripgrep-nix = final.callPackage ./package.nix { };
      };
    };
}
