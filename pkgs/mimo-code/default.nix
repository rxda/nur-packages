{
  lib,
  stdenv,
  autoPatchelfHook,
  fetchurl,
}:

let
  releaseAsset =
    if stdenv.hostPlatform.system == "x86_64-linux" then
      {
        name = "mimocode-linux-x64.tar.gz";
        hash = "sha256-NTCSei1p6w+AnBH2Y+zWk5uCwLWY/w++H4L0Mddkygw=";
      }
    else if stdenv.hostPlatform.system == "aarch64-linux" then
      {
        name = "mimocode-linux-arm64.tar.gz";
        hash = "sha256-dJ6ocEzpjTAOHRYvr5gu0KN5X6tIvZhMHlyA8ucrAQE=";
      }
    else
      throw "mimo-code: unsupported platform ${stdenv.hostPlatform.system}";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "mimo-code";
  version = "0.1.15";

  src = fetchurl {
    url = "https://github.com/XiaomiMiMo/MiMo-Code/releases/download/v${finalAttrs.version}/${releaseAsset.name}";
    inherit (releaseAsset) hash;
  };

  nativeBuildInputs = [ autoPatchelfHook ];

  dontStrip = true;

  unpackPhase = ''
    runHook preUnpack
    tar -xzf "$src"
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall
    install -Dm755 mimo "$out/bin/mimo"
    runHook postInstall
  '';

  meta = {
    description = "Terminal-native AI coding assistant by Xiaomi MiMo";
    homepage = "https://github.com/XiaomiMiMo/MiMo-Code";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ rxda ];
    mainProgram = "mimo";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
