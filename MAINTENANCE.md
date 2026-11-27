# Maintenance

## Pinned upstreams

### FFF Pi package

`packages/pi-packages/fff.nix` builds `@ff-labs/pi-fff` as a Nix Pi resource package instead of using Pi's runtime package loader:

- repo: <https://github.com/dmtrKovalenko/fff>
- extension used: `packages/pi-fff/src/index.ts`
- flake package: `.#pi-fff`
- wrapper option: `pi.resourcePackages`

Update steps:

```bash
rev=$(git ls-remote https://github.com/dmtrKovalenko/fff HEAD | awk '{print $1}')
```

Then update `rev` in `packages/pi-packages/fff.nix`, temporarily replace the source `hash`, `npmDepsHash`, and `cargoDeps.hash` with `lib.fakeHash`, and run:

```bash
nix build .#pi-fff
```

Nix will print each expected hash. Replace the fake hashes, then run:

```bash
nix fmt
nix build .#p .#pi-fff
```

Sanity checks:

```bash
node --input-type=module - <<'JS'
import { FileFinder } from './result-1/share/pi-packages/fff/node_modules/@ff-labs/fff-node/dist/index.js';
console.log(typeof FileFinder);
JS
```

Launch Pi with a temporary state dir and confirm generated settings has `packages = []` and an FFF extension path under `/nix/store/.../share/pi-packages/fff/src/index.ts`.

### Dynamic workflows Pi package

`packages/pi-packages/dynamic-workflows.nix` builds `pi-dynamic-workflows` as a Nix Pi resource package instead of using Pi's runtime package loader:

- repo: <https://github.com/Michaelliv/pi-dynamic-workflows>
- extension used: `extensions/workflow.ts`
- flake package: `.#pi-dynamic-workflows`
- wrapper option: `pi.resourcePackages`

Update steps:

```bash
rev=$(git ls-remote https://github.com/Michaelliv/pi-dynamic-workflows HEAD | awk '{print $1}')
nix flake prefetch --json "github:Michaelliv/pi-dynamic-workflows/$rev"
```

Then update `rev` and source `hash` in `packages/pi-packages/dynamic-workflows.nix`, temporarily replace `npmDepsHash` with `lib.fakeHash`, and run:

```bash
nix build .#pi-dynamic-workflows
```

Nix will print the expected npm dependency hash. Replace the fake hash, then run:

```bash
nix fmt
nix build .#p .#pi-dynamic-workflows
```

The upstream lockfile currently omits integrity fields for three nested `@earendil-works/*` packages. Keep or refresh the `postPatch` integrity substitutions as needed.

### Codex goal Pi package

`packages/pi-packages/codex-goal.nix` builds `pi-codex-goal` as a Nix Pi resource
package:

- repo: <https://github.com/fitchmultz/pi-codex-goal>
- extension used: `src/index.ts`
- flake package: `.#pi-codex-goal`
- wrapper option: `pi.goal.enable` (disabled by default)
- upstream Pi support floor: 1.5.0

Update the version, revision, and source hash from upstream:

```bash
rev=$(git ls-remote https://github.com/fitchmultz/pi-codex-goal HEAD | awk '{print $1}')
nix flake prefetch --json "github:fitchmultz/pi-codex-goal/$rev"
```

Then temporarily replace `npmDepsHash` with `lib.fakeHash`, build
`.#pi-codex-goal`, and replace it with the reported hash. The build runs upstream
TypeScript checks and the full test suite. Finally run:

```bash
nix fmt
nix build .#pi-codex-goal .#p
```

The former continuation-cache patch is superseded by upstream #109. See
[continuation caching](packages/pi-packages/codex-goal/README.md) before changing
history or stale-work handling.

### Built-in MCP support

MCP support is built into Pi. The separate `pi-mcp-adapter` package and
`pi.mcpAdapter.enable` option have been removed; consumers should remove that
option and use Pi's native MCP configuration instead.

### Pi review package

`packages/pi-packages/review.nix` builds Earendil's `pi-review` extension as a Nix Pi resource package instead of using Pi's runtime package loader:

- repo: <https://github.com/earendil-works/pi-review>
- extension used: `review.ts`
- flake package: `.#pi-review`
- wrapper option: `pi.review.enable` (disabled by default)

Update the pinned revision and source hash with:

```bash
rev=$(git ls-remote https://github.com/earendil-works/pi-review HEAD | awk '{print $1}')
nix flake prefetch --json "github:earendil-works/pi-review/$rev"
```

Then temporarily replace `npmDepsHash` with `lib.fakeHash` and run:

```bash
nix build .#pi-review
```

Replace the reported hash, then run:

```bash
nix fmt
nix build .#pi-review .#p
```

### Pi clarify package

`packages/pi-packages/clarify.nix` packages the `pi-clarify` prompt rewriting
extension as a Nix Pi resource package:

- repo: <https://github.com/dodo-reach/pi-clarify>
- extension used: `extensions/clarify.ts`
- flake package: `.#pi-clarify`
- wrapper option: `pi.clarify.enable` (disabled by default)

Update the pinned version, revision, and source hash with:

```bash
rev=$(git ls-remote https://github.com/dodo-reach/pi-clarify HEAD | awk '{print $1}')
nix flake prefetch --json "github:dodo-reach/pi-clarify/$rev"
```

Then run:

```bash
nix fmt
nix build .#pi-clarify .#p
```

### Meta OAuth package

`packages/pi-packages/meta-oauth.nix` packages only the Meta Model API provider
and OAuth flow from `pi-meta-oauth`:

- repo: <https://github.com/BlockedPath/pi-meta-oauth>
- extension used: `extensions/meta.ts`
- flake package: `.#pi-meta-oauth`
- wrapper option: `pi.metaOAuth.enable` (disabled by default)

The media and voice extension entry points are deliberately not copied into the
package output. Update the pinned version, revision, and source hash with:

```bash
rev=$(git ls-remote https://github.com/BlockedPath/pi-meta-oauth HEAD | awk '{print $1}')
nix flake prefetch --json "github:BlockedPath/pi-meta-oauth/$rev"
```

Then run:

```bash
nix fmt
nix build .#pi-meta-oauth .#p
```

### CLIProxyAPI provider package

`packages/pi-packages/cliproxyapi-provider.nix` packages the CLIProxyAPI provider
extension from `pi-cliproxyapi-provider`:

- repo: <https://github.com/router-for-me/pi-cliproxyapi-provider>
- extension used: `extensions/index.ts` (the optional `extensions/tps.ts` is not loaded)
- flake package: `.#pi-cliproxyapi-provider`
- wrapper option: `pi.cliproxyapi.enable` (disabled by default)

The extension patches Pi's `openai-codex-responses` WebSocket transport by matching
its source, and stops loading when that source changes. After updating Pi, run a
profile with `pi.cliproxyapi.enable = true` against a CLIProxyAPI server and send a
prompt to a `cliproxyapi/...` model. Update the pinned version, revision, and source
hash with:

```bash
rev=$(git ls-remote https://github.com/router-for-me/pi-cliproxyapi-provider HEAD | awk '{print $1}')
nix flake prefetch --json "github:router-for-me/pi-cliproxyapi-provider/$rev"
```

Then run:

```bash
nix fmt
nix build .#pi-cliproxyapi-provider .#p
```

### Chrome CDP skill package

`packages/pi-packages/chrome-cdp.nix` packages Pasky's `chrome-cdp` skill as a
Nix Pi resource package:

- repo: <https://github.com/pasky/chrome-cdp-skill>
- skill used: `skills/chrome-cdp`
- flake package: `.#pi-chrome-cdp`
- wrapper option: `pi.chromeCdp.enable` (disabled by default)

The package exposes the upstream script as `chrome-cdp` and patches the bundled
`SKILL.md` to use that stable command instead of cwd-dependent
`scripts/cdp.mjs` references. The replacement intentionally fails when the
expected upstream text disappears. On every update, review the new skill and
adjust the patch if upstream changes its command examples or script layout.

Update the pinned version, revision, and source hash with:

```bash
rev=$(git ls-remote https://github.com/pasky/chrome-cdp-skill HEAD | awk '{print $1}')
nix flake prefetch --json "github:pasky/chrome-cdp-skill/$rev"
```

Then run:

```bash
nix fmt
nix build .#pi-chrome-cdp .#p
```

### Codex conversion Pi package

`packages/pi-packages/codex-conversion.nix` builds the pidex fork of
`@howaboua/pi-codex-conversion` as a Nix Pi resource package:

- repo: <https://github.com/jardarton/pidex>
- extension used: `dist/index.js`
- flake package: `.#pi-codex-conversion`
- wrapper option: `pi.codexConversion.enable` (disabled by default)

This package differs from the others in three ways:

- Nix fetches a pinned pidex Git revision and compiles `dist/` from source. The
  repository uses a Bun workspace, so `codex-conversion/package-lock.json` is a
  Nix-only npm lock generated from the extension manifest. Build dependencies
  are pruned before the runtime package is installed.
- Code Mode needs a host binary that upstream downloads from the Codex release
  page on first use. `codex-conversion.nix` prefetches that release asset
  instead, so nothing is installed at runtime.

`codex-conversion/verify-upstream.mjs` runs after compilation and fails when the
pinned code-mode release drifts from pidex.

Update steps. First choose the pidex revision and read its package version:

```bash
rev=$(git -C ../pidex rev-parse HEAD)
jq -r .version ../pidex/packages/pi-codex-conversion/package.json
```

Put `version` and `rev` into `codex-conversion.nix`, replace its source hash with
`lib.fakeHash`, and build once to obtain the new source hash. Regenerate the
Nix-only lockfile when the pidex package manifest changes:

```bash
vendored=$PWD/packages/pi-packages/codex-conversion
tmp=$(mktemp -d)
cp ../pidex/packages/pi-codex-conversion/package.json "$tmp/"
(cd "$tmp" && npm install --package-lock-only --ignore-scripts --legacy-peer-deps)
cp "$tmp/package-lock.json" "$vendored/"
```

Every registry entry in the lock must have an `integrity` field;
`prefetch-npm-deps` rejects incomplete npm lock entries. npm omits the field for
the `@earendil-works/*` copies nested under `pi-coding-agent`, so fill them in with
the script in [Bundled extensions](#bundled-extensions), pointed at
`packages/pi-packages/codex-conversion/package-lock.json`.

Replace `npmDepsHash` with `lib.fakeHash`, run `nix build .#pi-codex-conversion`,
and put the reported hash back.

When the build reports that the code-mode host release moved, read the new
values out of the built source and update `hostRelease` and `hostAssets`:

```bash
node --input-type=module -e "
  const m = await import('./packages/pi-codex-conversion/dist/tools/code-mode/host-assets.js');
  console.log(m.HOST_RELEASE, JSON.stringify(m.HOST_ASSETS, null, 2));
"
```

The `sha256` values in `hostAssets` are upstream's hex digests, copied verbatim.

Then run:

```bash
nix fmt
nix build .#pi-codex-conversion .#p
```

Sanity checks:

```bash
find result/share/pi-packages/codex-conversion -type f -path '*/bin/*'
result/share/pi-packages/codex-conversion/code-mode/bin/*/codex-code-mode-host --help
```

Only the build platform's helpers should be present, and every one of them
should run: they are prebuilt glibc binaries patched by `autoPatchelfHook`.

### Vendored session-reader skill

`skills/session-reader/` is based on <https://github.com/HazAT/pi-config/tree/main/skills/session-reader>, currently from commit `6770b7fbe38823e0932b1315ce6188c91129462a` (the skill's latest upstream change is `ecf52fe6003e37f211cae5c50acba1398886abca`). It is intentionally vendored because wrapped Pi uses `PI_CODING_AGENT_SESSION_DIR` and Pi-relative skill paths rather than `~/.pi/agent/sessions` and `CLAUDE_SKILL_ROOT`.

When refreshing it, preserve those wrapper-specific changes and test the parser against a session under the active profile.

### Matt Pocock skills source

`module.nix` exposes a pinned snapshot of <https://github.com/mattpocock/skills> through `pi.mattPocockSkills.source`. Individual skills are opt-in via `pi.mattPocockSkills.skills`.

The default profile discovers and exposes all `skills/engineering/*` and `skills/in-progress/*` entries from that pinned source. It patches every default Matt Pocock skill with:

- `disable-model-invocation: true`

That keeps them available as manual skill commands without including them in the model-visible skill inventory. `skills/deprecated/*` and `skills/productivity/*` are intentionally ignored by default.

Update steps:

```bash
rev=$(git ls-remote https://github.com/mattpocock/skills HEAD | awk '{print $1}')
nix-prefetch-url --unpack "https://github.com/mattpocock/skills/archive/$rev.tar.gz"
```

Convert the printed base32 hash to SRI format:

```bash
nix hash convert --hash-algo sha256 --to sri <base32-hash>
```

Then update `rev` and `hash` in `module.nix`. You normally do not need code changes when adjusting which skills are exposed; configure that in your wrapper/module config via:

- `pi.mattPocockSkills.skills`
- `pi.mattPocockSkills.hiddenSkills`

Afterwards run:

```bash
nix fmt
nix flake show
nix flake check
```

This is the only option in the repository that needs import-from-derivation: the
default `pi.mattPocockSkills.skills` discovers its skill list with `builtins.readDir`
on the fetched source. Nothing else does, so the flag is only required when actually
evaluating a wrapper with the option enabled:

```bash
nix eval --allow-import-from-derivation --impure --raw --expr \
  'let f = builtins.getFlake (toString ./.); in
   (f.wrappers.pi.wrap {
     pkgs = import f.inputs.nixpkgs { system = builtins.currentSystem; };
     pi.mattPocockSkills.enable = true;
   }).drvPath'
```

## Cheap model fallbacks

`extensions/lib/model-selection.ts` contains the shared default cheap-model
and fallback list used by:

- `extensions/explore.ts`
- `extensions/tree-summary-model.ts` for `/tree` summaries
- `extensions/tree-summary-model.ts` for session compaction

The default is OpenAI Codex Terra at low reasoning, followed by GitHub Copilot,
with Claude Haiku as an early cheap fallback. If any of these model ids change
upstream, update the defaults in `extensions/lib/model-selection.ts` and rebuild
`.#pi-resources`.

Wrapper users can also set shared cheap-model env vars declaratively through:

- `pi.cheapModels.primary`
- `pi.cheapModels.fallbacks`
- `pi.cheapModels.treeSummary.enable`
- `pi.cheapModels.compaction.enable`

The explore scout's thinking level is separate: `pi.explore.thinking` exports
`PI_EXPLORE_THINKING`, which explore passes as `--thinking`. Tree summaries and
compaction always use `low`.


## Pi package

This repo packages Pi directly instead of consuming `numtide/llm-agents.nix` for Pi.

Policy: package the latest upstream `main` commit, not the latest npm release. The npm release can lag behind Pi `main`.

Files:

- `packages/pi/package.nix` — Nix source-build package for the Pi monorepo.
- `packages/pi/default.nix` — small `callPackage` entrypoint.
- `packages/pi/hashes.json` — pinned upstream `main` commit, display version, source hash, and npm dependency hash.
- `packages/pi/generated/` — checked-in generated AI model catalogs used to keep the Nix build network-free.

Consumers in this repo:

- `flake.nix` exposes `packages.${system}.pi` from `./packages/pi`.
- `packages/pi-resources.nix` receives that local Pi package.
- `module.nix` defaults `config.package` to `pkgs.callPackage ./packages/pi { }`.

## Updating Pi to latest main

Always refresh the upstream checkout first:

```sh
# via librarian skill/tool, or equivalent git fetch
# repo: earendil-works/pi
```

Then get the commit and version:

```sh
git -C ~/.cache/checkouts/github.com/earendil-works/pi rev-parse HEAD
git -C ~/.cache/checkouts/github.com/earendil-works/pi describe --tags --always --dirty
jq -r .version ~/.cache/checkouts/github.com/earendil-works/pi/packages/coding-agent/package.json
```

Update `packages/pi/hashes.json`:

```json
{
  "version": "X.Y.Z-main-<shortrev>",
  "rev": "<full upstream main commit>",
  "sourceHash": "sha256-...",
  "npmDepsHash": "sha256-..."
}
```

### 1. Update source hash

Calculate the source hash from the exact commit:

```sh
rev=<full upstream main commit>
nix hash convert --hash-algo sha256 --to sri \
  "$(nix-prefetch-url --unpack https://github.com/earendil-works/pi/archive/$rev.tar.gz)"
```

Copy the result into `sourceHash`.

### 2. Refresh generated model catalogs

The Pi monorepo build generates provider model catalogs by fetching network APIs. Nix builds must not do that, so generate them outside Nix and commit them under `packages/pi/generated/`.

```sh
cd ~/.cache/checkouts/github.com/earendil-works/pi
npm --userconfig /dev/null install --ignore-scripts
cd packages/ai
npm --userconfig /dev/null run generate-models
```

Copy generated files into this repo:

```sh
rm -rf packages/pi/generated
mkdir -p packages/pi/generated/providers packages/pi/generated/provider-data
cp ~/.cache/checkouts/github.com/earendil-works/pi/packages/ai/src/providers/*.models.ts packages/pi/generated/providers/
cp ~/.cache/checkouts/github.com/earendil-works/pi/packages/ai/src/providers/data/*.json packages/pi/generated/provider-data/
cp ~/.cache/checkouts/github.com/earendil-works/pi/packages/ai/src/providers/data/.manifest.json packages/pi/generated/provider-data/
cp ~/.cache/checkouts/github.com/earendil-works/pi/packages/ai/src/models.generated.ts packages/pi/generated/
```

### 3. Update npm dependency hash

Set a dummy dependency hash:

```json
"npmDepsHash": "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="
```

Build:

```sh
nix build .#pi --no-link --builders ''
```

Nix will fail with the expected `npmDepsHash`. Copy the `got:` hash into `packages/pi/hashes.json`.

### 4. Validate

```sh
nix fmt
nix build .#pi --no-link --builders ''
nix build .#p --no-link --builders ''
```

`--builders ''` is useful because remote builders can hang or be slow for this source build.

## Source-build notes

- Latest `main` may not be published to npm yet. Do not depend on the npm tarball for Pi itself.
- `packages/pi/package.nix` builds the monorepo from GitHub source.
- Generated model catalogs are patched into `packages/ai/src` during `postPatch`.
- The build patches scripts from `tsgo` to `tsc` and raises TypeScript target/lib to `ES2024` for Nix compatibility.
- `npmRebuildFlags = [ "--ignore-scripts" ]` avoids native rebuild issues during the offline npm setup phase.
- `packages/pi-resources.nix` warns instead of failing on extension devDependency Pi-version mismatch when the Pi package is a source-built main commit (`piPackage.rev` exists).
- Do not reintroduce the `llm-agents` flake input just for Pi updates.

## Bundled extensions

`extensions/` holds this repo's own Pi extensions. `packages/pi-resources.nix` builds
them, and its build fails when the `@earendil-works/pi-coding-agent` devDependency in
`extensions/package.json` does not match the runtime Pi version. Keep that pin exact,
not a range: the check compares the two strings, so `^0.84.0` never matches `0.84.4`.

Update steps:

```sh
cd extensions
# Pin the Pi packages to the version of the Pi package in packages/pi/hashes.json.
npm --userconfig /dev/null install
npm --userconfig /dev/null run check
```

`@earendil-works/pi-server` is a devDependency even though no extension imports it.
`pi-coding-agent`'s `dist/index.js` re-exports `main`, which pulls in
`dist/experimental/server.js`, which imports `@earendil-works/pi-server`;
`pi-coding-agent` does not declare that dependency itself. Without the explicit
devDependency, every test that imports `@earendil-works/pi-coding-agent` fails with
`ERR_MODULE_NOT_FOUND`.

npm writes the duplicate `@earendil-works/*` entries nested under
`node_modules/@earendil-works/pi-coding-agent/node_modules/` without `integrity`
fields, and the Nix npm dependency fetcher rejects that with `non-git dependencies
should have associated integrity`. `npm dedupe` does not remove them. Fill the fields
in after any `npm install` here:

```sh
node -e '
const fs = require("fs"), { execFileSync } = require("child_process");
const lock = JSON.parse(fs.readFileSync("package-lock.json", "utf8"));
for (const [key, node] of Object.entries(lock.packages)) {
  if (!key || node.link || node.integrity || !node.resolved) continue;
  const name = key.slice(key.lastIndexOf("node_modules/") + 13);
  const integrity = execFileSync("npm", ["--userconfig", "/dev/null", "view", `${name}@${node.version}`, "dist.integrity"], { encoding: "utf8" }).trim();
  const rebuilt = {};
  for (const [k, v] of Object.entries(node)) { rebuilt[k] = v; if (k === "resolved") rebuilt.integrity = integrity; }
  lock.packages[key] = rebuilt;
}
fs.writeFileSync("package-lock.json", JSON.stringify(lock, null, 2) + "\n");
'
rm -rf node_modules && npm --userconfig /dev/null ci
```

Then replace `npmDepsHash` in `packages/pi-resources.nix` with `lib.fakeHash`, run
`nix build .#pi-resources`, copy the reported hash back, and validate:

```sh
nix fmt
nix flake check
```
