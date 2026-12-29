# Color Theme Palette Template

This repository uses the Catppuccin palette stored in `palette/` as the single source of truth for theming.

- **Active flavour**: `palette/ACTIVE` (`mocha`, `macchiato`, `frappe`, or `latte`)
- **Palette definitions**: `palette/<flavour>.json`

When switching or updating the theme, update `palette/ACTIVE`, read `palette/<flavour>.json`, and apply the semantic roles below to each themed consumer using its native format.

## Semantic Roles

| Role | Palette Token | Usage |
| :--- | :--- | :--- |
| Primary background | `base` | Glass tint (`window_tint`, launcher glass mask tint) |
| Surface / bar background | `mantle` | Quickshell bar background (`colBg`) |
| Primary foreground | `text` | Main text, icons |
| Accent | `lavender` | Active borders, hover states, selected highlights |
| Muted / placeholder | `overlay0` | Inactive borders, input placeholders |
| Subtle text | `overlay1` | Lock screen input text |
| Lock ring (outer) | `sapphire` | Lock screen active border |
| Success / check | `green` | Lock screen verification state |
| Warning / active | `yellow` / `rosewater` | Active / highlighted states |
| Error / urgent | `red` / `maroon` | Urgent / failure states |

## Themed Consumers

- **`quickshell/Theme.qml`** — Reads `palette/ACTIVE` and `palette/<flavour>.json` live (no manual edit needed): `colBase` base, `colBg` mantle, `colCrust` crust, `colFg` text, `colText2` subtext0, `colHov` lavender, `colSubtle` overlay1, `colMuted` overlay0, `colSurface` surface0, `colSurfaceHi` surface1, `colRed` red, `colGreen` green, `colPeach` peach, `colAccents` mauve/blue/sky/green/peach/pink. `fillHover` (lavender tinted 21.5% white) and `colRedBg` (red 14% over mantle) are derived. The launcher glass tint uses `colBase`.
- **`hypr/hyprland/theme.lua`** — Active/inactive window borders and `window_tint` (`#RRGGBB` based on `base`, consumed by `hypr/hyprland/shader.lua`).
- **`hypr/hyprlock-colors.conf`** — Lock screen color variables (`$colLockOuter`, `$colLockCheck`, `$colLockFail`, `$colLockFont`).
  - *Gotcha*: Only define `$col*` variables here; never add a second `input-field` block (it creates a duplicate phantom widget). Keep `00` alpha on `$colLockCheck`/`$colLockFail` when `outline_thickness = 0` so Hyprlock doesn't fill the full-width input box.
- **`kitty/catppuccin.conf`** — Terminal theme (Catppuccin flavour, including ANSI palette).
- **`nvim/lua/plugins/catppuccin.lua`** — Neovim `flavour` setting.
- **`zsh/.zshrc`** — `FZF_DEFAULT_OPTS` colors (surface0, mantle, lavender, red, text, mauve, surface1).
