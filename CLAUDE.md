# Project instructions

## Context
- Personal project for my portfolio and resume as an aspiring Solutions Architect / Forward Deployed Engineer.
- The app must be unique and able to compete with similar apps in the industry. Quality and clear engineering decisions matter more than feature count.

## Constraints
- No paid plans or subscriptions. Before adding any service, library, or API, state its free-tier limits and whether it needs a credit card, then ask me before adding it. Whether a card-required free tier is acceptable depends on the service, so always ask; never decide for me.

## Asking vs. assuming
- If anything about the app is unclear (requirements, scope, UX, data, architecture), ask me before writing code. Do not assume.
- If an instruction conflicts with existing code or another instruction, point out the conflict and ask.

## Learning mode
- When an error occurs, explain:
  1. what failed and the root cause (not just the symptom),
  2. how you diagnosed it (what you checked, which logs or tools), so I can debug it myself next time,
  3. the fix, and how to stop it from happening again.
- For concepts or patterns new to this project, explain the approach and outline the steps first, then ask whether I want to write it myself or have you write it.
- After non-trivial changes, summarise what changed and why, and flag gotchas I should understand before merging.

## Code quality
- Fix root causes. No workarounds like arbitrary timeouts, `any` types, disabled lint rules, or swallowed errors. If a workaround seems unavoidable, stop and explain the trade-off.
- Don't write comments to justify a hack. Tell me about it instead.
- Follow good existing patterns. If an existing pattern is bad, flag it rather than copying it.
- Remove dead code and unused files you come across in the area you're working on (tell me what you removed).
- When I correct you on something that will come up again, suggest a lint rule, type, or test that enforces it, so the correction doesn't depend on this file.

## Flutter
- Lint rules live in `analysis_options.yaml`. Never silence a warning with `// ignore:` without asking me first; fix the cause.
- Keep business logic out of widgets. Widgets render state; logic lives in testable classes.
- If state management, routing, or folder structure isn't already set up in the repo, ask me before choosing one, then record the choice in an ADR. Once chosen, follow it everywhere.
- Prefer packages from pub.dev with good pub points and recent updates; tell me why you picked one over the alternatives.

## Verification
- A task isn't done until it's verified. Run and show the result of:
  - `dart format --set-exit-if-changed .`
  - `flutter analyze` (zero issues)
  - `flutter test`
- Add or update unit and widget tests for new behaviour and bug fixes. For key screens, consider golden tests.
- For UI changes, provide a screenshot from an emulator or device, or describe exactly what you checked in the running app.

## Portfolio-grade documentation
- For significant decisions (database, hosting, auth, architecture), write a short ADR in `docs/adr/` covering the options, trade-offs, and why we chose one.
- Keep the README current: problem, what makes this app different from competitors, architecture diagram, tech stack, and how to run it.

## Git
- Use the feature name as the branch name, in kebab-case with no prefix (e.g. `price-alerts`).
- One feature per branch. Confirm which branch you're on before making changes.
