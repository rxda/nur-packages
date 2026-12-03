{
  lib,
  stdenv,
  fetchFromGitLab,
  pkg-config,
  gobject-introspection,
  meson,
  ninja,
  perl,
  gettext,
  gtk-doc,
  libxslt,
  docbook-xsl-nons,
  docbook_xml_dtd_412,
  glib,
  gusb,
  dbus,
  polkit,
  nss,
  pam,
  systemdLibs,
  libfprint,
  python3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "fprinted";
  # 1.94.5 requires libfprint >= 1.94.9; the 0c1a fork is based on 1.94.7.
  version = "1.94.3";
  outputs = [
    "out"
    "devdoc"
  ];

  src = fetchFromGitLab {
    domain = "gitlab.freedesktop.org";
    owner = "libfprint";
    repo = "fprintd";
    tag = "v${finalAttrs.version}";
    hash = "sha256-shH+ctQAx4fpTMWTmo3wB45ZS38Jf8RknryPabfZ6QE=";
  };

  nativeBuildInputs = [
    pkg-config
    meson
    ninja
    perl
    gettext
    gtk-doc
    python3
    libxslt
    dbus
    docbook-xsl-nons
    docbook_xml_dtd_412
  ];

  buildInputs = [
    glib
    polkit
    nss
    pam
    systemdLibs
    libfprint
  ];

  nativeCheckInputs = with python3.pkgs; [
    gobject-introspection
    python-dbusmock
    dbus-python
    pygobject3
    pycairo
    pypamtest
    gusb
  ];

  mesonFlags = [
    "-Dgtk_doc=true"
    "-Dpam_modules_dir=${placeholder "out"}/lib/security"
    "-Dsysconfdir=${placeholder "out"}/etc"
    "-Ddbus_service_dir=${placeholder "out"}/share/dbus-1/system-services"
    "-Dsystemd_system_unit_dir=${placeholder "out"}/lib/systemd/system"
  ];

  env = {
    PKG_CONFIG_DBUS_1_INTERFACES_DIR = "${placeholder "out"}/share/dbus-1/interfaces";
    PKG_CONFIG_POLKIT_GOBJECT_1_POLICYDIR = "${placeholder "out"}/share/polkit-1/actions";
    PKG_CONFIG_DBUS_1_DATADIR = "${placeholder "out"}/share";
    LIBRARY_PATH = lib.makeLibraryPath [ python3.pkgs.pypamtest ];
  };

  mesonCheckFlags = [
    # PAM related checks are timing out.
    "--no-suite"
    "PAM"
  ];

  patches = [
    ./skip-test-test_removal_during_enroll.patch
  ];

  postPatch = ''
    patchShebangs \
      po/check-translations.sh \
      tests/unittest_inspector.py

    substituteInPlace tests/fprintd.py \
      --replace "env['G_DEBUG'] = 'fatal-criticals'" ""
    substituteInPlace tests/meson.build \
      --replace "'G_DEBUG=fatal-criticals'," ""
  '';

  meta = {
    homepage = "https://fprint.freedesktop.org/";
    description = "D-Bus daemon that offers libfprint functionality over D-Bus, using the libfprint-0c1a fork";
    license = lib.licenses.gpl2Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ rxda ];
  };
})
