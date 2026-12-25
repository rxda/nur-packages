{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  dpkg,
  wrapGAppsHook3,
  cairo,
  dbus,
  fontconfig,
  gdk-pixbuf,
  glib,
  glib-networking,
  gsettings-desktop-schemas,
  gtk3,
  libappindicator,
  libglvnd,
  libsoup_3,
  wayland,
  webkitgtk_4_1,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "dbx";
  version = "0.6.84";

  src = fetchurl {
    url = "https://github.com/t8y2/dbx/releases/download/v${finalAttrs.version}/DBX_${finalAttrs.version}_amd64.deb";
    hash = "sha256-zVam47znA009JoTlNclk7l4/qtOCAm0Smx2P3k5jqHc=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    dpkg
    wrapGAppsHook3
  ];

  buildInputs = [
    (lib.getLib stdenv.cc.cc)
    cairo
    dbus
    fontconfig
    gdk-pixbuf
    glib
    glib-networking
    gsettings-desktop-schemas
    gtk3
    libappindicator
    libglvnd
    libsoup_3
    wayland
    webkitgtk_4_1
  ];

  # 让 autoPatchelfHook 把可能被 dlopen 的库也写入 RPATH
  runtimeDependencies = map lib.getLib [
    libappindicator
    libglvnd
    wayland
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg -x "$src" .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 usr/bin/dbx "$out/bin/dbx"
    install -Dm644 usr/share/applications/DBX.desktop \
      "$out/share/applications/DBX.desktop"
    install -Dm644 usr/share/icons/hicolor/32x32/apps/dbx.png \
      "$out/share/icons/hicolor/32x32/apps/dbx.png"
    install -Dm644 usr/share/icons/hicolor/128x128/apps/dbx.png \
      "$out/share/icons/hicolor/128x128/apps/dbx.png"
    install -Dm644 usr/share/icons/hicolor/256x256@2/apps/dbx.png \
      "$out/share/icons/hicolor/256x256@2/apps/dbx.png"

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Open-source database management tool";
    homepage = "https://github.com/t8y2/dbx";
    license = lib.licenses.asl20;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "dbx";
    maintainers = [
      {
        name = "rxda";
        github = "rxda";
      }
    ];
  };
})
