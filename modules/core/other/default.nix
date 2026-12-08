{ inputs, lib, hostname, ... }:
{
  imports = [
    ./environment
    ./nix
    ./nixpkgs
    ./impermanence.nix
    ./locales.nix
    ./mainUser.nix
  ]
  ++ (lib.lists.optionals (hostname == "Tanker") [
    ./jovian.nix
  ]);
}
