{config, ...}: {
  age.secrets.copyparty-password-fizzyapple12 = {
    file = ../../secrets/age-files/copyparty-password-fizzyapple12.age;
    mode = "440";
    owner = "copyparty";
    group = "copyparty";
  };

  services = {
    copyparty = {
      enable = true;

      settings = {
        i = "0.0.0.0";
        p = 3210;
        usernames = true;
        rproxy = 1;
        no-reload = true;
        ignored-flag = false;
        xff-src = "100.121.24.16/16, 100.99.234.2/16, lan";
        chmod-f = "666";
        chmod-d = "777";
        fk = 4;
        re-maxage = 60;
        e2dsa = true;
        e2ts = true;
        ansi = true;
        vague-403 = true;
        nih = true;
        ls = "**,*,ln,p,r";
        name = "fizzyapple12's copyparty";
        name-url = "https://files.fizzyapple12.com";
        # site = "https://files.fizzyapple12.com";
        rss = true;

        shr = "/share";
        shr-adm = [ "fizzyapple12" ];

        idp-h-usr = "x-authentik-username";
        idp-h-grp = "x-authentik-groups";
        idp-adm = [ "fizzyapple12" ];
        idp-login = "https://files.fizzyapple12.com/oauth/authorize";
        idp-login-t = "sign in with authentik";
        idp-store = 3;
        auth-ord = "pw,idp,ipu";
      };

      accounts = {
        fizzyapple12.passwordFile = config.age.secrets.copyparty-password-fizzyapple12.path;
      };

      volumes = {
        "/files" = {
          path = "/storage/files";
          access = {
            A = [
              "@Copyparty-Trusted"
              "@Copyparty-Admins"
            ];
          };
        };
        "/files/\${u}" = {
          path = "/storage/files/\${u}";
          access = {
            A = [
              "\${u}"
            ];
          };
          flags = {
            chmod-f = "660";
            chmod-d = "770";
          };
        };
        "/public" = {
          path = "/storage/files/public";
          access = {
            r = [
              "*"
            ];
            A = [
              "@Copyparty-Trusted"
              "@Copyparty-Admins"
            ];
          };
        };
      };

      openFilesLimit = 8192;
    };
  };

  users = {
    groups = {
      "fizzyapple12_copyparty" = {};
      "vanss_copyparty" = {};
      "theshadoweevee_copyparty" = {};
    };
    users = {
      copyparty = {
        extraGroups = [
          "fizzyapple12_copyparty"
          "vanss_copyparty"
          "theshadoweevee_copyparty"
        ];
      };
      slskd = {
        extraGroups = [
          "fizzyapple12_copyparty"
          "vanss_copyparty"
          "theshadoweevee_copyparty"
        ];
      };

      fizzyapple12 = {
        extraGroups = [
          "fizzyapple12_copyparty"
        ];
      };
      theshadoweevee = {
        extraGroups = [
          "theshadoweevee_copyparty"
        ];
      };
    };
  };
}
