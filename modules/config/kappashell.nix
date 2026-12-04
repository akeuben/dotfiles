{inputs, ...}: {
    den.aspects.kappashell = {
        nixos = {pkgs, lib, ...}: let 
            kappashell = inputs.shell.packages.${pkgs.stdenv.hostPlatform.system}.kappashell-desktop; 
        in {
            environment.systemPackages = [
                kappashell
            ];
            nixpkgs.overlays = [
                (final: prev: {
                 hyprland-guiutils = prev.hyprland-guiutils.overrideAttrs (old: {
                     postInstall = (old.postInstall or "") + ''
                         rm -f $out/bin/hyprland-dialog
                         ln -s ${kappashell}/bin/hyprland-dialog \
                         $out/bin/hyprland-dialog
                         '';
                     });
                 })
            ];
            programs.gnupg.agent = {
                enable = true;
                pinentryPackage = lib.mkForce kappashell;
            };
            security.sudo = {
                enable = true;
                extraConfig = ''
                    Defaults env_keep += "SUDO_ASKPASS"
                    Defaults env_keep += "DISPLAY"
                    Defaults env_keep += "WAYLAND_DISPLAY"
                '';
            };
        };
        provides.to-users.homeManager = {pkgs, ...}: let 
            kappashell = inputs.shell.packages.${pkgs.stdenv.hostPlatform.system}.kappashell-desktop; 
            sudoWrapper = pkgs.writeShellScriptBin "sudo" ''
                if [[ -n "''${WAYLAND_DISPLAY:-}" ]]; then
                    export SUDO_ASKPASS="${kappashell}/bin/kappashell-askpass"
                    exec /run/wrappers/bin/sudo -A -p "Enter password to authenticate as user $(whoami)" "$@"
                else
                    exec /run/wrappers/bin/sudo "$@"
                fi
            '';
        in {
            xdg.dataFile."gnupg/gpg-agent.conf".text = ''
                pinentry-program ${kappashell}/bin/pinentry
            '';

            xdg.dataFile."gnupg/gpg-agent.conf".onChange = ''
                ${pkgs.gnupg}/bin/gpgconf --kill gpg-agent || true
            '';
            home.shellAliases.sudo = "${sudoWrapper}/bin/sudo";
        };
    };
}
