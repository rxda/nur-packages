{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  dpkg,
  wrapGAppsHook3,

  at-spi2-atk,
  atkmm,
  cairo,
  dbus,
  fontconfig,
  gdk-pixbuf,
  glib,
  glib-networking,
  gsettings-desktop-schemas,
  gtk3,
  harfbuzz,
  libayatana-appindicator,
  libglvnd,
  librsvg,
  libsoup_3,
  libx11,
  libxcursor,
  libxext,
  libxfixes,
  libxi,
  libxinerama,
  libxrandr,
  libxrender,
  openssl,
  pango,
  wayland,
  webkitgtk_4_1,
  xdg-utils,
  xz,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "cc-switch";
  version = "4.0.62";

  src = fetchurl {
    url = "https://github.com/farion1231/cc-switch/releases/download/v${finalAttrs.version}/CC-Switch-v${finalAttrs.version}-Linux-x86_64.deb";
    hash = "sha256-aj4H3M+5+awFICaRvF9Znp8lPauOFrx+DwyvK5e1R4s=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    dpkg
    wrapGAppsHook3
  ];

  buildInputs = [
    (lib.getLib stdenv.cc.cc)
    # Tauri/WebKit2GTK 直接 NEEDED 的库
    cairo
    dbus
    fontconfig
    gdk-pixbuf
    glib
    glib-networking
    gsettings-desktop-schemas
    gtk3
    libsoup_3
    openssl
    wayland
    webkitgtk_4_1
    xz

    # GTK/WebKit 的文本渲染与无障碍栈（WebKitWebProcess 依赖）
    at-spi2-atk
    atkmm
    harfbuzz
    pango

    # 系统托盘图标：libappindicator-sys 通过 dlopen 加载
    libayatana-appindicator

    # gdk-pixbuf 的 SVG loader（界面资源）
    librsvg

    # winit / GTK 在 X11 下用到的库，均为 dlopen 方式加载
    libglvnd
    libx11
    libxcursor
    libxext
    libxfixes
    libxi
    libxinerama
    libxrandr
    libxrender

    # tauri-plugin-opener 调用 xdg-open
    xdg-utils
  ];

  # autoPatchelfHook 只会处理 ELF 里 NEEDED 的库，dlopen 加载的库必须
  # 通过 runtimeDependencies 显式写进 RPATH（dlopen 会使用调用方的 DT_RUNPATH）
  runtimeDependencies = map lib.getLib [
    libayatana-appindicator
    libglvnd
    libx11
    libxcursor
    libxext
    libxfixes
    libxi
    libxinerama
    libxrandr
    libxrender
    wayland
  ];

  # 部分库（如 GTK 内部或 Rust 侧）是在别的 so 上下文里 dlopen 的，
  # 此时不会走主程序的 RPATH，因此再用 LD_LIBRARY_PATH 兜底；
  # 同时把 xdg-utils 加进 PATH，供 tauri-plugin-opener 调起 xdg-open。
  preFixup = ''
    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          libayatana-appindicator
          libglvnd
          libx11
          libxcursor
          libxext
          libxfixes
          libxi
          libxinerama
          libxrandr
          libxrender
          wayland
        ]
      }"
      --prefix PATH : "${lib.makeBinPath [ xdg-utils ]}"
    )
  '';

  unpackPhase = ''
    runHook preUnpack
    dpkg -x "$src" .
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    install -Dm755 usr/bin/cc-switch "$out/bin/cc-switch"
    install -Dm644 usr/share/applications/cc-switch.desktop \
      "$out/share/applications/cc-switch.desktop"

    # 桌面环境不会继承 profile 的 PATH，直接指向 store 路径
    substituteInPlace "$out/share/applications/cc-switch.desktop" \
      --replace-fail "Exec=cc-switch" "Exec=$out/bin/cc-switch" \
      --replace-fail "Icon=cc-switch" "Icon=$out/share/icons/hicolor/256x256@2/apps/cc-switch.png"

    for size in 32x32 128x128 256x256@2; do
      install -Dm644 "usr/share/icons/hicolor/$size/apps/cc-switch.png" \
        "$out/share/icons/hicolor/$size/apps/cc-switch.png"
    done

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "All-in-one assistant for Claude Code, Codex, OpenCode, Gemini CLI and other AI coding agents";
    longDescription = ''
      CC Switch is a cross-platform desktop app for managing and switching
      provider configurations for Claude Code, Codex, Gemini CLI and more AI
      coding tools. This package repackages the upstream Debian release for
      Linux.
    '';
    homepage = "https://ccswitch.io";
    downloadPage = "https://github.com/farion1231/cc-switch";
    changelog = "https://github.com/farion1231/cc-switch/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "cc-switch";
    maintainers = [
      {
        name = "rxda";
        github = "rxda";
      }
    ];
    # 约定字段：供 home-manager / NixOS 模块注册桌面项
    desktopFile = "${placeholder "out"}/share/applications/cc-switch.desktop";
  };
})
