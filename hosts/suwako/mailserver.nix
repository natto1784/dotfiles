{
  conf,
  ...
}:
{
  mailserver =
    let
      domain = conf.network.addresses.domain.amneesh;
    in
    rec {
      enable = true;
      stateVersion = 3;
      fqdn = "mail.${domain}";
      sendingFqdn = fqdn;
      x509.useACMEHost = fqdn;
      domains = [ domain ];
      accounts = {
        "me@${domain}" = {
          hashedPasswordFile = "/var/secrets/me@${domain}.key";
        };
      };
      listeners = {
        pop3.enable = false;
        pop3s.enable = false;
      };
    };

  services.unbound.enable = true;
}
