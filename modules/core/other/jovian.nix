{ inputs, ... }:
{
  imports = [ inputs.jovian-nixos.nixosModules.default ];
  # Jovian NixOS options, specific to the deck
  jovian = {
    devices = {
      steamdeck = {
        enable = true;
      };
    };
  };
}
