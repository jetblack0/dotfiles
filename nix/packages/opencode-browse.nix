# ----------------------------------------------------------------------------
# OpenCode Browse: the MCP server behind the browser extension of the same
# name. Not in nixpkgs. Upstream ships the binary only through npm.
# The extension updates itself from the web store; bump this along with it.
# ----------------------------------------------------------------------------
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
}:

let
  version = "0.5.4";
  sources = {
    x86_64-linux = {
      arch = "x64";
      hash = "sha256-g/oe8bskODYjNQn2I2iwDDe7z2LpNzDVWsrraEjVuX0=";
    };
    aarch64-linux = {
      arch = "arm64";
      hash = "sha256-kiqnWGto+WyT0pLMZRQy+cPxRaP36cBTJocFCEwnQxY=";
    };
  };
  source = sources.${stdenv.hostPlatform.system};
in
stdenv.mkDerivation {
  pname = "opencode-browse";
  inherit version;

  src = fetchurl {
    url = "https://registry.npmjs.org/@opencode/browse-linux-${source.arch}/-/browse-linux-${source.arch}-${version}.tgz";
    inherit (source) hash;
  };

  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 bin/browse "$out/bin/browse"
    runHook postInstall
  '';

  meta = {
    description = "Lets agents use the real browser, through an extension";
    homepage = "https://github.com/anomalyco/browse";
    license = lib.licenses.mit;
    mainProgram = "browse";
    platforms = builtins.attrNames sources;
  };
}
