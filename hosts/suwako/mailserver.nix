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
      loginAccounts = {
        "me@${domain}" = {
          hashedPasswordFile = "/var/secrets/me@${domain}.key";
        };
      };
      enablePop3 = false;
      enablePop3Ssl = false;
    };

    services.unbound.enable = true;
}
