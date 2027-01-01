{osConfig, ...}: {
  programs.ghostty = {
    enable = true;
    systemd.enable = false;
    installBatSyntax = false;
    settings.font-family = builtins.head osConfig.fonts.fontconfig.defaultFonts.monospace;
  };

  catppuccin.ghostty = {
    enable = true;
    flavor = "mocha";
  };
}
