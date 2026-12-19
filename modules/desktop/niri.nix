{ pkgs, inputs, config, ... }:

{
  programs.niri.enable = true;

  # Portals for screenshare
  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [ 
      xdg-desktop-portal-gtk 
      xdg-desktop-portal-gnome
    ];
    config = { 
      niri = { 
        default = [ "gnome" "gtk" ];
        "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];
      };
    };
  };

  environment.systemPackages = with pkgs; [
    xwayland-satellite
    fuzzel
    pavucontrol
    wl-clipboard
    xdg-utils
  ];

  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
  };

  services.greetd = {
    enable = true;
    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd niri-session";
        user = "champi";
      };
    };
  };

  # Niri configuration (home manager)
  home-manager.users.champi = {
    home.packages = [ pkgs.quickshell ];

    xdg.configFile."quickshell/gray-overlay/shell.qml".text = ''
      import QtQuick
      import Quickshell
      import Quickshell.Wayland

      ShellRoot {
        Variants {
          model: Quickshell.screens

          delegate: PanelWindow {
            required property var modelData
            screen: modelData
            color: "transparent"
            mask: Region {}

            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "gray-overlay"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            WlrLayershell.exclusionMode: ExclusionMode.Ignore

            anchors {
              top: true
              bottom: true
              left: true
              right: true
            }
          }
        }
      }
    '';

    xdg.configFile."niri/config.kdl".text = ''
      prefer-no-csd

      // Startup
      spawn-at-startup "xwayland-satellite"
      spawn-at-startup "noctalia-shell"
 
      // Allows notification actions from noctalia
      debug {
        honor-xdg-activation-with-invalid-serial
      }

      // Set the overview wallpaper on the backdrop
      layer-rule {
        match namespace="^noctalia-overview*"
        place-within-backdrop true
      }

      // Desaturate the whole screen while the grayscale overlay is running
      layer-rule {
        match namespace="^gray-overlay$"
        background-effect {
          xray false
          blur false
          saturation 0
        }
      }

      // Input
      input {
        keyboard { 
          xkb { 
            layout "es" 
          } 
        }
        touchpad {
          tap
          dwt
        }
	mouse {
          accel-profile "flat"
          accel-speed 0.0
        }
        focus-follows-mouse
      }

      // Cursor settings
      cursor {
        xcursor-theme "breeze_cursors"
	xcursor-size 48

        hide-when-typing
      }
      
      // Disable hot corner
      gestures {
        hot-corners {
          off
	}
      }
      
      // Output
      output "DP-2" {
        mode "3440x1440@180.000"
        scale 1.0
        transform "normal"
        position x=0 y=0
      }
      
      // Layout
      layout {
        gaps 8
        center-focused-column "never"
        default-column-width { proportion 0.33333; }
        
        focus-ring {
          width 2
          active-color "#7fc8ff"
          inactive-color "#505050"
        }
      }

      // Set transparency rules
      window-rule {
          // When window is unfocused
          match is-active=false
          opacity 0.95
      }
      
      // Screenshot path
      screenshot-path "~/Pictures/screenshots/Screenshots from %Y-%m-%d_%H-%M-%S.png"
      
      // Binds
      binds {
        Alt+Shift+I { show-hotkey-overlay; }
        
        // Terminal and launcher
        Alt+Return { spawn "alacritty"; }
        Alt+D { spawn "fuzzel"; }

        // System control
        Alt+Shift+P { power-off-monitors; }
        Alt+Shift+G { spawn-sh "${pkgs.procps}/bin/pkill -f -- '/bin/quickshell -c [g]ray-overlay' || ${pkgs.quickshell}/bin/qs -c gray-overlay"; }
        
        // Window actions
        Alt+Q { close-window; }
        Alt+F { maximize-column; }
        Alt+Shift+F { fullscreen-window; }
        Alt+O { toggle-overview; }
        Alt+C { center-column; }

	Alt+1 { set-column-width "33.3%"; }
	Alt+2 { set-column-width "50%"; }
	Alt+3 { set-column-width "66.67%"; }
	Alt+5 { set-column-width "74.4%"; }

        Alt+N { set-column-width "-10%"; }
        Alt+M { set-column-width "+10%"; }
        Alt+Ctrl+N { set-window-height "-10%"; }
        Alt+Ctrl+M { set-window-height "+10%"; }

        // Focus navigation
        Alt+H { focus-column-left; }
        Alt+J { focus-window-down; }
        Alt+K { focus-window-up; }
        Alt+L { focus-column-right; }
        Alt+Left { focus-column-left; }
        Alt+Down { focus-window-down; }
        Alt+Up { focus-window-up; }
        Alt+Right { focus-column-right; }

        // Move windows
        Alt+Shift+H { move-column-left; }
        Alt+Shift+J { move-window-down; }
        Alt+Shift+K { move-window-up; }
        Alt+Shift+L { move-column-right; }
        Alt+Shift+Left { move-column-left; }
        Alt+Shift+Down { move-window-down; }
        Alt+Shift+Up { move-window-up; }
        Alt+Shift+Right { move-column-right; }

        Alt+Shift+N { consume-or-expel-window-left; }
        Alt+Shift+M { consume-or-expel-window-right; }

        // Monitors navigation
        Alt+Ctrl+H { focus-monitor-left; }
        Alt+Ctrl+J { focus-monitor-down; }
        Alt+Ctrl+K { focus-monitor-up; }
        Alt+Ctrl+L { focus-monitor-right; }
        Alt+Ctrl+Left { focus-monitor-left; }
        Alt+Ctrl+Down { focus-monitor-down; }
        Alt+Ctrl+Up { focus-monitor-up; }
        Alt+Ctrl+Right { focus-monitor-right; }
       
        // Move window to monitor
        Alt+Shift+Ctrl+H { move-window-to-monitor-left; }
        Alt+Shift+Ctrl+J { move-window-to-monitor-down; }
        Alt+Shift+Ctrl+K { move-window-to-monitor-up; }
        Alt+Shift+Ctrl+L { move-window-to-monitor-right; }
        Alt+Shift+Ctrl+Left { move-window-to-monitor-left; }
        Alt+Shift+Ctrl+Down { move-window-to-monitor-down; }
        Alt+Shift+Ctrl+Up { move-window-to-monitor-up; }
        Alt+Shift+Ctrl+Right { move-window-to-monitor-right; }

        // Workspaces
        Alt+U { focus-workspace-down; } 
        Alt+I { focus-workspace-up; }
        Alt+Ctrl+U { move-window-to-workspace-down; }
        Alt+Ctrl+I { move-window-to-workspace-up; }

        // Mouse scroll
        Alt+WheelScrollDown { focus-workspace-down; }
        Alt+WheelScrollUp { focus-workspace-up; }
        Alt+Shift+WheelScrollDown { move-window-to-workspace-down; }
        Alt+Shift+WheelScrollUp { move-window-to-workspace-up; }

        // Volume controls
        Super+O { spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "0.1+" "-l" "1.0"; }
        Super+I { spawn "wpctl" "set-volume" "@DEFAULT_AUDIO_SINK@" "0.1-"; }
        Super+P { spawn "wpctl" "set-mute" "@DEFAULT_AUDIO_SOURCE@" "toggle"; }
        // Super+P { spawn "wpctl" "set-mute" "@DEFAULT_AUDIO_SINK@" "toggle"; }

        // Media controls
        XF86AudioPlay { spawn "playerctl" "play-pause"; }
        XF86AudioNext { spawn "playerctl" "next"; } 
        XF86AudioPrev { spawn "playerctl" "previous"; }

        // Brightness Controls
        XF86MonBrightnessUp { spawn "brightnessctl" "set" "+10%"; }
        XF86MonBrightnessDown { spawn "brightnessctl" "set" "10%-"; }

        // Screenshots
        Alt+Shift+S { screenshot; }
        Alt+Ctrl+S { screenshot-screen; }

      }
    '';
  };

}
