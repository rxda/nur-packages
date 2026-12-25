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
nix build .#workbuddy
```

## Packages

- `bilibili-video-downloader`
- `cc-switch`
- `fprintd`
- `libfprint`
- `dbx`
- `deepseek-harness`
- `orca`
- `sing-box-beta`
- `workbuddy`

`libfprint` builds the [`libfprint-0c1a`](https://github.com/pustoslov/libfprint-0c1a) fork, and `fprintd` is the matching daemon built against it.

`dbx` repackages the upstream x86_64 Linux Debian binary directly; it does not build DBX from source.

`orca` repackages the upstream x86_64 Linux Debian bundle of [stablyai/orca](https://github.com/stablyai/orca), following the runtime environment of [`numtide/llm-agents.nix`](https://github.com/numtide/llm-agents.nix/blob/main/packages/orca/package.nix). Linux computer use needs an AT-SPI session, e.g. `services.gnome.at-spi2-core.enable = true;`.

`workbuddy` is unfree, so consumers may need to set:

```nix
{
  nixpkgs.config.allowUnfree = true;
}
```
