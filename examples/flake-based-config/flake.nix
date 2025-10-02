{
  inputs = {
    # Unstable nixpkgs, required for now.
    nixpkgs.url = "github:nixos/nixpkgs";

    # This repository.
    x1e-nixos-config.url = "github:JamiKettunen/x1e-vivobook-nixos-config";
    x1e-nixos-config.inputs.nixpkgs.follows = "nixpkgs";
  };
  outputs =
    {
      self,
      nixpkgs,
      x1e-nixos-config,
    }:
    {
      nixosConfigurations.x1e-vivobook = nixpkgs.lib.nixosSystem {
        modules = [
          x1e-nixos-config.nixosModules.x1e
          {
            networking.hostName = "x1e-vivobook";
            hardware.asus-vivobook-s15.enable = true;

            nixpkgs.hostPlatform.system = "aarch64-linux";

            nixpkgs.config.allowUnfree = true;

            nix = {
              channel.enable = false;
              settings.experimental-features = [
                "nix-command"
                "flakes"
              ];
            };
          }
          ./configuration.nix
        ];
      };
    };
}
