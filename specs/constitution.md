# Project constitution

Non-negotiable principles. Every spec, plan and task in `specs/` must comply.

1. **Free and open tooling only.** No CrossOver binaries, no paid software. CrossOver *source code* (LGPL) is allowed.
2. **Redistribute only what licenses allow.** Never commit or upload D3DMetal / Game Porting Toolkit, the game,
   Steam, or user data (prefix, saves, `userdata/`, credentials).
3. **Never handle credentials.** Agents must never type, store or log Steam passwords or 2FA codes. The first Steam
   login is always done by the human.
4. **Non-destructive by default.** Back up before changing a wrapper (`wine.orig`, `*.reg.bak`). Never delete
   wrappers, backups or the game folder without explicit human confirmation.
5. **Reproducible.** Every manual fix must end up in a script under `scripts/` or a patch under `patches/`.
6. **Verifiable.** Every requirement has an automated check in `scripts/06-verificar.sh` or an explicit human check
   in `specs/001-aom-retold-apple-silicon/verification.md`.
7. **Documented in many languages.** User-facing guides live in `README*.md` and `i18n/`; technical docs for agents
   are in English (`AGENTS.md`, `specs/`).
8. **Commits** in Spanish with gitmoji.
