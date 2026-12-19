{constants, ...}: {
  flake.modules = {
    homeManager."yokley@mars" = {
      programs.ssh = {
        enable = true;
        extraConfig = ''
          Host saturn
              Port 10101
          Host saturn-wifi
              Port 10101
        '';
      };
    };

    nixos.mars = {username, ...}: {
      networking.extraHosts = ''
        ${constants.saturn-ip} saturn # ethernet
        ${constants.saturn-wifi-ip} saturn-wifi # wifi
      '';

      services.openssh = {
        enable = true;
        listenAddresses = [
          {
            addr = "127.0.0.1";
            port = 22;
          }
        ];
        settings = {
          PermitRootLogin = "no";
          PasswordAuthentication = false;
        };
      };

      users.users.${username}.openssh.authorizedKeys = {
        keyFiles = [
          ./mars.pub
        ];
      };
    };
  };
}
