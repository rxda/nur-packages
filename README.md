# NUR repository

Personal NUR repository skeleton.

## Layout

- `default.nix` - NUR entry point.
- `flake.nix` - flake entry point for local checks and development.
- `pkgs/` - packages exported by this repository.
- `lib/` - helper functions.
- `modules/` - NixOS modules.
- `overlays/` - overlays.

## Common commands

```sh
nix flake check
nix build .#cc-switch
nix build .#dbx
nix build .#deepseek-harness
nix build .#orca
nix build .#sing-box-beta
nix build .#winc
nix build .#workbuddy
```

## Automatic updates

The `Update packages` GitHub Actions workflow (`.github/workflows/update.yml`)
runs daily and can also be triggered manually from the Actions tab. It uses
[`nix-update`](https://github.com/Mic92/nix-update) with each package's
and each package's `passthru.updateScript`:

```sh
# Locally enter the dev shell (provides nix-update and nixfmt)
nix develop

# Update one package, including hashes and a build check
nix-update --flake cc-switch --build --format

# Pre-release packages
nix-update --flake deepseek-harness --version unstable --build --format
nix-update --flake sing-box-beta --version unstable --build --format
```

The workflow only commits when a package builds successfully, and skips
packages with no new upstream release. `deepseek-harness` and
`sing-box-beta` track pre-releases and are updated with
`--version unstable`. Their `passthru.updateScript` also passes this flag, so
`nix-update --flake <package> --use-update-script` works as well.

The following packages are intentionally excluded:

- `fprintd` is pinned to 1.94.3 because newer releases require a newer
  libfprint than the 0c1a fork provides.
- `libfprint` tracks a specific commit of the `pustoslov/libfprint-0c1a`
  fork rather than a standard release lineage.
- `workbuddy` does not publish a machine-readable release feed/versioned
  GitHub release URL that nix-update can follow, so it is updated manually.

For a new package, add `nix-update-script` to its function arguments and set
`passthru.updateScript = nix-update-script { };` (add
`extraArgs = [ "--version" "unstable" ];` if it tracks pre-releases), then add
its name to the matrix in `.github/workflows/update.yml`.

## Packages

- `bilibili-video-downloader`
- `cc-switch`
- `fprintd`
- `libfprint`
- `dbx`
- `deepseek-harness`
- `orca`
- `sing-box-beta`
- `winc`
- `workbuddy`

`libfprint` builds the [`libfprint-0c1a`](https://github.com/pustoslov/libfprint-0c1a) fork, and `fprintd` is the matching daemon built against it.

`dbx` repackages the upstream x86_64 Linux Debian binary directly; it does not build DBX from source.

`orca` repackages the upstream x86_64 Linux Debian bundle of [stablyai/orca](https://github.com/stablyai/orca), following the runtime environment of [`numtide/llm-agents.nix`](https://github.com/numtide/llm-agents.nix/blob/main/packages/orca/package.nix). Linux computer use needs an AT-SPI session, e.g. `services.gnome.at-spi2-core.enable = true;`.

`winc` repackages the upstream x86_64 Linux Debian release of [DEEIX-AI/Winc](https://github.com/DEEIX-AI/Winc), including its desktop entries, icons, MIME type and file-manager actions. Optional PDF previews use `poppler-utils`.

`workbuddy` is unfree, so consumers may need to set:

```nix
{
  nixpkgs.config.allowUnfree = true;
}
```
