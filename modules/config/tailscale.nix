{
    den.aspects.tailscale = {
        nixos = {
            services.tailscale = {
                enable = true;
                openFirewall = true;
                extraSetFlags = [ "--ssh" ];
            };
        };
    };
}
