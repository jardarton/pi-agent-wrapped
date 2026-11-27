{
  config,
  lib,
  ...
}:
{
  options.pi = {
    gondolin = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Whether to declaratively load the bundled Gondolin routing extension and start with Gondolin enabled.";
      };

      imagePath = lib.mkOption {
        type = lib.types.nullOr (lib.types.either lib.types.str lib.types.package);
        default = null;
        example = "./result-gondolin-image";
        description = "Preferred Gondolin guest asset directory. When null, the launcher falls back to a cwd-local `.#gondolin-image` flake output, then `GONDOLIN_IMAGE_PATH`, then Gondolin's own default image resolution.";
      };

      guestMountPath = lib.mkOption {
        type = lib.types.str;
        default = "/workspace";
        description = "Guest mount path exported as `PI_GONDOLIN_GUEST_MOUNT_PATH` when `pi.gondolin.enable = true`.";
      };
    };

    librarian = {
      mode = lib.mkOption {
        type = lib.types.enum [
          "tool"
          "skill"
        ];
        default = "tool";
        example = "skill";
        description = ''
          How to expose Librarian.

          `tool` loads the deterministic librarian tool, which additionally requires
          `librarian` in `pi.bundledExtensions`, and removes any `librarian` entry from
          `pi.localSkills` so the skill does not shadow the tool. Listing `librarian` in
          `pi.localSkills` alongside this mode is therefore harmless and has no effect.

          `skill` exposes the librarian skill from `pi.localSkills` and never loads the
          tool. Requesting the `librarian` extension in that mode is an error rather than
          a silently dropped extension.
        '';
        apply =
          mode:
          if mode == "skill" && builtins.elem "librarian" config.pi.bundledExtensions then
            throw "pi.librarian.mode = \"skill\" cannot be combined with \"librarian\" in pi.bundledExtensions: the librarian tool is not loaded in skill mode. Remove it from pi.bundledExtensions, or set pi.librarian.mode = \"tool\"."
          else
            mode;
      };
    };

    nixOptions.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to load the Nix flake module-option discovery and inspection tool.";
    };

    betterOpenAI.imageTool.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether the bundled Better OpenAI extension registers the agent-callable openai_image tool. The /openai-image command and other extension functionality remain available when disabled.";
    };

    cliproxyapi = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Whether to load the CLIProxyAPI provider extension, which discovers models from a CLIProxyAPI server and registers them as a Pi provider.";
      };

      baseUrl = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "https://cli-proxy-api.example.com";
        description = "CLIProxyAPI root URL exported as CLIPROXYAPI_BASE_URL. When null, the extension's own configuration or default applies.";
      };

      apiKeyFile = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = "Path to a file containing the CLIProxyAPI client key. The launcher reads it at start and exports CLIPROXYAPI_API_KEY unless that is already set, so the key stays out of the Nix store and Pi's state.";
      };
    };

    explore.thinking = lib.mkOption {
      type = lib.types.nullOr (
        lib.types.enum [
          "off"
          "minimal"
          "low"
          "medium"
          "high"
          "xhigh"
          "max"
        ]
      );
      default = null;
      example = "medium";
      description = ''
        Thinking level for the bundled explore scout, exported as `PI_EXPLORE_THINKING`.
        It is passed to the scout as `--thinking`, so it applies to every explore model
        candidate, overrides any `:<level>` suffix on them, and is clamped to what each
        model supports. `null` keeps the per-model default of `low`. It does not affect
        `/tree` summaries or compaction.
      '';
    };

    cheapModels = {
      primary = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "openai-codex/gpt-6-luna";
        description = "Primary cheap model exported as `PI_CHEAP_MODEL` for shared explore/tree/compaction model selection.";
      };

      fallbacks = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        example = [
          "github-copilot/gpt-5.4-mini"
          "anthropic/claude-haiku-4-5"
        ];
        description = "Fallback cheap models exported as `PI_CHEAP_FALLBACK_MODELS` for shared explore/tree/compaction model selection.";
      };

      treeSummary.enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Whether the bundled tree-summary-model extension overrides Pi's /tree summarizer with cheap-model selection.";
      };

      compaction.enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Whether the bundled tree-summary-model extension overrides Pi's session compaction model with cheap-model selection.";
      };
    };

  };
}
