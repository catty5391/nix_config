{osConfig, ...}: {
  programs.alacritty = {
    enable = true;
  };

  programs.alacritty.settings = {
    font = {
      normal.family = builtins.head osConfig.fonts.fontconfig.defaultFonts.monospace;
      normal.style = "Regular";
      size = 18;
    };
  };

  catppuccin.alacritty = {
    enable = true;
    flavor = "mocha";
  };
}
