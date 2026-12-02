{den, ...}: {
    den.aspects.defiant = {
        includes = with den.aspects; [
            hardware.defiant

            feature.core
            feature.htpc
        ];
        nixos = {
            services.udev.extraRules = ''
                SUBSYSTEM=="tty", ATTRS{idVendor}=="2548", ATTRS{idProduct}=="1002", GROUP="dialout", MODE="0660"
            '';
        };
    };
}
