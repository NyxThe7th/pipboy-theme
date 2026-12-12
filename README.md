# pipboy-theme

A retro handheld-terminal look for the Claude desktop app: bright phosphor green on near-black, faint scanlines, a thin rounded screen border, large monospace text, and square-cornered message boxes. It is dark mode only. The green is inspired by the Pip-Boy screen in Fallout 4 (about `#14FF17`).

![Pip-Boy theme preview](images/preview.png)

*The picture is an illustration of the look, drawn from the theme's own colors, fonts and scanlines, using sample text.*

Made by Nicholas James Dellinger. MIT licensed. This is an unofficial fan-made theme. It is not made by, affiliated with, or endorsed by Bethesda Softworks or Microsoft. "Fallout" and "Pip-Boy" belong to their owners, and no game art or logos are used here, only a color inspired by the game.

## Install

At the prompt of a terminal session:

```
/plugin install pipboy --marketplace NyxThe7th/pipboy-theme
```

From a shell:

```
claude plugin install pipboy --marketplace NyxThe7th/pipboy-theme
```

In the desktop app, where `/plugin` does not run, use the shell command above. Answer `y` to add the marketplace, then pick a scope.

Use one theme at a time. If another theme mod is also installed, the later one wins.

## Progress bar overlay (optional, Windows)

`overlay/progress_overlay.ps1` is a small always-on-top progress bar in the same bright green (`#14FF17`) on black, bold 18 pt. It stays above other windows without taking focus, remembers where you drag it, and shows "progress: idle" when nothing is running. It is separate from the theme and not part of the plugin.

Run it with `pwsh -NoProfile -WindowStyle Hidden -File overlay/progress_overlay.ps1`. To feed it, write one line `label,done,total` to a file in `overlay/progress/` (for example `Build,3,10`), or print `tested a/b` lines to a `.log` in `overlay/logs/`. If a second screen is connected it starts there.

## Tuning

Colors, text size, scanlines and the screen border live in `hooks/register.tsx`: the `style` block sets text size and message boxes, `SCENE` draws the scanlines and border, and the `makeColors` block sets the palette.

## License

MIT License, Copyright (c) 2026 Nicholas James Dellinger. See [LICENSE](LICENSE).
