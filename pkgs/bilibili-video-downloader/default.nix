{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  dpkg,
  wrapGAppsHook3,
  cairo,
  gdk-pixbuf,
  glib,
  glib-networking,
  gtk3,
  libsoup_3,
  openssl,
  webkitgtk_4_1,
  makeDesktopItem,
  copyDesktopItems,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "bilibili-video-downloader";
  version = "0.2.1";

  src = fetchurl {
    url = "https://github.com/lanyeeee/bilibili-video-downloader/releases/download/v${finalAttrs.version}/bilibili-video-downloader_${finalAttrs.version}_linux_amd64.deb";
    hash = "sha256-Mhkywu24EUaxXWUt2NLzek1JIbW5nlnd8FRpXpHaZXA=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    dpkg
    wrapGAppsHook3
    copyDesktopItems
  ];

  buildInputs = [
    (lib.getLib stdenv.cc.cc)
    cairo
    gdk-pixbuf
    glib
    glib-networking
    gtk3
    libsoup_3
    openssl
    webkitgtk_4_1
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg -x "$src" .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/share"
    cp -r usr/bin "$out/bin"
    cp -r usr/share/icons "$out/share/icons"
    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "bilibili-video-downloader";
      exec = "bilibili-video-downloader";
      icon = "bilibili-video-downloader";
      desktopName = "Bilibili Video Downloader";
      comment = finalAttrs.meta.description;
      categories = [ "Video" ];
    })
  ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Gui tool for downloading Bilibili videos";
    homepage = "https://github.com/lanyeeee/bilibili-video-downloader";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    maintainers = [
      {
        name = "rxda";
        github = "rxda";
      }
    ];
    mainProgram = "bilibili-video-downloader";
  };
})
