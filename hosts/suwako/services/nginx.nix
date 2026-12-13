{ conf, config, ... }:
let
  domain = conf.network.addresses.domain.natto;
  rxnd2 = conf.network.addresses.domain.rxnd2;
  simmu = conf.network.addresses.domain.simmu;
in
with conf.network.addresses.wireguard.ips;
{

  users.users.nginx.extraGroups = [ config.users.groups.anubis.name ];
  services.anubis.instances.git.settings.TARGET = "http://${suwako}:5001";

  services.nginx = {
    enable = true;
    appendHttpConfig = ''
      map $uri $expires {
        default off;
        ~\.(jpg|jpeg|png|gif|ico)$ 30d;
      }
    '';
    virtualHosts =
      let
        genericHttpRProxy =
          {
            addr,
            ssl ? true,
            conf ? "",
          }:
          {
            enableACME = ssl;
            # addSSL = ssl;
            forceSSL = ssl;
            locations."/" = {
              proxyPass = toString addr;
              extraConfig = ''
                expires $expires;
                proxy_set_header Host $host;
              ''
              + conf;
            };
          };
      in
      {

        "${rxnd2}" = {
          addSSL = true;
          enableACME = true;
          locations."/" = {
            root = "/var/lib/rxnd2";
            index = "index.html";
          };
          serverAliases = [ "www.${rxnd2}" ];
        };

        "${simmu}" = {
          addSSL = true;
          enableACME = true;
          locations."/" = {
            root = "/var/lib/simmu";
            index = "index.html";
          };
          serverAliases = [ "www.${simmu}" ];
        };

        "moj.${domain}" = genericHttpRProxy { addr = "https://${suwako}:25565"; };
        "${config.mailserver.fqdn}".enableACME = true;

        "puffer.${domain}" = genericHttpRProxy {
          addr = "http://${suwako}:8080";

          conf = ''
            proxy_set_header X-Real-IP $remote_addr;
            proxy_http_version 1.1;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header Connection "Upgrade";
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header X-Nginx-Proxy true;
            proxy_set_header X-Forwarded-Proto $scheme;
            client_max_body_size 500M;
          '';
        };

        # Gitea
        "git.${domain}" = {
          enableACME = true;
          forceSSL = true;
          locations."/" = {
            proxyPass = "http://unix:${config.services.anubis.instances.git.settings.BIND}";
            recommendedProxySettings = true;
            extraConfig = "client_max_body_size 64M;";
          };
        };

        "map.${domain}" = genericHttpRProxy {
          addr = "http://${suwako}:8123";
        };

        # Personal filehost
        "f.${rxnd2}" = genericHttpRProxy {
          addr = "http://${suwako}:8001";
          conf = "client_max_body_size 512M;";
        };

        "f.${domain}" = genericHttpRProxy {
          addr = "http://${suwako}:8000";
          conf = "client_max_body_size 512M;";
        };

        "f.${simmu}" = genericHttpRProxy {
          addr = "http://${suwako}:8002";
          conf = "client_max_body_size 512M;";
        };

        "touch.${simmu}" = genericHttpRProxy {
          addr = "http://${suwako}:6767";
        };
      };
  };
}
