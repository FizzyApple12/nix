{
  lib,
  config,
  pkgs,
  ...
}: {
  environment = {
    systemPackages = [
      pkgs.nginx
    ];
  };

  age.secrets = {
    hydraOIDC = {
      file = ../../secrets/age-files/hydraOIDC.age;
      mode = "770";
      owner = "hydra";
      group = "hydra";
    };
    hydraPackageSigningKey = {
      file = ../../secrets/age-files/packageSigningKey.age;
      mode = "770";
      owner = "hydra";
      group = "hydra";
    };
  };

  services = {
    hydra-dev = {
      enable = true;
      port = 4000;
      hydraURL = "https://hydra.fizzyapple12.com";
      notificationSender = "hydra@fizzyapple12.com";
      useSubstitutes = true;
      extraConfig = ''
        binary_cache_secret_key_file = ${config.age.secrets.hydraPackageSigningKey.path}

        allow_import_from_derivation = true

        enable_hydra_login = 0

        <oidc>
          enable = 1

          name = "FizzyApple12's Auth"
          config_uri = "https://auth.fizzyapple12.com/application/o/hydra/.well-known/openid-configuration"

          client_id = "zmeo51vVMdMbyMaHOOCP1jIFpyGLLB2YMHlhcBRP"
          client_secret_file = ${config.age.secrets.hydraOIDC.path}

          scopes = openid email profile groups

          <groups_to_roles>
            Hydra-Admins = admin, bump-to-front
            Hydra-Users = cancel-build, create-projects, restart-jobs
          </groups_to_roles>
        </oidc>
      '';
    };
  };
}
