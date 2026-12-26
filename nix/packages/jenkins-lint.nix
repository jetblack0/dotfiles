# ----------------------------------------------------------------------------
# Offline Jenkinsfile linter, used by nvim. Not in nixpkgs.
# ----------------------------------------------------------------------------
{
  lib,
  stdenvNoCC,
  fetchurl,
}:

let
  hashes = {
    x86_64-linux = "sha256-BPYZqWGg9leLTJQUAAepJdU3qEqG/d0yU/LorFSc2Qc=";
    aarch64-linux = "sha256-2kKzOUbfKxB5ljS8DsoYgOVOOfEVGpZrHBRoWVCFK0U=";
  };
  inherit (stdenvNoCC.hostPlatform) system;
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "jenkins-lint";
  version = "2.6.1";

  # static builds, nothing to patch
  src = fetchurl {
    url = "https://github.com/jenkinsci/jenkins-lint/releases/download/v${finalAttrs.version}/jenkins-lint-${stdenvNoCC.hostPlatform.parsed.cpu.name}-unknown-linux-musl.tar.gz";
    hash = hashes.${system};
  };

  sourceRoot = ".";

  installPhase = ''
    runHook preInstall
    install -Dm755 jenkins-lint "$out/bin/jenkins-lint"
    runHook postInstall
  '';

  meta = {
    description = "Offline linter for Jenkins pipelines and shared libraries";
    homepage = "https://github.com/jenkinsci/jenkins-lint";
    license = lib.licenses.mit;
    mainProgram = "jenkins-lint";
    platforms = lib.attrNames hashes;
  };
})
