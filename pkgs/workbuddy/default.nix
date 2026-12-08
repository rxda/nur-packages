{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  dpkg,
  makeWrapper,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  cairo,
  cups,
  dbus,
  expat,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gtk3,
  libdrm,
  libglvnd,
  libnotify,
  libsecret,
  libuuid,
  libx11,
  libxcb,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxkbcommon,
  libxrandr,
  libxscrnsaver,
  libxtst,
  mesa,
  nss,
  pango,
  systemdLibs,
  wayland,
  xdg-utils,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "workbuddy";
  version = "5.11.8.45417984";

  src = fetchurl {
    url = "https://download.codebuddy.cn/workbuddy/saas/linux-x64-deb/WorkBuddy-linux-x64-deb-5.11.8.45417984-2cb2a2cb.deb";
    hash = "sha256-kW0ajgjzOwtjdtb+mdMP4+FbpoCgP36+UCN+6NdXaiI=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    dpkg
    makeWrapper
  ];

  autoPatchelfIgnoreMissingDeps = [
    "libc.musl-x86_64.so.1"
    "libc++.so.9.0"
    "libc++abi.so.6.0"
    "libpthread.so.26.1"
    "libm.so.10.1"
  ];

  dontPatchShebangs = true;
  dontStrip = true;

  buildInputs = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    dbus
    expat
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gtk3
    libdrm
    libglvnd
    libnotify
    libsecret
    libuuid
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxkbcommon
    libxrandr
    libxscrnsaver
    libxtst
    mesa
    nss
    pango
    stdenv.cc.cc
    systemdLibs
    wayland
    zlib
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg -x "$src" .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    # The deb installs a launcher under /usr/bin that points at /opt. Keep the
    # application payload and provide a Nix-aware wrapper instead.
    rm -rf usr/bin
    mkdir -p "$out"
    cp -a opt usr "$out/"

    mkdir -p "$out/bin"
    makeWrapper "$out/opt/WorkBuddy/workbuddy" "$out/bin/workbuddy" \
      --add-flags "--no-sandbox" \
      --prefix PATH : "${lib.makeBinPath [ xdg-utils ]}" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath finalAttrs.buildInputs}:$out/opt/WorkBuddy"

    desktopFile="$out/usr/share/applications/workbuddy.desktop"
    substituteInPlace "$desktopFile" \
      --replace-quiet "/opt/WorkBuddy/workbuddy" "$out/bin/workbuddy" \
      --replace-quiet "/usr/bin/workbuddy" "$out/bin/workbuddy"

    runHook postInstall
  '';

  meta = {
    description = "WorkBuddy desktop AI agent application for Linux";
    homepage = "https://www.workbuddy.cn/";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "workbuddy";
    maintainers = with lib.maintainers; [ rxda ];
  };
})
