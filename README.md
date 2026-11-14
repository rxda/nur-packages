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
nix build .#sing-box-beta
nix build .#workbuddy
```

## Packages

- `bilibili-video-downloader`
- `chatgpt`
- `mimo-code`
- `sing-box-beta`
- `workbuddy`

`workbuddy` is unfree, so consumers may need to set:

```nix
{
  nixpkgs.config.allowUnfree = true;
}
```
