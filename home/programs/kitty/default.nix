{...}: {
  programs.kitty = {
    enable = true;

    # Font
    font = {
      name = "Liga SFMono Nerd Font Bold";
      size = 12;
    };

    settings = {
      # Window
      window_padding_width = 8;
      tab_bar_style = "separator";
      background_opacity = 1.0;

      # Behavior
      scrollback_lines = 10000;
      enable_audio_bell = true;

      # Cursor
      cursor_shape = "block";
      cursor_blink_interval = 0;

      # Dracula Deep
      background = "#11111b";
      foreground = "#f8f8f2";

      selection_background = "#44475a";
      selection_foreground = "#ffffff";

      cursor = "#f8f8f2";
      cursor_text_color = "#11111b";
      url_color = "#8be9fd";

      # Tab colors
      active_tab_background = "#bd93f9";
      active_tab_foreground = "#11111b";
      inactive_tab_background = "#1b1d2a";
      inactive_tab_foreground = "#aeb6d9";
      tab_bar_background = "#11111b";

      # Normal ANSI colors
      color0 = "#21222c";
      color1 = "#ff5555";
      color2 = "#50fa7b";
      color3 = "#f1fa8c";
      color4 = "#bd93f9";
      color5 = "#ff79c6";
      color6 = "#8be9fd";
      color7 = "#f8f8f2";

      # Bright ANSI colors
      color8 = "#6272a4";
      color9 = "#ff6e6e";
      color10 = "#69ff94";
      color11 = "#ffffa5";
      color12 = "#d6acff";
      color13 = "#ff92df";
      color14 = "#a4ffff";
      color15 = "#ffffff";
    };
  };
}
