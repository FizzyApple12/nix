{config, pkgs, ...}: {
  users = {
    users = {
      pbs-backup = {
        isSystemUser = true;
        group = "pbs-backup";
        description = "Proxmox Backup Client";
	  };
    };
	groups = {
	  pbs-backup = {};
	};
  };

  age = {
    secrets = {
      pbs-client-password = {
        file = ../../secrets/age-files/backup/pbs-client-password.age;
        mode = "440";
        owner = "pbs-backup";
        group = "pbs-backup";
      };
      backup-encryption-key = {
        file = ../../secrets/age-files/backup/${config.networking.hostName}/backup-encryption-key.age;
        mode = "440";
        owner = "pbs-backup";
        group = "pbs-backup";
      };
    };
  };

  systemd = {
    services = {
      pbs-backup = {
        description = "Nightly Backup";
        wants = [ "network-online.target" ];
        after = [ "network-online.target" ];
        path = [ pkgs.proxmox-backup-client ];

        environment = {
          PBS_REPOSITORY  = "pbs-client@pbs@100.73.112.54:proxmox-backup";
          PBS_FINGERPRINT = "21:d5:59:1f:ae:07:9a:3c:23:3e:7c:26:a1:99:b3:0e:59:78:8a:9d:c8:f7:38:51:71:22:ae:6a:e3:5a:d7:c7";
        };

        serviceConfig = {
          Type = "oneshot";
          User = "pbs-backup";
          Group = "pbs-backup";

          AmbientCapabilities = [ "CAP_DAC_READ_SEARCH" ];
          CapabilityBoundingSet = [ "CAP_DAC_READ_SEARCH" ];

          NoNewPrivileges = true;
          ProtectSystem = "strict";
          ProtectHome = "read-only";
          PrivateTmp = true;
          StateDirectory = "pbs-backup";
          CacheDirectory = "pbs-backup";

          Nice = 10;
          IOSchedulingClass = "idle";
        };

        script = ''
          export PBS_PASSWORD="$(cat ${config.age.secrets.pbs-client-password.path})"

          proxmox-backup-client backup \
            root.pxar:/ \
            --backup-type host \
            --backup-id ${config.networking.hostName} \
            --keyfile ${config.age.secrets.backup-encryption-key.path} \
            --exclude /swapfile \
            --exclude /boot \
            --exclude /dev \
            --exclude /nix \
            --exclude /bin \
            --exclude /dev \
            --exclude /lib64 \
            --exclude /mnt \
            --exclude /run \
            --exclude /proc \
            --exclude /sys \
            --exclude /tmp \
            --exclude /usr \
            --exclude /var/log \
            --exclude /var/cache \
            --exclude /var/run \
            --exclude /var/spool \
            --exclude /var/lock \
            --exclude /var/empty
        '';
      };
    };

    timers = {
      pbs-backup = {
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = "00:00";
          Persistent = true;
        };
      };
    };
  };

  environment = {
    systemPackages = [
      pkgs.proxmox-backup-client
    ];
  };
}
