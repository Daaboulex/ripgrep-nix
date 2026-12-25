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
            pkgs.runCommand "ripgrep-smoke" { nativeBuildInputs = [ self'.packages.default ]; }
              ''
                printf 'abc\nbcd\n(a(aa)aa)\n' >text
                [ "$(rg --line-number '^b.d$' text)" = "2:bcd" ]
                [ "$(rg --line-number --pcre2 '\((a*|(?R))*\)' text)" = "3:(a(aa)aa)" ]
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
