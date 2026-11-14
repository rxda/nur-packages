{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  fetchPnpmDeps,
  pnpmConfigHook,
  pnpm_11,
  nodejs_22,
  pkg-config,
  wrapGAppsHook4,
  copyDesktopItems,
  makeDesktopItem,
  webkitgtk_4_1,
  gtk3,
  glib-networking,
  openssl,
  librsvg,
  libayatana-appindicator,
  xdotool,
}:

# OpenIDEA is a Tauri 2 app: a Vite/TypeScript frontend embedded into a Rust
# workspace binary. Upstream's release workflow builds it with pnpm 11, Node 22
# and a stable Rust toolchain, then asks the Tauri CLI to produce installers.
# Here we only need the desktop binary, so the frontend is built directly and
# the Rust workspace is compiled with plain cargo (no bundler/signing steps).
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "openidea";
  version = "0.1.44";

  src = fetchFromGitHub {
    owner = "l0ng-ai";
    repo = "openidea";
    tag = "v${finalAttrs.version}";
    hash = "sha256-xCU4ajgYYd0t1h7HyMwRyi7vNSOWd9EZXToqmcUuA3o=";
  };

  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    pnpm = pnpm_11;
    fetcherVersion = 4;
    hash = "sha256-U8B7b01NCLlrN4rNwAuFct3O2ran785stCHSnsujCHE=";
  };

  cargoHash = "sha256-sg8AOH3w9k0k9SXq29SebZcCc8mwSqTTscKd87rd5yw=";

  nativeBuildInputs = [
    pkg-config
    nodejs_22
    pnpm_11
    pnpmConfigHook
    wrapGAppsHook4
    copyDesktopItems
  ];

  buildInputs = [
    webkitgtk_4_1
    gtk3
    glib-networking
    openssl
    librsvg
    libayatana-appindicator
    xdotool
  ];

  # tauri-build embeds ../dist into the binary. A plain cargo build does not run
  # tauri.conf.json's beforeBuildCommand, so produce the frontend here instead.
  # `pnpm build` also runs a Safari 16 compatibility check over the bundle.
  preBuild = ''
    pnpm build
  '';

  # The workspace root has no package of its own; build only the desktop shell.
  cargoBuildFlags = [
    "--package"
    "openidea"
    "--bin"
    "openidea"
  ];

  # The test suite needs external services (JDK, LSP servers, containers, ...).
  doCheck = false;

  # cargoInstallHook would run `cargo install --path .` on the virtual workspace
  # root, so install the release binary and the app icon ourselves.
  dontCargoInstall = true;

  installPhase = ''
    runHook preInstall

    binary="$(find target -type f -path '*/release/openidea' -perm -u+x -print -quit)"
    if [ -z "$binary" ]; then
      echo "could not locate the openidea release binary" >&2
      exit 1
    fi
    install -Dm755 "$binary" "$out/bin/openidea"
    install -Dm644 src-tauri/icons/128x128.png \
      "$out/share/icons/hicolor/128x128/apps/openidea.png"

    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "openidea";
      exec = "openidea";
      icon = "openidea";
      desktopName = "OpenIDEA";
      comment = finalAttrs.meta.description;
      categories = [
        "Development"
        "IDE"
      ];
      startupWMClass = "OpenIDEA";
    })
  ];

  meta = {
    description = "Open-source IDE inspired by IntelliJ IDEA, built with a Rust core";
    homepage = "https://github.com/l0ng-ai/openidea";
    license = lib.licenses.asl20;
    sourceProvenance = with lib.sourceTypes; [ fromSource ];
    mainProgram = "openidea";
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ rxda ];
  };
})
