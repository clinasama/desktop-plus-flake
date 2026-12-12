{
  description = "Desktop Plus — unofficial Nix Flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachSystem [ "x86_64-linux" "aarch64-linux" ] (system:
      let
        pkgs = import nixpkgs { inherit system; };
        desktopPlusVersion = "3.7.2.0";
        desktopPlusHash = "sha256-+vwSMFlu5QNfJDTPC6+ec2ygvZLZK+N1wKTpT95OccU=";

        src = pkgs.fetchurl {
          url = "https://github.com/desktop-plus/desktop-plus/releases/download/v${desktopPlusVersion}/DesktopPlus-v${desktopPlusVersion}-linux-x86_64.AppImage";
          hash = desktopPlusHash;
        };

      in
      {
        packages.default = pkgs.appimageTools.wrapType2 {
          pname = "desktop-plus";
          version = desktopPlusVersion;
          inherit src;

          extraPkgs = pkgs: with pkgs; [
            libsecret
            gtk3
            libnotify
            nss
            alsa-lib
            libgbm
            libdrm
            libxscrnsaver
          ];

          extraInstallCommands = ''
            mkdir -p $out/share/applications
            cat > $out/share/applications/desktop-plus.desktop <<EOF
            [Desktop Entry]
            Name=Desktop Plus
            GenericName=Git Client
            Comment=GitHub Desktop fork with advanced functionality
            Exec=${placeholder "out"}/bin/desktop-plus %U
            Terminal=false
            Type=Application
            StartupWMClass=desktop-plus
            Icon=desktop-plus
            Categories=Development;
            MimeType=x-scheme-handler/x-github-client;x-scheme-handler/x-github-desktop-auth;x-scheme-handler/x-github-desktop-dev-auth;
            Keywords=git;github;gitlab;bitbucket;
            EOF
          '';

          meta = with pkgs.lib; {
            description = "A GitHub Desktop fork with advanced functionality for power-users";
            homepage = "https://github.com/desktop-plus/desktop-plus";
            license = licenses.mit;
            platforms = platforms.linux;
            mainProgram = "desktop-plus";
          };
        };

        packages.desktop-plus = self.packages.${system}.default;
      });
}
