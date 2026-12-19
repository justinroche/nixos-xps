rec {
  user = rec {
    name = "justin";
    fullName = "Justin Roche";
    email = "justinroche03@gmail.com";
    homeDirectory = "/home/${name}";
  };

  host = {
    name = "justin-xps";
    system = "x86_64-linux";
  };

  hosts.thinkcentre.tailscaleHostName = "justin-thinkcentre";
  hosts.elitedesk.tailscaleHostName = "justin-ubuntu";

  vpn.torguard = {
    address = "10.13.128.97/24";
    dns = "1.1.1.1";
    mtu = 1390;
    publicKey = "tPVauZZx6YZv+nfeqB17IDtIjt6Nv2ppjigrIZKhUjA=";
    endpoint = "146.70.50.130:1443";
  };

  repository = rec {
    name = "nixos-xps";
    directory = "${user.homeDirectory}/${name}";
  };

  locale = {
    timeZone = "America/Chicago";
    defaultLocale = "en_US.UTF-8";
    keyMap = "us";
  };

  paths.sopsAgeKey = "${user.homeDirectory}/.config/sops/age/keys.txt";
  paths.loginWallpaper = "/var/lib/login-wallpaper/login.jpg";
}
