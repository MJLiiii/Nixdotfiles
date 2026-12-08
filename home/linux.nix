# Personal settings for mjli on ms02 (NixOS); applied with the NixOS rebuild.
{ ... }:
{
  imports = [ ./common.nix ];

  home.username = "mjli";
  home.homeDirectory = "/home/mjli";

  home.sessionPath = [
    "$HOME/.cargo/bin" # cargo install
  ];

  # Reference the existing private key; never copy it into this repository.
  home.file.".ssh/config".text = ''
    Host github.com
      HostName github.com
      User git
      IdentityFile ~/.ssh/id_ed25519
      IdentitiesOnly yes
  '';
}
