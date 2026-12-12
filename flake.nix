{
  description = "fer's NixOS config";

  inputs = {
    # Stable NixOS release. Exact version is pinned in flake.lock;
    # update with: nix flake update
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
  };

  outputs = { nixpkgs, ... }: {
    # "nixos" = this machine's hostname, so `nixos-rebuild --flake .` picks it automatically.
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [ ./hosts/laptop/configuration.nix ];
    };
  };
}
