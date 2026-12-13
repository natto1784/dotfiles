{
  config,
  pkgs,
  lib,
  conf,
  ...
}:
let
  domain = conf.network.addresses.domain.natto;
in
with conf.network.addresses.wireguard.ips;
{
  users.users.nginx.extraGroups = [ config.users.groups.anubis.name ];

  services = {
    cron.enable = true;
    openssh = {
      enable = true;
      settings.PermitRootLogin = "yes";
      ports = [
        22
        22002
      ];
    };

    anubis.instances.natto.settings.TARGET = "http://localhost:6767";

    nginx = {
      enable = true;
      clientMaxBodySize = "512m";
      package = pkgs.nginx.override {
        withMail = true;
      };
      appendHttpConfig = ''
        map $uri $expires {
          default off;
          ~\.(jpg|jpeg|png|gif|ico|woff|woff2|ttf|otf)$ 30d;
        }

        map $http_user_agent $block_ai {
          default 0;
          ~*(GPTBot|ChatGPT-User|OAI-SearchBot|ClaudeBot|Claude-Web|anthropic-ai|CCBot|PerplexityBot|Bytespider|Amazonbot|meta-externalagent|cohere-ai|Diffbot|ImagesiftBot) 1;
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
          "${domain}-internal" = {
            listen = [
              {
                addr = "localhost";
                port = 6767;
              }
            ];
            root = "/var/lib/site";
            locations."/".index = "index.html";
            extraConfig = ''
              expires $expires;
              add_header X-Robots-Tag "noai, noimageai";
              add_header Permissions-Policy "interest-cohort=()";
            '';
          };

          "${domain}" = {
            addSSL = true;
            enableACME = true;
            locations."/" = {
              proxyPass = "http://unix:${config.services.anubis.instances.natto.settings.BIND}";
              recommendedProxySettings = true;
            };
            serverAliases = [ "www.${domain}" ];
            extraConfig = ''
              if ($block_ai) { return 403; }
            '';
          };

          # MPD server
          "radio.${domain}" = genericHttpRProxy { addr = "http://${satori}:8001"; };

          "${config.mailserver.fqdn}".enableACME = true;

          # Some random music server I once had
          /*
            "radio.${domain}" = {
            addSSL = true;
            enableACME = true;
            locations."/" = {
            proxyPass = "http://${satori}:7590";
            extraConfig = ''
            expires $expires;
            proxy_set_header Host $host;
            '';
            };
            locations."= /".return = "301 /radio";
            };
          */

          # Gitea
          /*
            "git.${domain}" = genericHttpRProxy {
              addr = "http://${marisa}:5001";
              conf = "client_max_body_size 64M;";
            };
          */

          # Personal filehost
          # "f.${domain}" = genericHttpRProxy { addr = "http://${marisa}:8000"; };

          # Hashicorp Vault
          # "vault.${domain}" = genericHttpRProxy { addr = "https://${marisa}:8800"; };

          # Hashicorp Consul
          # "consul.${domain}" = genericHttpRProxy { addr = "http://${marisa}:8500"; };

          # Hashicorp Nomad
          /*
            "nomad.${domain}" = genericHttpRProxy {
            addr = "http://${marisa}:4646";
            conf = ''
            proxy_buffering off;
            proxy_read_timeout 310s;
            '';
            };
          */
        };
    };
  };
}
