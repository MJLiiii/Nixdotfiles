# PostgreSQL 18, available only on localhost.
{ pkgs, ... }:
{
  services.postgresql = {
    enable = true;
    package = pkgs.postgresql_18;
    settings.listen_addresses = "localhost";
  };
}
