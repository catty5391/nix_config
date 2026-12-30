{
  inputs,
  pkgs,
  ...
}: let
  inherit (inputs) babry;
  inherit (pkgs.stdenv.hostPlatform) system;
  testFonts = pkgs.makeFontsConf {
    fontDirectories = [pkgs.dejavu_fonts pkgs.noto-fonts-cjk-serif];
  };
in {
  imports = [babry.nixosModules.default];

  programs.babry = {
    enable = true;
    package = babry.packages.${system}.default.overrideAttrs (old: {
      # Babry 0.8.1 links against XCB but omits it from its build inputs.
      buildInputs = old.buildInputs ++ [babry.inputs.nixpkgs.legacyPackages.${system}.libxcb];

      # The font tests use fc-list and fc-match inside the build sandbox.
      nativeCheckInputs = (old.nativeCheckInputs or []) ++ [pkgs.fontconfig];
      preCheck = (old.preCheck or "") + ''
        export FONTCONFIG_FILE=${testFonts}
      '';
    });
  };

  environment.systemPackages = with pkgs; [
    wl-clipboard
    libnotify
  ];
}
