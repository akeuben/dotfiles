{ self, lib, ... }: let
            pcb = pkgs: self.packages.${pkgs.stdenv.hostPlatform.system}.proton-calendar-bridge;
        in{
    den.aspects.mail = {
        nixos = { pkgs, ... }: {
            services.gnome.evolution-data-server.enable = true;
            services.gnome.gnome-keyring.enable = true; # Secret Service, for pcb's session sealing key
                programs.evolution = {
                    enable = true;
                    plugins = [ pkgs.evolution-ews ];
                };
            services.protonmail-bridge.enable = true;
        };

        provides.avery.homeManager = { pkgs, lib, ...}: let 
            statics = [
                "0bea749f8e39b6079cbf10ee391ab6b4d35692ab"
                "534f73495b51149056fd40e6ee109fc5ea0d9a81"
                "6ed5191e8b00a1e77a2633bdf1e05f58f5e4859c"
                "fe2d7f077f92b3aa5cf8d91594d6495e06ede4c7"
            ];
            sig = "fe2d7f077f92b3aa5cf8d91594d6495e06ede4c7";
        in {
            dconf.settings = {
                "org/gnome/evolution" = {
                    default-calendar = "7f05b85d14e305460aaad8c6fd489069519a22c3";
                    default-mail-account = "534f73495b51149056fd40e6ee109fc5ea0d9a81";
                    default-mail-identity = "6ed5191e8b00a1e77a2633bdf1e05f58f5e4859c";
                };
                "org/gnome/evolution/calendar" = {
                    primary-calendar = "7f05b85d14e305460aaad8c6fd489069519a22c3";
                };
            };
            home.activation.evolutionConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
                src="$HOME/.config/evolution/sources"
                mkdir -p "$src" "$HOME/.config/evolution/signatures"
                ${lib.concatMapStringsSep "\n" (u: ''install -m644 ${./evolution/sources + "/${u}.source"} "$src/${u}.source"'') statics}
                install -m644 ${./evolution/signatures + "/${sig}"} "$HOME/.config/evolution/signatures/${sig}"
            '';
            systemd.user.services.evolution-pcb-source = {
                Unit = { After = [ "pcb.service" ]; Wants = [ "pcb.service" ]; };
                Install.WantedBy = [ "default.target" ];
                Service = {
                    Type = "oneshot";
                    ExecStart = pkgs.writeShellScript "evolution-pcb-source" ''
                        url=$(${lib.getExe (pcb pkgs)} client show --json | ${lib.getExe pkgs.jq} -r '.data.url // empty') || exit 0
                        [ -n "$url" ] || exit 0   # not logged in yet: leave the existing file alone
                        f="$HOME/.config/evolution/sources/f3287a8409da1df997416453ec95f088bc818fe6.source"
                        ${lib.getExe pkgs.gnused} "s|@PCB_URL@|$url|" ${./evolution/pcb-collection.source.in} > "$f.tmp" && mv "$f.tmp" "$f"
                    '';
                };
            };
        };

        provides.to-users.homeManager = {pkgs, ... }:{
            home.packages = [ (pcb pkgs) ];

            systemd.user.services.pcb = {
                Unit.Description = "proton-calendar-bridge";
                Service = {
                    ExecStart = "${lib.getExe (pcb pkgs)} serve";
                    Restart = "on-failure";
                };
                Install.WantedBy = [ "default.target" ];
            };
            dconf.settings = {

                "org/gnome/evolution/addressbook" = {
                    completion-minimum-query-length = 3;
                    completion-show-address = false;
                };

                "org/gnome/evolution/calendar" = {
                    allow-direct-summary-edit = false;
                    allow-event-dnd = true;
                    compress-weekend = false;
                    confirm-purge = true;
                    editor-show-timezone = false;
                    primary-memos = "system-memo-list";
                    primary-tasks = "system-task-list";
                    time-divisions = 30;
                    week-start-day = 0;
                    week-start-day-name = "sunday";
                    work-day-monday = true;
                    work-day-tuesday = true;
                    work-day-wednesday = true;
                    work-day-thursday = true;
                    work-day-friday = true;
                    work-day-saturday = false;
                    work-day-sunday = false;
                };

                "org/gnome/evolution/mail" = {
                    browser-close-on-reply-policy = "ask";
                    composer-mode = "html";
                    composer-visually-wrap-long-lines = false;
                    forward-style = 2;
                    forward-style-name = "quoted";
                    image-loading-policy = "always";
                    junk-check-custom-header = true;
                    junk-empty-on-exit-days = 0;
                    junk-lookup-addressbook = false;
                    layout = 1;
                    load-http-images = 2;
                    message-list-sort-on-header-click = "always";
                    reply-style-name = "quoted";
                    show-animated-images = true;
                    show-to-do-bar = false;
                    trash-empty-on-exit-days = 0;
                };

                "org/gnome/evolution/plugin/autocontacts" = {
                    addressbook-source = "system-address-book";
                    gaim-addressbook-source = "system-address-book";
                };

                "org/gnome/evolution/plugin/mail-notification".notify-sound-beep = false;
            };
        };
    };

    perSystem = { pkgs, ... }: {
        packages.proton-calendar-bridge = pkgs.buildGoModule rec {
            pname = "proton-calendar-bridge";
            version = "0.7.1";
            src = pkgs.fetchFromGitHub {
                owner = "Barben360";
                repo = "proton-calendar-bridge";
                rev = "v${version}";
                hash = "sha256-gKDJcfs783IogVcIL75CuYJpeHgtQp/3w6rMQtpB78Y=";
            };
            vendorHash = "sha256-EfuzwNQJT0VABCCFLFNZcf70XTW+gGzhycMPbJZjH48=";
            subPackages = [ "cmd/pcb" ];
            meta.mainProgram = "pcb";
        };
    };
}
