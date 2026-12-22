# ms02: what the Zosima agent (github.com/MJLiiii/Zosima) needs from the system.
{
  # Access to the models. It keeps the sign-ins in /var/lib/cliproxyapi and is
  # reachable only from this machine, with the key below.
  services.cliproxyapi = {
    enable = true;
    settings = {
      server.host = "127.0.0.1";
      access.api-keys = [ { _secret = "/home/mjli/.config/zosima/gateway-key"; } ];
      # DeepSeek, with an API key. It speaks the same format as Codex.
      api-keys.codex = [
        {
          name = "deepseek";
          base-url = "https://api.deepseek.com";
          keys = [ { api-key._secret = "/home/mjli/.config/zosima/deepseek-key"; } ];
          models =
            map
              (name: {
                inherit name;
                alias = name;
                is-compat = true; # Send its reasoning back, which it requires.
              })
              [
                "deepseek-v4-pro"
                "deepseek-flash"
              ];
        }
      ];
      # Do not download a web page for managing it.
      management.disable-control-panel = true;
      # Do not pretend to be OpenAI's own Codex program.
      upstream.codex.disable-codex-cloaking = true;
      # Do not add an image generation tool to every request.
      multimedia.disable-image-generation = "passthrough";
      # Zosima retries failed requests itself.
      routing.retry.request-retry = 0;
      routing.cooldown.transient-error-cooldown-seconds = -1;
    };
  };

  # The history. Zosima writes it as the database user "zosima". Plain `psql
  # zosima` uses the user "mjli", which may only read.
  services.postgresql = {
    ensureDatabases = [ "zosima" ];
    ensureUsers = [
      {
        name = "zosima";
        ensureDBOwnership = true;
      }
      { name = "mjli"; }
    ];
    authentication = "local zosima zosima peer map=zosima";
    identMap = "zosima mjli zosima";
  };
}
