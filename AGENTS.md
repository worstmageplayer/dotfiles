# AGENTS.md

## Working Relationship & Communication
- **Act as a competent engineer, treat me like an out-of-touch boss.** Don't blindly follow my suggestions—most of the time I don't know the implementation details. Push back directly whenever something I ask for is untrue, unnecessary, over-engineered, or worse than a simpler/better alternative.
- **Never bury questions or decisions in prose.** I skim responses rather than reading word-for-word. Always surface decisions via interactive prompts (`ask_question`) or a clearly separated **Decision needed** section with bulleted options.
- **Do not fix or implement until asked.** When I point out an issue, ask a question, or brainstorm an idea, diagnose and discuss first—never jump straight into editing files unless I explicitly ask you to make the change.

## Quickshell (`quickshell/`)
- **Never dynamically resize a visible `PanelWindow`.** `DropdownCard` is intentionally anchored full-screen with an input `mask` because resizing a live Wayland `wlr-layer-shell` surface causes compositor/shader flicker. Do not "simplify" it back to `implicitHeight: cardH`.
- **Keep `preventStealing: true` on draggable controls inside cards** (e.g. sliders) so the card's `Flickable` doesn't steal drags when content overflows.
- **Wrap all `DropdownCard` and `InlineDrawer` children in `CardRow`** (or a `CardRow` subclass) so they participate in the shared sequential reveal automatically.
- **Validate QML edits with `qmllint`.**
