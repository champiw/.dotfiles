{ config, pkgs, inputs, ... }:

{
  imports = [

    # System hardware
    ./hardware.nix
    ../../modules/hardware/pipewire.nix
    ../../modules/hardware/nvidia-gpu.nix
	../../modules/hardware/maccel.nix

    # Base modules
    ../../modules/base
    
    # Programs
    ../../modules/programs/vencord.nix
    ../../modules/programs/steam.nix
    ../../modules/programs/firefox.nix
    ../../modules/programs/nvim.nix
    ../../modules/programs/vscode.nix
    ../../modules/programs/obsidian.nix
    ../../modules/programs/file-explorer.nix
    ../../modules/programs/yazi.nix
    ../../modules/programs/minecraft.nix
    ../../modules/programs/obs.nix
    ../../modules/programs/jellyfin-tui.nix
    ../../modules/programs/vial.nix
	../../modules/programs/qbittorrent.nix

	../../modules/class/default.nix
	
	../../modules/programs/osu.nix

    ../../modules/programs/alacritty.nix

	# Docker
	../../modules/services/docker.nix

    # Local AI
    ../../modules/ai/default.nix

    # Desktop environment modules
    ../../modules/desktop/niri.nix
    ../../modules/desktop/noctalia.nix
   
    # Network storage mount
    ../../modules/network/network-storage.nix
    
    # Syncthing service
    ../../modules/services/syncthing-client.nix

    # Home manager
    inputs.home-manager.nixosModules.home-manager
  ];
  
  # Activate bluetooth
  hardware.bluetooth.enable = true;

  # Fonts config
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-cjk-serif
  ];
  fonts.fontconfig.defaultFonts.monospace = [ "JetBrains Mono" ];

  # --- Common configs across hosts ---

  # Host config
  networking.hostName = "dopros";
  system.stateVersion = "25.11";

  # Home manager config
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    backupFileExtension = "backup";
    users.champi = {
      home.username = "champi";
      home.homeDirectory = "/home/champi";
      home.stateVersion = "25.11";
    };
  };

  # Host packages
  environment.systemPackages = with pkgs; [
    fastfetch
	libreoffice
	calibre
	tetrio-desktop
	wordcraft
	gridcraft
  ]; 
  
}
