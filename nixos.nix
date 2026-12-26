# vim: et:ts=2:sw=2
{ flakes, ... }: {
  imports = [
    flakes.home-manager.nixosModules.home-manager
    flakes.catppuccin.nixosModules.catppuccin
    ./modules/desktop.nix
    ./modules/gaming.nix
    ./modules/office.nix
    ./modules/unfree.nix
    ./modules/base.nix
  ];

  home-manager = {
    extraSpecialArgs = { inherit flakes; };
    users.${flakes.me.user}.imports = [ ./home/default.nix ];
  };
}
