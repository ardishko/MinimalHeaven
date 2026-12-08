{
  pkgs,
  config,
  lib,
  hostname,
  ...
}:
let
  userName =
    if (config.networking.hostName == "ShadowMoses") then
      "vaporsnake"
    else if (config.networking.hostName == "BigShell") then
      "liquid"
    else if (config.networking.hostName == "Tanker") then
      "raiden"
    else if (config.networking.hostName == "jd" || config.networking.hostName == "theseus") then
      "snake"
    else if (config.networking.hostName == "Kamurocho") then
      "majima"
    else
      "user";
in
{
  # Define a user account. Don't forget to set a password by creating an encrypted file at the relevant location.
  users = {
    users.${userName} = {
      isNormalUser = true;
      description = "${userName}";
      extraGroups = [
        "networkmanager"
        "wheel"
      ]
      ++ (lib.lists.optionals (hostname == "theseus" || hostname == "jd") [
        "media"
      ]);
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIB+YmOI3ghmwubdv08MANYcWLI1dJkWCSiH/KDJS8M1r ShadowMoses"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEvV7byL8EY/6ncuaG4pJwy4yMnCYRFip2KgPL3jsuzE BigShell"
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDl3UJ5bNa9MhOnPjj9scraJcvqy8+/NMk1I/s/duhKQ Tanker"
      ];
      shell = pkgs.zsh;
      ignoreShellProgramCheck = true;
    };
  };
  environment.shells = [ pkgs.zsh ];
}
