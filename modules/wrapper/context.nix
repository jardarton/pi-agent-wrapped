{
  config,
  lib,
  pkgs,
  wlib,
}:
let
  jsonFmtType = wlib.types.structuredValueWith { typeName = "JSON"; };
  localSkillsDir = pkgs.runCommand "pi-wrapped-skills" { } ''
    mkdir -p "$out"
    ${lib.concatMapStringsSep "\n" (skill: ''
      mkdir -p "$out/$(dirname ${lib.escapeShellArg skill})"
      cp -R ${../../skills}/${skill} "$out/${lib.escapeShellArg skill}"
    '') config.pi.localSkills}
    chmod -R u+w "$out"
    ${lib.optionalString (config.pi.librarian.mode == "tool") ''
      rm -rf "$out/librarian"
    ''}
  '';
  resourceDirs = {
    skills = localSkillsDir;
    prompts = ../../prompts;
    themes = ../../themes;
    extensions = ../../extensions;
  };
  piPackages = import ../../packages {
    inherit pkgs;
    piPackage = config.package;
  };
  agentTools = piPackages.pi-agent-tools;
  piResources = piPackages.pi-resources;
  fffPackage = piPackages.pi-fff;
  dynamicWorkflowsPackage = piPackages.pi-dynamic-workflows;
  codexGoalPackage = piPackages.pi-codex-goal;
  reviewPackage = piPackages.pi-review;
  clarifyPackage = piPackages.pi-clarify;
  metaOAuthPackage = piPackages.pi-meta-oauth;
  chromeCdpPackage = piPackages.pi-chrome-cdp;
  codexConversionPackage = piPackages.pi-codex-conversion;
  cliproxyapiPackage = piPackages.pi-cliproxyapi-provider;
  bundledExtensionPath = name: "${piResources}/share/pi-resources/extensions/${name}.ts";
  bundledExtensionNames = [
    "better-openai"
    "clanker-working-messages"
    "context"
    "explore"
    "gpt-subagent"
    "host-statusline"
    "idle-timer"
    "librarian"
    "multi-edit"
    "split-fork"
    "todos"
    "tree-summary-model"
  ];
  bundledExtensionPaths = map bundledExtensionPath (
    lib.filter (
      name:
      builtins.elem name config.pi.bundledExtensions
      && (name != "librarian" || config.pi.librarian.mode == "tool")
    ) bundledExtensionNames
  );
  gondolinExtensionPath = bundledExtensionPath "gondolin";
  piResourcePackageType = lib.types.submodule {
    options = {
      package = lib.mkOption {
        type = lib.types.package;
        description = "Nix package providing Pi resources.";
      };

      extensions = lib.mkOption {
        type = lib.types.listOf jsonFmtType;
        default = [ ];
        description = "Extension paths exposed by this Pi resource package.";
      };

      skills = lib.mkOption {
        type = lib.types.listOf jsonFmtType;
        default = [ ];
        description = "Skill directories exposed by this Pi resource package.";
      };

      prompts = lib.mkOption {
        type = lib.types.listOf jsonFmtType;
        default = [ ];
        description = "Prompt directories exposed by this Pi resource package.";
      };

      themes = lib.mkOption {
        type = lib.types.listOf jsonFmtType;
        default = [ ];
        description = "Theme directories exposed by this Pi resource package.";
      };
    };
  };
  resourcePackageResources = name: lib.concatMap (pkg: pkg.${name}) config.pi.resourcePackages;
  defaultModelParts = lib.splitString "/" config.pi.defaultModel;
  generatedDefaultModel =
    if config.pi.defaultModel == null then
      { }
    else if builtins.length defaultModelParts > 1 then
      {
        defaultProvider = builtins.head defaultModelParts;
        defaultModel = lib.concatStringsSep "/" (builtins.tail defaultModelParts);
      }
    else
      {
        defaultModel = config.pi.defaultModel;
      };
  generatedExtensions =
    bundledExtensionPaths
    ++ lib.optionals config.pi.gondolin.enable [ gondolinExtensionPath ]
    ++ lib.optionals config.pi.nixOptions.enable [
      "${piResources}/share/pi-resources/extensions/nix-options.ts"
    ]
    ++ resourcePackageResources "extensions";
in
{
  inherit
    agentTools
    bundledExtensionNames
    bundledExtensionPath
    chromeCdpPackage
    clarifyPackage
    cliproxyapiPackage
    codexConversionPackage
    codexGoalPackage
    dynamicWorkflowsPackage
    fffPackage
    generatedDefaultModel
    generatedExtensions
    jsonFmtType
    localSkillsDir
    metaOAuthPackage
    piPackages
    piResourcePackageType
    piResources
    resourceDirs
    resourcePackageResources
    reviewPackage
    ;
}
