{ lib, ... }: {
  _module.args.mkHomeManagerModule =
    { inputs
    , homeModules
    ,
    }: { config, ... }: {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        sharedModules = homeModules;
        backupCommand = ''rm -f "$1.hm-backup" 2>/dev/null; mv "$1" "$1.hm-backup"'';
        extraSpecialArgs = {
          inherit inputs;
          userCfg = {
            username = config.sheath.host.username;
            homeDirectory = "/home/${config.sheath.host.username}";
            nixosConfigDir = config.sheath.host.configDir;
          };
        };
        users.${config.sheath.host.username}.home.stateVersion = config.sheath.host.stateVersion;
      };
    };
}
