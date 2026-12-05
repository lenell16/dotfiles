{
  description = "Alonzo's darwin system";

  # Only nix-darwin is left: macOS settings, fonts, Touch ID sudo, DNS and the
  # login shell. Packages, CLIs and user configs are in bootstrap/ (mise).

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nix-darwin = {
      url = "github:lnl7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nix-darwin,
      ...
    }@inputs:
    let
      system = "aarch64-darwin";

      nixpkgsConfig = {
        allowUnsupportedSystem = true;
        allowUnfree = true;
        allowBroken = true;
        allowInsecure = true;
        input-fonts.acceptLicense = true;
      };

      mkPkgs =
        system:
        import inputs.nixpkgs {
          inherit system;
          config = nixpkgsConfig;
        };

      forAllSystems =
        f:
        inputs.nixpkgs.lib.genAttrs [ system ] (
          system:
          f {
            pkgs = mkPkgs system;
          }
        );
    in
    {
      # Formatter output for `nix fmt`
      formatter = forAllSystems ({ pkgs }: pkgs.nixfmt);

      # Development shell for `nix develop`
      devShells = forAllSystems (
        { pkgs }:
        {
          default = pkgs.mkShell {
            nativeBuildInputs = with pkgs; [
              nixfmt
              nix-tree
              nix-info
            ];
            shellHook = ''
              echo "🚀 Dotfiles development environment"
              echo "Available commands:"
              echo "  nix fmt     - Format all Nix files"
              echo "  nix-tree    - Explore dependency tree"
              echo "  nix-info -m - System info"
            '';
          };
        }
      );

      darwinConfigurations = {
        "ZoBookPro" = nix-darwin.lib.darwinSystem {
          inherit system;
          pkgs = mkPkgs system;
          modules = [
            ./darwin/darwin.nix
            {
              nixpkgs.config = nixpkgsConfig;
              users.users.alonzothomas.home = "/Users/alonzothomas";
            }
          ];
          specialArgs = { inherit inputs; };
        };
      };
    };
}
