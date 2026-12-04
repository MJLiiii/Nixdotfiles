# GUI apps stay in Homebrew but are declared here. Command-line tools come
# from Nix (home/common.nix and home/darwin.nix).
# cleanup = "none" leaves undeclared Homebrew packages alone; switch to
# "uninstall" once this list is complete to make it the single source of truth.
{ ... }:
{
  homebrew = {
    enable = true;
    onActivation.cleanup = "none";
    taps = [
      "nikitabobko/tap"
      "darrylmorley/whatcable"
    ];
    # No formulae: every command-line tool comes from Nix.
    brews = [ ];
    casks = [
      "nikitabobko/tap/aerospace"
      "darrylmorley/whatcable/whatcable"
      "antigravity"
      "antigravity-ide"
      "betterdisplay"
      "chatgpt"
      "claude"
      "clion"
      "dash@6"
      "discord"
      "displaylink"
      "downie"
      "ghostty"
      "google-chrome"
      "google-drive"
      "istat-menus"
      "latest"
      "localsend"
      "mactex"
      "miktex-console"
      "mos"
      "movist-pro"
      "notion"
      "obsidian"
      "opencode-desktop"
      "orbstack"
      "pearcleaner"
      "qspace-pro"
      "qt-creator"
      "slack"
      "spotify"
      "telegram"
      "visual-studio-code"
      "zed"
      "zoom"
      "zotero"
      "zulip"
      "microsoft-teams"
    ];
  };
}
