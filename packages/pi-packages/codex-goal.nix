{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage rec {
  pname = "pi-package-codex-goal";
  version = "0.7.12";

  src = fetchFromGitHub {
    owner = "fitchmultz";
    repo = "pi-codex-goal";
    rev = "e5e4ae5fcddbda2a0800df2145d07cab4e463e6f";
    hash = "sha256-Q1mNxIdOdMIkBCzwQbAK6QJqlvQOaxW53ypJU1GWA9k=";
  };

  # Upstream preserves sent Goal history and cancels stale work at delivery.
  npmDepsHash = "sha256-CDEff/cNMz+mkyY2cvXnxsnV6RjEtEJAZMO/BoMQbPI=";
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
