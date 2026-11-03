{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
}:

buildNpmPackage rec {
  pname = "pi-package-codex-goal";
  version = "0.7.7";

  src = fetchFromGitHub {
    owner = "fitchmultz";
    repo = "pi-codex-goal";
    rev = "bb237d97d549c03308871a53ed47691dfdf408b2";
    hash = "sha256-Bi1FNjc+gkwSRiXeqyuCI7SxpwTrYP/v38V6/aVA+hY=";
  };

  # Upstream preserves sent Goal history and cancels stale work at delivery.
  npmDepsHash = "sha256-ST/BfxozR0ougftkhDwDpAQBJvodbtr4S0noXRX6X0Q=";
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
