{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  nodejs,
  piPackage,
}:

stdenvNoCC.mkDerivation rec {
  pname = "pi-meta-oauth";
  version = "0.7.8";

  src = fetchFromGitHub {
    owner = "BlockedPath";
    repo = "pi-meta-oauth";
    rev = "57a14c02ad237a92008f2d2a7c81ad89d1bbc408";
    hash = "sha256-4IIMlutlBzv3K/ltrMs750gfS+zJ/E+wXHZC0jk3SUA=";
  };

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    package_dir="$out/share/pi-packages/meta-oauth"
    mkdir -p "$package_dir"
    cp package.json LICENSE README.md "$package_dir/"
    cp -R extensions src "$package_dir/"

    runHook postInstall
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ nodejs ];
  installCheckPhase = ''
    runHook preInstallCheck
    export HOME=$(mktemp -d)
    export XDG_CACHE_HOME="$HOME/.cache"
    META_OAUTH_PACKAGE_DIR="$out/share/pi-packages/meta-oauth" \
      PI_PACKAGE_DIR="${piPackage}/lib/node_modules/@earendil-works/pi-coding-agent" \
      node --test ${./meta-oauth-load.test.mjs}
    runHook postInstallCheck
  '';

  meta = {
    description = "OAuth-only Meta Model API provider extension for Pi";
    homepage = "https://github.com/BlockedPath/pi-meta-oauth";
    license = lib.licenses.mit;
  };
}
