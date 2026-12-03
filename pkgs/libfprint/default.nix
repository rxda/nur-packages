{
  lib,
  stdenv,
  fetchFromGitHub,
  pkg-config,
  meson,
  python3,
  ninja,
  gusb,
  pixman,
  glib,
  gobject-introspection,
  cairo,
  libgudev,
  udevCheckHook,
  gtk-doc,
  docbook-xsl-nons,
  docbook_xml_dtd_43,
  openssl,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "libfprint";
  version = "1.94.7+tod1";
  outputs = [
    "out"
    "devdoc"
  ];

  src = fetchFromGitHub {
    owner = "pustoslov";
    repo = "libfprint-0c1a";
    rev = "963f4a697bc3a9fb753e63359b8e111b7a9fe7f9";
    hash = "sha256-K/3q26ftQkROO3WLYzSQY9noBejBUhpNOPbKGQ0fqgQ=";
  };

  postPatch = ''
    patchShebangs \
      tests/unittest_inspector.py \
      tests/virtual-image.py \
      tests/umockdev-test.py \
      tests/test-generated-hwdb.sh \
      libfprint/tod/tests/check-library-symbols.sh
  '';

  nativeBuildInputs = [
    pkg-config
    meson
    ninja
    gtk-doc
    docbook-xsl-nons
    docbook_xml_dtd_43
    gobject-introspection
    udevCheckHook
  ];

  buildInputs = [
    gusb
    pixman
    glib
    cairo
    libgudev
    openssl
  ];

  mesonFlags = [
    # The virtual drivers are required by fprintd's test suite.
    "-Ddrivers=elan,virtual_image,virtual_device,virtual_device_storage"
    "-Dudev_rules_dir=${placeholder "out"}/lib/udev/rules.d"
    # The elan driver needs neither hwdb nor udev.pc (systemd >= 248 ships the hwdb).
    "-Dudev_hwdb=disabled"
  ];

  nativeInstallCheckInputs = [
    (python3.withPackages (p: with p; [ pygobject3 ]))
  ];

  doCheck = false;

  doInstallCheck = true;

  installCheckPhase = ''
    runHook preInstallCheck

    ninjaCheckPhase

    runHook postInstallCheck
  '';

  meta = {
    homepage = "https://github.com/pustoslov/libfprint-0c1a";
    description = "Experimental libfprint fork with support for the ELAN 04f3:0c1a fingerprint sensor";
    license = lib.licenses.lgpl21Only;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ rxda ];
  };
})
