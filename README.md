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
nix build .#openidea
nix build .#sing-box-beta
nix build .#workbuddy
```

## Packages

- `bilibili-video-downloader`
- `chatgpt`
- `deepseek-harness`
- `mimo-code`
- `openidea`
- `sing-box-beta`
- `workbuddy`

`openidea` builds the Tauri 2 desktop app from the upstream `v0.1.44` source
(pnpm 11 + Node 22 + Rust); the binary needs `webkitgtk_4_1` at runtime. A cold
release build compiles ~1000 crates with thin LTO, so allow substantially more
time than for the other packages here.

`workbuddy` is unfree, so consumers may need to set:

```nix
{
  nixpkgs.config.allowUnfree = true;
}
```
