{den, ...}: {
    den.aspects.feature.core = {
        includes = with den.aspects; [
            bluetooth
            boot
            dbus
            dconf
            hostname
            nvim
            fish
            git
            gnupg
            gvfs
            linux
            keyring
            network
            nh
            nix
            plymouth
            ssh
            stylix
            tailscale
            time
            tmux
            graphics
            upower
        ];

        nixos = {pkgs, ...}: {
            environment.systemPackages = with pkgs; [
                rsync
                git
                wl-clipboard
                jq
                curl
                screen
                btop
            ];
        };
    };
}
