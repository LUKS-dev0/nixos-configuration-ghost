{
  description = "Host-interchangeable NixOS & Home-Manager configuration.";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
    };
  };

  outputs = {
    self,
    nixpkgs,
    home-manager,
    nixvim,
    ...
  } @ inputs: let
    lib = nixpkgs.lib;

    hosts = {
      desktop = {
        system = "x86_64-linux";
        username = "user";
        formFactor = "desktop"; # "desktop" | "laptop" | "server"
        gpu = "amd"; # "amd" | "intel" | "nvidia" | "none"
        network = {
          ip = "dhcp"; # "dhcp" or static IP like "192.168.1.50"
          # Required only when ip != "dhcp":
          # interface = "enp4s0";
          # prefixLength = 24;
          # gateway = "192.168.1.1";
          # Internal resolver first (internal.lan zone), public as fallback.
          dns = ["192.168.30.2"];
          #
        };
        monitors = [
          {
            name = "DP-2";
            mode = "2560x1440@165";
            position = "1920x0";
            scale = 1;
            primary = true;
            wallpaper = "/home/user/.config/nixos/home/resources/wallpapers/cyber-monochrome.png";
            fitMode = "cover";
          }
          {
            name = "HDMI-A-1";
            mode = "1920x1080@144";
            position = "0x0";
            scale = 1;
            primary = false;
            wallpaper = "/home/user/.config/nixos/home/resources/wallpapers/cyber-monochrome.png";
            fitMode = "cover";
          }
        ];
      };
      server = {
        system = "x86_64-linux";
        username = "user";
        formFactor = "server";
        gpu = "none";
        network = {
          ip = "192.168.30.2";
          interface = "enp1s0";
          prefixLength = 24;
          gateway = "192.168.30.1";
          dns = ["192.168.30.2" "1.1.1.1"];
        };
        # Automatically sets up a reverse proxy and a static DNS record
        services = {
          navidrome = {
            subdomain = "music";
            upstream = "127.0.0.1";
            port = 4533;
            websockets = true;
          };
        };
      };

      laptop = {
        system = "x86_64-linux";
        username = "user";
        formFactor = "laptop";
        # Laptop: integrated Intel GPU only (no discrete GPU)
        gpu = "intel";
        network = {
          ip = "dhcp";
        };
        monitors = [
          {
            name = "eDP-1";
            mode = "1920x1080@60";
            position = "0x0";
            scale = 1;
            primary = true;
            wallpaper = "/home/user/.config/nixos/home/resources/wallpapers/cyber-monochrome.png";
            fitMode = "cover";
          }
        ];
      };
    };

    enabledHosts = lib.filterAttrs (_: host: host.enable or true) hosts;

    # All enabled hosts with their names attached, passed via specialArgs so
    # modules (e.g. DNS record generation) can see the whole fleet.
    namedHosts = lib.mapAttrs (name: host: host // {hostName = name;}) enabledHosts;

    # Workaround: hyprland links lua5.5 while libinput's lua-plugins link
    # lua5.4 -> two conflicting liblua runtimes in one process -> segfault.
    # Disable libinput's Lua plugins (unused by Hyprland) until nixpkgs fixes it.
    # Scoped to the Hyprland stack (aquamarine also links libinput): overriding
    # libinput globally breaks every other consumer's binary-cache hit (e.g.
    # waybar), forcing source builds and their flaky test suites.
    overlay = final: prev: let
      libinput-nolua = prev.libinput.override {luaSupport = false;};
      aquamarine-nolua = prev.aquamarine.override {libinput = libinput-nolua;};
    in {
      aquamarine = aquamarine-nolua;
      hyprland = prev.hyprland.override {
        libinput = libinput-nolua;
        aquamarine = aquamarine-nolua;
      };

      # Pin llama.cpp to b13689 (Muse Glimmer 1.5 support, PR #35153; nixpkgs 1.1.1 is build 12977).
      llama-cpp = prev.llama-cpp.overrideAttrs (old: {
        version = "unstable-b13689";
        src = prev.fetchFromGitHub {
          owner = "ggml-org";
          repo = "llama.cpp";
          rev = "b13689";
          hash = "sha256-eAjA4A0XVn/oatwZmQ5KxBnj4ilv/Nu3rODgQooyIGc=";
        };
        npmDepsHash = "sha256-DTRhawes52okfj8z8F5fhrU7KeAOUoxyAcb1xaaRyiw=";
      });
      llama-cpp-rocm = prev.llama-cpp-rocm.overrideAttrs (old: {
        version = "unstable-b13689";
        src = final.llama-cpp.src;
        npmDepsHash = "sha256-DTRhawes52okfj8z8F5fhrU7KeAOUoxyAcb1xaaRyiw=";
      });
    };
  in {
    nixosConfigurations = lib.mapAttrs (name: host:
      nixpkgs.lib.nixosSystem {
        system = host.system;
        specialArgs = {
          inherit inputs;
          host = host // {hostName = name;};
          hosts = namedHosts;
        };
        modules = [
          ./hosts/${name}/system.nix
          {nixpkgs.overlays = [overlay];}
        ];
      })
    enabledHosts;

    homeConfigurations = lib.mapAttrs' (name: host:
      lib.nameValuePair "${host.username}@${name}" (home-manager.lib.homeManagerConfiguration {
        pkgs = inputs.nixpkgs.legacyPackages.${host.system};
        modules = [
          ./hosts/${name}/home.nix
          {nixpkgs.overlays = [overlay];}
        ];
        extraSpecialArgs = {
          inherit inputs;
          host = host // {hostName = name;};
        };
      }))
    enabledHosts;

    # Makes sure 'nix build, nix run, etc...' can be run
    packages.x86_64-linux.default =
      self.homeConfigurations."${hosts.desktop.username}@desktop".activationPackage;
  };
}
