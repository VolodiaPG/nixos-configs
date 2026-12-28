# caveman's CLI, from the npm tarball. It has no npm dependencies.
#
# Its companion Go programs are not here: the first `caveman <agent>` in a
# terminal downloads them, with their signatures, into ~/.caveman/bin.
{
  lib,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  nodejs,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "caveman";
  version = "5.1.0";

  src = fetchurl {
    url = "https://registry.npmjs.org/@caveman-ai/cli/-/cli-${finalAttrs.version}.tgz";
    hash = "sha256-6UwWSWCXqgt8DykQji8jfu5y+Zoako7TxVQbQI/l5ws=";
  };

  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/caveman
    cp -r dist package.json $out/lib/caveman/
    makeWrapper ${lib.getExe nodejs} $out/bin/caveman \
      --add-flags $out/lib/caveman/dist/index.js
    runHook postInstall
  '';

  meta = {
    description = "Runs coding agents through a local context compression proxy";
    homepage = "https://getcaveman.dev";
    license = lib.licenses.asl20;
    mainProgram = "caveman";
  };
})
