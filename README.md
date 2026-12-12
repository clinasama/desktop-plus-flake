# desktop-plus-flake

Unofficial Nix Flake for [Desktop Plus](https://github.com/desktop-plus/desktop-plus), an enhanced fork of GitHub Desktop.

This repository packages the official Desktop Plus AppImage using `appimageTools.wrapType2`, making it available as a standard Nix package. It is community-maintained and not affiliated with the upstream project.

## How it works

The Flake downloads the upstream Linux AppImage and wraps it with the required runtime libraries. This approach avoids building from source, since the upstream project does not provide a `yarn.lock` compatible with nixpkgs' Yarn tooling.

## Automatic updates

A GitHub Actions workflow runs weekly to:

- Update `flake.lock`
- Check for new Desktop Plus releases
- Bump the version and recalculate the AppImage hash
- Open a pull request for review

## Supported platforms

Only `x86_64-linux` is currently verified. Although `aarch64-linux` is declared, upstream does not publish arm64 AppImages, so ARM builds may fail.

## Known limitations

- Wraps the official AppImage without additional patches.
- GitHub OAuth login may require manual protocol handler registration.
- No arm64 support until upstream provides arm64 assets.
- Unofficial packaging; report issues to this repository, not upstream.

## License

The Nix packaging in this repository is licensed under the MIT License. Desktop Plus itself is also MIT-licensed.

## Links

- Upstream: https://github.com/desktop-plus/desktop-plus
- Upstream Nix issue: https://github.com/desktop-plus/desktop-plus/issues/333
- Releases: https://github.com/desktop-plus/desktop-plus/releases
