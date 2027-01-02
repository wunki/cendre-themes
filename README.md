# Cendre for Emacs

An Emacs port of [Cendre](https://github.com/Aejkatappaja/cendre), a dark theme
whose palette comes from the emission spectrum of a wood fire. It's built on
[Modus Themes](https://protesilaos.com/emacs/modus-themes) for broad face
coverage across Emacs and third-party packages, while keeping Cendre's own
colors for every slot.

Code splits across five pigments: cinder for keywords and control flow, ember
for properties and UI accents, brass for functions, sap for literals, and frost
for types. Diagnostics use a separate, higher-chroma set of colors so errors
don't look like keywords.

## Install

Requires Emacs 29.1+ and Modus Themes 5.3+ (available on GNU ELPA).

With `use-package` on Emacs 30+:

```elisp
(use-package cendre-themes
  :vc (:url "https://github.com/wunki/cendre-themes" :rev :newest)
  :demand t
  :config
  (load-theme 'cendre :no-confirm))
```

From a local checkout (Emacs 31's built-in Modus 5 works here too; earlier
Emacs versions need `modus-themes` from GNU ELPA):

```elisp
(add-to-list 'load-path "/path/to/cendre-themes")
(require 'cendre-themes)
(load-theme 'cendre :no-confirm)
```

## Depths

Three background depths ship in the package. Only the background changes; the
pigments stay the same.

| Theme | Background | Notes |
| --- | --- | --- |
| `cendre` | `#171311` | Darkest (default) |
| `cendre-medium` | `#1d1917` | Middle |
| `cendre-soft` | `#231f1d` | Lightest |

You can switch between them with `M-x load-theme`, `M-x cendre-themes-select`,
or `M-x cendre-themes-rotate`, and inspect a depth's palette with
`M-x cendre-themes-list-colors`. If you also use other Modus themes and want
Cendre in `modus-themes-*` commands, enable
`modus-themes-include-derivatives-mode`.

## Terminal Emacs

There's no separate terminal palette. In a 24-bit (truecolor) terminal, Emacs
gets the exact same RGB colors as a GUI frame. You can check by evaluating
`(display-color-cells)` in that frame: truecolor returns `16777216`.

## Palette overrides

Set `cendre-themes-palette-overrides` before loading a theme. You can point any
Modus or Cendre role at a `cendre-*` color (`cendre-bg2`, `cendre-ember`,
`cendre-frost`, ...) or a raw hex value:

```elisp
(setq cendre-themes-palette-overrides
      '((bg-region cendre-bg2)
        (comment cendre-fg-dim)))
```

Standard Modus options like `modus-themes-bold-constructs` and
`modus-themes-mixed-fonts` work here too, with two exceptions. Comments are
always italic and docstrings stay upright, whatever
`modus-themes-italic-constructs` says. Builtins, which include Lisp `:keywords`,
are never bold, so they don't outshine the function names around them. For
everything else you can override, see
`C-h i g (modus-themes) Palette overrides`.

## Development

Run byte-compilation (warnings as errors), the ERT tests, and `checkdoc`:

```sh
make check
```

Or just the tests:

```sh
make test
```

The tests check palette coverage against Modus, reject any hex color outside
Cendre, enforce WCAG AA contrast on UI surfaces, and exercise theme rotation
and overrides.
