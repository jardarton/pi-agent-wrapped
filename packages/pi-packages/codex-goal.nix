{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage rec {
  pname = "pi-package-codex-goal";
  version = "0.7.11";

  src = fetchFromGitHub {
    owner = "fitchmultz";
    repo = "pi-codex-goal";
    rev = "c24b9bb6ac6e5589b8503776f4810234ee857890";
    hash = "sha256-xqP0xTAMnS1ZBg0BYQrRKULECsY6VNwoCjHlpKykfU4=";
  };

  # Upstream preserves sent Goal history and cancels stale work at delivery.
  npmDepsHash = "sha256-MGwdWK5aPaMfoaD5EVI/DyrfkqAJGwcJIodbdTLjNq8=";
  npmDepsFetcherVersion = 2;

  buildPhase = ''
    runHook preBuild
    npm run typecheck
    npm test
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall

    package_dir="$out/share/pi-packages/codex-goal"
    mkdir -p "$package_dir"
    cp package.json README.md CHANGELOG.md LICENSE "$package_dir/"
    cp -R extensions src prompts "$package_dir/"

    runHook postInstall
  '';

  meta = {
    description = "Codex-style goal tracking and continuation for Pi";
    homepage = "https://github.com/fitchmultz/pi-codex-goal";
    license = lib.licenses.mit;
  };
}
