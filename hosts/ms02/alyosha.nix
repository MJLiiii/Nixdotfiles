# Alyosha, the chat assistant, running in its own container on ms02.
{ inputs, ... }:
{
  imports = [ inputs.alyosha.nixosModules.container ];

  services.alyosha = {
    enable = true;
    owner = "mjli";
    externalInterface = "enp4s0";
    memoryMax = "12G";
    telegram.enable = true;
    qq.enable = true;
    nameservers = [
      "62.179.104.196"
      "213.46.228.196"
    ];
    # Alyosha's settings, as /etc/alyosha/config.toml in the
    # container. No secrets here: set those with `alyosha secret set`.
    settings = {
      timezone = "Europe/Amsterdam";
      model = {
        provider = "chatgpt";
        api = "codex";
        name = "gpt-6.2-sol";
        effort = "high";
      };
      gateway.url = "http://127.0.0.1:18787";
      # Voice messages and videos' sound, through GPROXY with an
      # OpenAI API key; `alyosha gateway login` sets the key.
      media.transcribe_provider = "openai";
      approvals.timeout_minutes = 60;
      telegram.owner_id = 5140983864;
      qq = {
        app_id = "1906536497";
        owner_openid = "D455BF5FF898E3AA17124665509E0B1F";
        trusted_groups = {
          dev = "12D5F61BED16A072D96DB3D9E04A7B3D";
          friends = "B86A3AA0965D904AA2E84A3F28C1F469";
        };
      };
      guest.mcp_servers = [ "search" ];
      mcp.servers = {
        schedule.command = "alyosha-schedule";
        search = {
          command = "open-websearch";
          tools = [ "search" ];
          env = {
            MODE = "stdio";
            SEARCH_MODE = "request";
            DEFAULT_SEARCH_ENGINE = "duckduckgo";
            ALLOWED_SEARCH_ENGINES = "bing,duckduckgo,brave,startpage,baidu";
            MCP_TOOL_FETCH_WEB_NAME = "<disabled>";
            MCP_TOOL_FETCH_GITHUB_NAME = "<disabled>";
            MCP_TOOL_FETCH_CSDN_NAME = "<disabled>";
            MCP_TOOL_FETCH_JUEJIN_NAME = "<disabled>";
            MCP_TOOL_FETCH_LINUXDO_NAME = "<disabled>";
          };
        };
        chromium = {
          command = "playwright-mcp";
          args = [
            "--headless"
            "--isolated"
            "--no-webmcp"
            "--sandbox"
            "--output-dir"
            "/tmp/alyosha-playwright"
          ];
          tools = [
            "browser_navigate"
            "browser_navigate_back"
            "browser_snapshot"
            "browser_click"
            "browser_type"
            "browser_fill_form"
            "browser_press_key"
            "browser_select_option"
            "browser_wait_for"
          ];
        };
      };
    };
  };
}
