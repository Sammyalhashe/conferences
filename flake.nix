{
  description = "A flake that generates pdfs from my conference notes";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:

    with flake-utils.lib;
    eachSystem allSystems (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        packages = {
          cppnow2026 = pkgs.stdenvNoCC.mkDerivation rec {
            name = "cppnow2026";
            src = self;
            buildInputs = with pkgs; [
              coreutils
              pandoc
              texliveSmall
            ];
            phases = [
              "unpackPhase"
              "buildPhase"
              "installPhase"
            ];
            buildPhase = ''
              export PATH="${pkgs.lib.makeBinPath buildInputs}";
              mkdir cppnow2026_pdf;
              for file in c++now2026/*; do
                pandoc -f markdown -t pdf "$file" -o "cppnow2026_pdf/$(basename "''${file%.*}").pdf"
                echo "cppnow2026_pdf/$(basename "''${file%.*}").pdf"
              done
            '';
            installPhase = ''
              mkdir -p $out
              for file in cppnow2026_pdf/*; do
                cp "$file" "$out/$(basename "$file")"
              done
            '';
          };
        };
      }
    );
}
