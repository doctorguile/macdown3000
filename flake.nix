{
  description = "MacDown 3000 development environment";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "aarch64-darwin" "x86_64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      devShells = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.mkShell {
            buildInputs = with pkgs; [
              git
              ruby
              bundler
              cocoapods
            ];

            shellHook = ''
              echo "MacDown 3000 dev environment"
              echo "Ruby: $(ruby --version)"
              echo "Bundler: $(bundler --version)"
            '';
          };
        });
    };
}
