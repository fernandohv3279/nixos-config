{
  description = "fer's NixOS config";

  inputs = {
    # Rolling NixOS. Exact versions are pinned in flake.lock;
    # update everything with: nix flake update
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # User config (dotfiles). Its master branch tracks nixos-unstable, and it uses our nixpkgs.
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Always-current Claude Code builds (nixpkgs lags behind).
    # Update just this with: nix flake update claude-code
    claude-code.url = "github:sadjow/claude-code-nix";
  };

  outputs = { nixpkgs, home-manager, claude-code, ... }: {
    # "nixos" = this machine's hostname, so `nixos-rebuild --flake .` picks it automatically.
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./hosts/laptop/configuration.nix

        home-manager.nixosModules.home-manager
        {
          home-manager.useGlobalPkgs = true;    # use the system's nixpkgs (and allowUnfree)
          home-manager.useUserPackages = true;  # install user packages via the system profile
          home-manager.backupFileExtension = "hm-backup";  # rename existing dotfiles instead of failing
          home-manager.extraSpecialArgs = { inherit claude-code; };
          home-manager.users.fer = import ./home.nix;
        }
      ];
    };
  };
}
