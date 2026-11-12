{
  description = "NWAFU Typst slide theme";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAll = nixpkgs.lib.genAttrs systems;
    in
    {
      devShells = forAll (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          fonts = with pkgs; [
            roboto
            noto-fonts-cjk-sans-static
            ubuntu-classic
            lmmath
            font-awesome_5
            lxgw-wenkai
            (google-fonts.override { fonts = [ "ZhiMangXing" ]; })
          ];
        in
        {
          default = pkgs.mkShellNoCC {
            packages = with pkgs; [
              typst
              tinymist
              typstyle
              just
              imagemagick
              poppler-utils
              nixfmt
            ];
            TYPST_FONT_PATHS = pkgs.lib.concatMapStringsSep ":" (f: "${f}/share/fonts") fonts;
            TYPST_IGNORE_SYSTEM_FONTS = "true";
          };
        }
      );

      formatter = forAll (system: nixpkgs.legacyPackages.${system}.nixfmt);
    };
}
