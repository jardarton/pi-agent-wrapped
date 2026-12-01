context:
{
  config,
  lib,
  ...
}:
let
  inherit (context)
    bundledExtensionNames
    clarifyPackage
    cliproxyapiPackage
    codexConversionPackage
    codexGoalPackage
    dynamicWorkflowsPackage
    fffPackage
    metaOAuthPackage
    piResourcePackageType
    reviewPackage
    chromeCdpPackage
    ;
  enabledResourcePackages =
    lib.optionals config.pi.fff.enable [
      {
        package = fffPackage;
        extensions = [ "${fffPackage}/share/pi-packages/fff/src/index.ts" ];
      }
    ]
    ++ lib.optionals config.pi.dynamicWorkflows.enable [
      {
        package = dynamicWorkflowsPackage;
        extensions = [
          "${dynamicWorkflowsPackage}/share/pi-packages/dynamic-workflows/extensions/workflow.ts"
        ];
      }
    ]
    ++ lib.optionals config.pi.goal.enable [
      {
        package = codexGoalPackage;
        extensions = [ "${codexGoalPackage}/share/pi-packages/codex-goal/src/index.ts" ];
        prompts = [ "${codexGoalPackage}/share/pi-packages/codex-goal/prompts" ];
      }
    ]
    ++ lib.optionals config.pi.review.enable [
      {
        package = reviewPackage;
        extensions = [ "${reviewPackage}/share/pi-packages/pi-review/review.ts" ];
      }
    ]
    ++ lib.optionals config.pi.clarify.enable [
      {
        package = clarifyPackage;
        extensions = [ "${clarifyPackage}/share/pi-packages/clarify/extensions/clarify.ts" ];
      }
    ]
    ++ lib.optionals config.pi.metaOAuth.enable [
      {
        package = metaOAuthPackage;
        extensions = [ "${metaOAuthPackage}/share/pi-packages/meta-oauth/extensions/meta.ts" ];
      }
    ]
    ++ lib.optionals config.pi.chromeCdp.enable [
      {
        package = chromeCdpPackage;
        skills = [ "${chromeCdpPackage}/share/pi-packages/chrome-cdp/skills/chrome-cdp" ];
      }
    ]
    ++ lib.optionals config.pi.codexConversion.enable [
      {
        package = codexConversionPackage;
        extensions = [
          "${codexConversionPackage}/share/pi-packages/codex-conversion/dist/index.js"
        ];
      }
    ]
    ++ lib.optionals config.pi.cliproxyapi.enable [
      {
        package = cliproxyapiPackage;
        # Only the provider; upstream's second extension (tps.ts) is an optional
        # runtime/TPS toast and is left out.
        extensions = [
          "${cliproxyapiPackage}/share/pi-packages/cliproxyapi-provider/extensions/index.ts"
        ];
      }
    ];
in
{
  options.pi = {
    resourcePackages = lib.mkOption {
      type = lib.types.listOf piResourcePackageType;
      default = [ ];
      description = "Nix-built Pi packages exposed as generated settings resources.";
    };

    localSkills = lib.mkOption {
      type = lib.types.listOf (
        lib.types.enum (
          builtins.attrNames (
            lib.filterAttrs (_: type: type == "directory") (builtins.readDir ../../../skills)
          )
        )
      );
      default = [ ];
      example = [
        "librarian"
        "session-reader"
      ];
      description = "Local bundled skill directories from ./skills to expose to Pi.";
    };

    skills = lib.mkOption {
      type = lib.types.listOf (
        lib.types.oneOf [
          lib.types.path
          lib.types.package
          lib.types.str
        ]
      );
      default = [ ];
      example = lib.literalExpression ''
        [
          ./skills/my-skill
          "''${inputs.agent-skills}/skills/commit"
          "~/work-skills"
        ]
      '';
      description = ''
        Additional skill file or directory paths to expose to Pi via generated
        `settings.json`. Accepts Nix paths, derivations, and runtime path strings.
      '';
    };

    bundledExtensions = lib.mkOption {
      type = lib.types.listOf (lib.types.enum bundledExtensionNames);
      default = [ ];
      example = bundledExtensionNames;
      description = "Bundled extension names to expose to Pi.";
    };

    fff.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to expose the packaged fff file-finder/grep extension.";
    };

    dynamicWorkflows.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to expose the packaged dynamic workflow extension.";
    };

    goal.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to expose the packaged Codex-style goal extension and prompt template.";
    };

    review.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to expose the packaged Earendil code review extension and its Git dependencies.";
    };

    clarify.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to expose the packaged prompt clarification extension.";
    };

    metaOAuth.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to expose the OAuth-only Meta Model API provider extension.";
    };

    chromeCdp.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to expose the packaged chrome-cdp skill for interacting with a live local browser session.";
    };

    codexConversion.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to expose the packaged pi-codex-conversion extension, which gives GPT models Codex-shaped tools and prompt handling.";
    };
  };

  config.pi.resourcePackages = lib.mkBefore enabledResourcePackages;
}
