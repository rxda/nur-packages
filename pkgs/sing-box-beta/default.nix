{
  buildGoModule,
  coreutils,
  fetchFromGitHub,
  installShellFiles,
  nix-update-script,
}:

buildGoModule rec {
  pname = "sing-box";
  version = "1.15.0-beta.8";

  src = fetchFromGitHub {
    owner = "SagerNet";
    repo = "sing-box";
    rev = "v${version}";
    hash = "sha256-g/zI4vfWq7CF/JR9RLs4QNOCcRTnIoif/Jjf31SxYtw=";
  };

  vendorHash = "sha256-09a3aSk1AjB2t9u451zmPFJqes3EUFnX239gr/s63Dk=";

  tags = [
    "with_quic"
    "with_dhcp"
    "with_wireguard"
    "with_utls"
    "with_acme"
    "with_clash_api"
    "with_gvisor"
    "with_tailscale"
  ];

  subPackages = [ "cmd/sing-box" ];

  nativeBuildInputs = [ installShellFiles ];

  ldflags = [
    "-X github.com/sagernet/sing-box/constant.Version=${version}"
  ];

  postInstall = ''
    installShellCompletion release/completions/sing-box.{bash,fish,zsh}

    substituteInPlace release/config/sing-box{,@}.service \
      --replace-fail "/usr/bin/sing-box" "$out/bin/sing-box" \
      --replace-fail "/bin/kill" "${coreutils}/bin/kill"
    install -Dm444 -t "$out/lib/systemd/system/" release/config/sing-box{,@}.service

    install -Dm444 release/config/sing-box-split-dns.xml $out/share/dbus-1/system.d/sing-box-split-dns.conf
  '';

  passthru.updateScript = nix-update-script {
    extraArgs = [
      "--version"
      "unstable"
    ];
  };
}
