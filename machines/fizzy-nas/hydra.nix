{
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
    hydra = {
      enable = true;
      port = 4000;
      hydraURL = "https://hydra.fizzyapple12.com";
      notificationSender = "hydra@fizzyapple12.com";
      useSubstitutes = true;
      extraConfig = ''
        local_auth_enabled = 0

        <oidc>
          <provider authentik>
            enable = 1

            display_name = "FizzyApple12's Auth"
            discovery_url = "https://auth.fizzyapple12.com/application/o/hydra/.well-known/openid-configuration"

            client_id = "zmeo51vVMdMbyMaHOOCP1jIFpyGLLB2YMHlhcBRP"
            client_secret_file = ${config.age.secrets.hydraOIDC.path}

            extra_scopes = groups

            role_claim = "groups"
            <role_mapping>
              Hydra-Admins = admin
              Hydra-Admins = bump-to-front
              Hydra-Users = cancel-build
              Hydra-Users = create-projects
              Hydra-Users = restart-jobs
            </role_mapping>
          </provider>
        </oidc>

        binary_cache_secret_key_file = ${config.age.secrets.hydraPackageSigningKey.path}
      '';
    };
  };
}
