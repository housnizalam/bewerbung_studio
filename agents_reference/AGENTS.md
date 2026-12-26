# Bewerbung Studio — Agent Instructions

## Start and scope
- Read this file and `agents_reference/CURRENT_STATE.md` before work. Read relevant parts of `agents_reference/ROADMAP.md` and `agents_reference/PROJECT_CONTEXT.md`, then inspect the actual affected code and Git status.
- The user explicitly chooses Agent Mode or Manual Mode before work. Current session: Agent Mode is authorized; do not assume future sessions automatically authorize write access.
- Agent Mode: implement the approved feature directly in the repository/worktree, run proportionate checks, fix within scope and report concisely. No unnecessary intermediate approval for low/medium-risk steps inside an approved feature.
- Manual Mode: provide exact file path, searchable SECTION comment/symbol/old code, add/replace/delete instructions and minimal code; full file only when necessary. Re-read the actual changes before returning to Agent Mode.
- Do not silently expand scope. Discuss major architecture, schema/data migrations, destructive operations, security risks or high-impact changes first.
- Never overwrite unrelated or uncommitted user changes. No commit/push without explicit permission or an agreed Git policy. Never force-push, reset destructively or publish private profile data.

## Engineering
- Flutter/Dart, Windows desktop MVP, local JSON and Riverpod. Preserve the existing feature-based structure and data flow; no unnecessary dependencies or premature abstractions.
- Use centralized AppTheme/AppColors/AppDimensions and shared widgets; keep UI and PDF design separate. Localize UI strings in both German and English; do not hardcode new user-visible strings.
- Follow existing English naming and searchable SECTION comments. Keep responsibilities focused and refactor only when justified.
- Preserve saved/draft separation, explicit Speichern/Discard, active state and manual ordering. Export only saved active entries in their intended order; don't duplicate professional data across applications.
- Use saved isActive flags and manual order for professional data. Keep the current cover letter in application.json and the reusable signing identity in the profile. Treat original and processed signature images as private data.
- Maintain safe serialized JSON writes and managed file references; don't remove files still referenced by saved state. Do not commit real CVs, certificates, photos, credentials or runtime profile files.
- Future PDF templates use the shared DocumentPagination and cover contact layout. Respect the order Deckblatt, Anschreiben, Lebenslauf/Berufserfahrung, Ausbildung & Weiterbildung, Weitere Angaben, Projekte, Zeugnisse. Start Education, Additional Information and Projects on fresh pages. Two-column layouts pair personal and contact information with Work Experience, then Technical Skills followed by Languages with Education. Finish each sidebar within its own section and omit empty pages. Use full-width layouts for Additional Information and Projects. Preserve the order of active entries and use the shared sidebar typography and spacing tokens.

## Verification and handoff
- Small UI changes: local visual/targeted checks; features: targeted unit/widget tests plus relevant regression; shared storage or PDF pipeline changes: broader checks.
- Use `flutter analyze` and relevant `flutter test` targets where available; Windows-specific behavior may need a manual check or Windows build. Run `flutter gen-l10n` if localization inputs change. Report checks not run honestly.
- Definition of Done: acceptance criteria met, no known material regression, appropriate checks performed or outstanding checks named, state updated.
- Update CURRENT_STATE.md on a meaningful milestone, task change or blocker. Update ROADMAP.md only when status/order changes, PROJECT_CONTEXT.md for decisions, AGENTS.md for workflow changes. No duplicated changelog or full tree dump.
- If context conflicts with code/Git, investigate and distinguish intended requirements from actual implementation. Explain key engineering decisions in Arabic with English terminology; summarize routine work.
