# Orca

Repackages the upstream x86_64 Linux Debian bundle from
[stablyai/orca](https://github.com/stablyai/orca).

The layout and runtime environment follow
[`numtide/llm-agents.nix`](https://github.com/numtide/llm-agents.nix/blob/main/packages/orca/package.nix),
adapted to this repository's conventions (`autoPatchelfHook`, `dpkg`, no
in-repo `formatelf`/`mkUpdater` helpers).

`orca-ide` launches the desktop app; `orca` is the CLI shipped in
`resources/bin/orca-ide`.

## Linux computer use

Requires a desktop session with D-Bus and AT-SPI. On NixOS:

```nix
services.gnome.at-spi2-core.enable = true;
```

Log out and back in after enabling the service.

The package supplies the Python/GI dependencies through
`$out/libexec/orca-computer-use-python`. Set
`ORCA_COMPUTER_DESKTOP_SCRIPT_PROVIDER_PATH` to use a custom provider.
