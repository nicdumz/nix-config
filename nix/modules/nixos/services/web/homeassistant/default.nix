{
  config,
  lib,
  namespace,
  ...
}:
let
  cfg = config.${namespace}.homeassistant;
in
{
  options.${namespace}.homeassistant = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Homeassistant";
    };
  };
  config = lib.mkIf cfg.enable {
    services.home-assistant = {
      enable = true;
      config = {
        default_config = { };
        api = { };
        # Since HA 2026.8 the http integration is configured from the UI (Settings > System >
        # Network). This block is imported into .storage on first start and is otherwise
        # deprecated (stops working in 2027.2); remove it once the import has happened.
        http = {
          use_x_forwarded_for = true;
          trusted_proxies = [ "127.0.0.1" ];
        };
      };
      extraPackages =
        python3Packages: with python3Packages; [
          gtts
          pyoverkiz
        ];
    };

    ${namespace} = {
      motd.systemdServices = [ "home-assistant" ];
      # HA's default port; no longer exposed by the module since http moved to the UI.
      traefik.webservices.homeassistant.port = 8123;
      persistence.directories = [
        {
          directory = config.services.home-assistant.configDir;
          user = config.users.users.hass.name;
          inherit (config.users.users.hass) group;
        }
      ];
    };
  };
}
