# Upstream continuation caching

The `pi-codex-goal` 0.7.7 pin in `../codex-goal.nix` includes upstream fix
`e8341cd` (#109), which supersedes the former local
`continuation-cache.patch`. No local patch is applied.

Upstream now leaves sent Goal history unchanged, including across goal status
changes. Fresh stale custom follow-ups are cancelled once at delivery using
per-delivery metadata rather than rewriting provider request history. Repeated
Goal controls are filtered only from compaction input copies, preserving user
messages and substantive work.

The package build runs typecheck and the complete upstream suite, including
provider-context immutability, stale-delivery guards, native lifecycle, and
compaction coverage. The supported upstream Pi floor is now 1.5.0.

Verify with:

```sh
nix build path:.#pi-codex-goal --no-link -L
git diff --check
```

When updating the pin, retain the upstream cache and stale-work regression
coverage; do not reintroduce provider-context rewriting to prune Goal history.
