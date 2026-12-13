{
  config,
  pkgs,
  conf,
  network,
  ...
}:
{
  mailserver =
    let
      domain = conf.network.addresses.domain.natto;
    in
    rec {
      enable = true;
      stateVersion = 3;
      fqdn = "mail.${domain}";
      sendingFqdn = fqdn;
      domains = [ domain ];
      x509.useACMEHost = fqdn;
      accounts = {
        "natto@${domain}" = {
          hashedPasswordFile = "/var/secrets/natto@${domain}.key";
        };
        "masti@${domain}" = {
          hashedPasswordFile = "/var/secrets/masti@${domain}.key";
        };
        "chamar@${domain}" = {
          hashedPasswordFile = "/var/secrets/chamar@${domain}.key";
        };
      };
      listeners = {
        pop3.enable = false;
        pop3s.enable = false;
      };
    };

  services.unbound.enable = true;
}
