# User settings for Linux (NixOS) hosts; applied with the NixOS rebuild.
# Linux-only user packages would go in ./packages.nix (none needed yet).
{ ... }:
{
  imports = [ ../common ];

  # Reference the existing private key; never copy it into this repository.
  home.file.".ssh/config".text = ''
    Host github.com
      HostName github.com
      User git
      IdentityFile ~/.ssh/id_ed25519
      IdentitiesOnly yes
  '';
}
