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
nix build .#dbx
nix build .#sing-box-beta
nix build .#workbuddy
```

## Packages

- `bilibili-video-downloader`
- `chatgpt`
- `deepseek-harness`
- `fprinted`
- `libfprint`
- `dbx`
- `sing-box-beta`
- `workbuddy`

`libfprint` builds the [`libfprint-0c1a`](https://github.com/pustoslov/libfprint-0c1a) fork, and `fprinted` is the matching fprintd daemon built against it.

`dbx` repackages the upstream x86_64 Linux Debian binary directly; it does not build DBX from source.

`workbuddy` is unfree, so consumers may need to set:

```nix
{
  nixpkgs.config.allowUnfree = true;
}
```
