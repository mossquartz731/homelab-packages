{ stdenvNoCC, fetchurl }:

# Gitea's official static binary, unbuilt: nixpkgs ships only the 3.x runner.
# Use nixpkgs' own once it carries the 6.x line. A Renovate PR moving the
# version fails on the stale hashes until they are refreshed from the
# release's checksums.txt.
let
  # renovate: datasource=gitea-releases depName=gitea/runner
  version = "6.2.1";
  arch = { x86_64-linux = "amd64"; aarch64-linux = "arm64"; }.${stdenvNoCC.hostPlatform.system};
  hash = {
    amd64 = "sha256:86e379c4b012f747c764a1e675e53dde6f6b9cccd728d570296f30287b71064e";
    arm64 = "sha256:d3da600a01553fb0cd26b9ff78768e7bf0d25e546d91a2c00a26964bf0b4a757";
  }.${arch};
in
stdenvNoCC.mkDerivation {
  pname = "gitea-runner";
  inherit version;
  src = fetchurl {
    url = "https://gitea.com/gitea/runner/releases/download/v${version}/gitea-runner-${version}-linux-${arch}";
    inherit hash;
  };
  dontUnpack = true;
  installPhase = "install -Dm755 $src $out/bin/gitea-runner";
  meta.mainProgram = "gitea-runner";
}
