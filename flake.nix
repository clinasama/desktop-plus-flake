{
  description = "Desktop Plus — unofficial Nix Flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      desktopPlusVersion = "3.7.2.0";

      buildDesktopPlus = system:
        let
          pkgs = import nixpkgs { inherit system; };
          pname = "desktop-plus";

          arch = if system == "x86_64-linux" then "x86_64"
                 else if system == "aarch64-linux" then "arm64"
                 else throw "Unsupported system: ${system}";

          desktopPlusHashes = {
            x86_64-linux = "sha256-+vwSMFlu5QNfJDTPC6+ec2ygvZLZK+N1wKTpT95OccU=";
            aarch64-linux = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
          };
          desktopPlusHash = desktopPlusHashes.${system};

          src = pkgs.fetchurl {
            url = "https://github.com/desktop-plus/desktop-plus/releases/download/v${desktopPlusVersion}/DesktopPlus-v${desktopPlusVersion}-linux-${arch}.AppImage";
            hash = desktopPlusHash;
          };

          extracted = pkgs.appimageTools.extractType2 {
            inherit pname src;
            version = desktopPlusVersion;
          };
        in
        pkgs.appimageTools.wrapType2 {
          inherit pname src;
          version = desktopPlusVersion;

          extraPkgs = pkgs: with pkgs; [
            libsecret gtk3 libnotify nss alsa-lib libgbm libdrm libxscrnsaver
          ];

          extraInstallCommands = ''
            mkdir -p $out/share/icons
            if [ -d "${extracted}/usr/share/icons/hicolor" ]; then
              cp -r ${extracted}/usr/share/icons/hicolor $out/share/icons/
            fi

            mkdir -p $out/share/applications
            cat > $out/share/applications/${pname}.desktop <<EOF
            [Desktop Entry]
            Name=Desktop Plus
            GenericName=Git Client
            Comment=GitHub Desktop fork with advanced functionality
            Exec=$out/bin/${pname} %U
            Terminal=false
            Type=Application
            StartupWMClass=${pname}
            Icon=gh-desktop-plus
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
            mainProgram = pname;
          };
        };

    in
    {
      packages.x86_64-linux.default = buildDesktopPlus "x86_64-linux";
      packages.aarch64-linux.default = buildDesktopPlus "aarch64-linux";
    };
}
