{
  config,
  lib,
  ...
}: {
  # Zed Editor
  home.file.".config/zed/settings.json".text = ''
    {
      "$schema": "https://zed.dev/schema/settings.json",

      // Extensions
      "auto_install_extensions": {
        "one-dark-pro-max": true,
        "material-icon-theme": true
      },

      // Appearance
      "theme": {
        "mode": "dark",
        "light": "One Light",
        "dark": "One Dark Pro Glass"
      },
      "icon_theme": "Material Icon Theme",

      // Typography
      "ui_font_family": "SF Pro Display",
      "ui_font_size": 15,
      "ui_font_weight": 400,

      "buffer_font_family": "Liga SFMono Nerd Font",
      "buffer_font_size": 14,
      "buffer_font_weight": 400,
      "buffer_line_height": "standard",

      "agent_ui_font_family": "SF Pro Display",
      "agent_ui_font_size": 14,
      "agent_buffer_font_family": "Liga SFMono Nerd Font",
      "agent_buffer_font_size": 13,

      // Editor
      "vim_mode": true,
      "relative_line_numbers": "enabled",
      "soft_wrap": "none",
      "show_whitespaces": "selection",
      "show_wrap_guides": true,
      "format_on_save": "off",
      "autosave": "on_focus_change",

      // Interface
      "tab_bar": {
        "show": true,
        "show_nav_history_buttons": false
      },
      "toolbar": {
        "breadcrumbs": true
      },
      "minimap": {
        "show": "never"
      },

      // Terminal
      "terminal": {
        "font_family": "Liga SFMono Nerd Font",
        "font_size": 13,
        "line_height": "standard",
        "blinking": "off"
      },

      // AI Agent
      "agent": {
        "enabled": true,
        "button": true,
        "dock": "right",
        "default_width": 480,
        // "default_model": {
        //   "provider": "copilot_chat",
        //   "model": "claude-haiku-4.5"
        // },
        "model_parameters": []
      }
    }
  '';

  # Keybindings
  home.file.".config/zed/keymap.json".text = ''
    [
      {
        "context": "Workspace",
        "bindings": {
          "ctrl-shift-a": "editor::SelectAll"
        }
      },
      {
        "context": "Editor",
        "bindings": {
          "ctrl-shift-v": "editor::Paste",
          "ctrl-shift-a": "editor::SelectAll"
        }
      },
      {
        "context": "Editor && vim_mode == insert",
        "bindings": {}
      }
    ]
  '';
}
