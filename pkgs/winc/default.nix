{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  dpkg,
  makeWrapper,

  fontconfig,
  libx11,
  libxcb,
  libxcursor,
  libxi,
  libxkbcommon,
  libxrandr,
  wayland,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "winc";
  version = "0.4.408";

  src = fetchurl {
    url = "https://github.com/DEEIX-AI/Winc/releases/download/v${finalAttrs.version}/Winc-${finalAttrs.version}-linux-x64.deb";
    hash = "sha256-tKpVkBZYhQlzEa31PHWWFpDLCXgRJcL1y4gQcVDGxZk=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    dpkg
    makeWrapper
  ];

  buildInputs = [
    (lib.getLib stdenv.cc.cc)
    fontconfig
    libx11
    libxcb
    libxcursor
    libxi
    libxkbcommon
    libxrandr
    wayland
  ];

  # winc dlopen()s these rather than linking them, so they are not visible as
  # DT_NEEDED entries; list them explicitly so they end up on the RUNPATH.
  runtimeDependencies = map lib.getLib [
    fontconfig
    libx11
    libxcb
    libxcursor
    libxi
    libxkbcommon
    libxrandr
    wayland
  ];

  unpackPhase = ''
    runHook preUnpack
    dpkg -x "$src" .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out"
    cp -r usr/. "$out/"

    # Desktop environments do not necessarily have the package's bin in PATH.
    for file in \
      "$out/share/applications/winc.desktop" \
      "$out/share/applications/winc-url-handler.desktop" \
      "$out/share/kio/servicemenus/"*.desktop \
      "$out/share/nemo/actions/"*.nemo_action
    do
      substituteInPlace "$file" \
        --replace-fail "Exec=winc" "Exec=$out/bin/winc"
    done

    substituteInPlace \
      "$out/share/applications/winc.desktop" \
      "$out/share/applications/winc-url-handler.desktop" \
      --replace-fail "Icon=winc" "Icon=$out/share/icons/hicolor/256x256/apps/winc.png"

    # Let the app find its own icon and MIME data when it is not installed into
    # a profile that is already part of XDG_DATA_DIRS (e.g. `nix run`).
    wrapProgram "$out/bin/winc" \
      --prefix XDG_DATA_DIRS : "$out/share"

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "A lighter, faster desktop code editor";
    longDescription = ''
      Winc is a native desktop code editor written in Rust with its own
      rendering engine (CPUI), Git integration, a terminal and an LSP client.
      This package repackages the upstream Debian release for Linux.
    '';
    homepage = "https://winc.si";
    downloadPage = "https://github.com/DEEIX-AI/Winc";
    changelog = "https://github.com/DEEIX-AI/Winc/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.gpl3Plus;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "winc";
    maintainers = [
      {
        name = "rxda";
        github = "rxda";
      }
    ];
  };
})
