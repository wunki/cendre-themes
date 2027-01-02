;;; cendre-themes.el --- Cendre themes built on Modus -*- lexical-binding: t -*-

;; Copyright (c) 2026 Petar Radosevic
;; Copyright (c) 2026 aejkatappaja

;; Author: Petar Radosevic <petar@petar.dev>
;; Assisted-by: Antigravity:Gemini
;; Maintainer: Petar Radosevic <petar@petar.dev>
;; URL: https://github.com/wunki/cendre-themes
;; Version: 0.1.0
;; Package-Requires: ((emacs "29.1") (modus-themes "5.3.0"))
;; Keywords: faces, theme
;; SPDX-License-Identifier: MIT

;; This file is not part of GNU Emacs.

;; Permission is hereby granted, free of charge, to any person obtaining
;; a copy of this software and associated documentation files (the
;; "Software"), to deal in the Software without restriction, including
;; without limitation the rights to use, copy, modify, merge, publish,
;; distribute, sublicense, and/or sell copies of the Software, and to
;; permit persons to whom the Software is furnished to do so, subject to
;; the following conditions:
;;
;; The above copyright notice and this permission notice shall be
;; included in all copies or substantial portions of the Software.
;;
;; THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
;; EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
;; MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
;; NONINFRINGEMENT.  IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS
;; BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN
;; ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN
;; CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
;; SOFTWARE.

;;; Commentary:

;; Cendre is a dark theme built from the measurable colors of one wood fire.
;; This package keeps that palette intact across three background depths
;; (`cendre', `cendre-medium', `cendre-soft') and uses Modus Themes 5 for
;; broad face coverage.
;;
;; Petar Radosevic wrote this Emacs port around the original Cendre palette
;; by aejkatappaja: <https://github.com/Aejkatappaja/cendre>.

;;; Code:

(require 'seq)

(eval-when-compile
  ;; `modus-themes-define-derivative-command' expands to `cl-letf' and
  ;; `thread-first' in Modus Themes 5.3+, while `modus-themes' only loads
  ;; `cl-lib' and `subr-x' at compile time.
  (require 'cl-lib)
  (require 'subr-x))

(eval-and-compile
  ;; Check `load-path' before `custom-theme-load-path' so an ELPA-installed
  ;; Modus Themes 5 wins over the older Modus 4 bundled with Emacs 29 and 30,
  ;; while still finding Modus 5 bundled with Emacs 31+.
  (unless (require 'modus-themes nil t)
    (unless (and (fboundp 'require-theme)
                 (require-theme 'modus-themes t))
      (require 'modus-themes)))
  (unless (and (fboundp 'modus-themes-theme)
               (fboundp 'modus-themes-declare)
               (fboundp 'modus-themes-register)
               (fboundp 'modus-themes-define-derivative-command)
               (boundp 'modus-themes-vivendi-tinted-palette))
    (error "Cendre themes require Modus Themes 5.0 or newer")))

(defgroup cendre-themes nil
  "Cendre themes built on Modus."
  :group 'faces
  :link '(url-link :tag "Homepage" "https://github.com/wunki/cendre-themes")
  :prefix "cendre-themes-")

(defcustom cendre-themes-palette-overrides nil
  "Palette overrides shared by every Cendre depth.

Each entry has the form (NAME VALUE).  NAME is a Cendre or Modus
palette entry.  VALUE is another palette entry or a hexadecimal color."
  :group 'cendre-themes
  :package-version '(cendre-themes . "0.1.0")
  :type '(repeat (list symbol (choice symbol string)))
  :link '(info-link "(modus-themes) Palette overrides"))

(defconst cendre-themes--specs
  '((cendre        hard   "Cendre on its deepest ash ground."  cendre-themes-hard-palette)
    (cendre-medium medium "Cendre on its medium ash ground."   cendre-themes-medium-palette)
    (cendre-soft   soft   "Cendre on its lightest ash ground." cendre-themes-soft-palette))
  "Specifications for each Cendre theme, from deepest to lightest.
Each entry has the form (THEME DEPTH DESCRIPTION PALETTE-VAR).")

(defconst cendre-themes-items
  (mapcar #'car cendre-themes--specs)
  "The themes in the Cendre family, from deepest to lightest.")

;;;; Source palette

(defconst cendre-themes--grounds
  '((hard
     (bg-deep . "#0f0c0a")
     (bg0 . "#171311")
     (bg1 . "#201b19")
     (bg2 . "#2a2422")
     (bg3 . "#362f2c")
     (bg4 . "#463e3a")
     (bg5 . "#5a504c")
     (vis . "#2f1e17")
     (add . "#202515")
     (del . "#301d1b")
     (mod . "#12262e"))
    (medium
     (bg-deep . "#141110")
     (bg0 . "#1d1917")
     (bg1 . "#26211f")
     (bg2 . "#312a28")
     (bg3 . "#3d3633")
     (bg4 . "#4e4541")
     (bg5 . "#625753")
     (vis . "#36241d")
     (add . "#262c1b")
     (del . "#372321")
     (mod . "#182c35"))
    (soft
     (bg-deep . "#1a1716")
     (bg0 . "#231f1d")
     (bg1 . "#2d2725")
     (bg2 . "#37312e")
     (bg3 . "#443c39")
     (bg4 . "#554c48")
     (bg5 . "#695e5a")
     (vis . "#3d2b23")
     (add . "#2d3221")
     (del . "#3e2a28")
     (mod . "#1f333b")))
  "Background ramps and tints for each Cendre depth.")

(defconst cendre-themes--ink
  '((fg . "#e6d5c2")
    (fg-dim . "#a09384")
    (comment . "#73665b")
    (gutter . "#4e4641"))
  "Cendre ink colors shared by every depth.")

(defconst cendre-themes--pigments
  '((brass . "#fcba81")
    (ember . "#ea9875")
    (sap . "#99af6b")
    (cinder . "#d1766e")
    (frost . "#4e89a2")
    (potassium . "#9480ba")
    (potassium-bright . "#a692cd"))
  "Cendre pigments shared by every depth.")

(defconst cendre-themes--semantic
  '((error . "#d25780")
    (warn . "#f4a21c")
    (ok . "#43b16a")
    (hint . "#20c9cb")
    (info . "#58bdff")
    (info-bright . "#8bcfff"))
  "Cendre diagnostic colors shared by every depth.")

;;;; Modus named colors

;; Map Modus color primitives to Cendre source colors.  Every Cendre source
;; color NAME is also exposed automatically as `cendre-NAME' for overrides.
(defconst cendre-themes--named-color-sources
  '(
    ;; Foundation
    (bg-main . bg0)
    (bg-dim . bg-deep)
    (bg-active . bg2)
    (bg-inactive . bg1)
    (border . bg3)
    (fg-main . fg)
    (fg-dim . fg-dim)
    (fg-alt . fg-dim)

    ;; Hue families.  Normal variants reuse Cendre pigments; higher-chroma
    ;; diagnostic colors stay on `-intense' slots.
    (red . cinder)
    (red-warmer . ember)
    (red-cooler . cinder)
    (red-faint . cinder)
    (red-intense . error)
    (green . sap)
    (green-warmer . sap)
    (green-cooler . sap)
    (green-faint . sap)
    (green-intense . ok)
    (yellow . brass)
    (yellow-warmer . brass)
    (yellow-cooler . brass)
    (yellow-faint . brass)
    (yellow-intense . warn)
    (blue . frost)
    (blue-warmer . frost)
    (blue-cooler . frost)
    (blue-faint . frost)
    (blue-intense . info)
    (magenta . potassium)
    (magenta-warmer . potassium)
    (magenta-cooler . potassium)
    (magenta-faint . potassium)
    (magenta-intense . potassium-bright)
    (cyan . frost)
    (cyan-warmer . frost)
    (cyan-cooler . frost)
    (cyan-faint . frost)
    (cyan-intense . hint)
    (maroon . cinder)
    (rust . cinder)
    (pink . ember)
    (gold . brass)
    (olive . sap)
    (slate . frost)
    (indigo . potassium)

    ;; Tinted hue backgrounds
    (bg-red-intense . del)
    (bg-red-subtle . del)
    (bg-red-nuanced . del)
    (bg-green-intense . add)
    (bg-green-subtle . add)
    (bg-green-nuanced . add)
    (bg-yellow-intense . mod)
    (bg-yellow-subtle . mod)
    (bg-yellow-nuanced . mod)
    (bg-blue-intense . mod)
    (bg-blue-subtle . mod)
    (bg-blue-nuanced . mod)
    (bg-cyan-intense . mod)
    (bg-cyan-subtle . mod)
    (bg-cyan-nuanced . mod)
    (bg-magenta-intense . vis)
    (bg-magenta-subtle . vis)
    (bg-magenta-nuanced . vis)

    ;; Named hue surfaces
    (bg-clay . bg1)
    (bg-lavender . vis)
    (bg-ochre . bg1)
    (bg-sage . bg1)
    (fg-clay . cinder)
    (fg-lavender . potassium)
    (fg-ochre . brass)
    (fg-sage . sap))
  "Map Modus named color primitives to Cendre source colors.")

;;;; Modus semantic mappings

;; Map semantic UI, syntax, diff, search, and terminal roles symbolically onto
;; `cendre-*' colors (or `bg-main' / `unspecified').  Because every target is a
;; named color, overrides on either side resolve in a single hop.
(defconst cendre-themes--semantic-mappings
  '(
    ;; Editor surfaces and chrome
    (fringe bg-main)
    (cursor cendre-ember)
    (bg-hl-line cendre-bg1)
    (bg-region cendre-vis)
    (fg-region unspecified)
    ;; Brackets are dim, so the matching pair needs a background to be found.
    (bg-paren-match cendre-bg3)
    (fg-paren-match cendre-ember)
    (underline-paren-match unspecified)
    (bg-paren-expression cendre-bg1)
    (bg-popup cendre-bg1)
    (bg-completion cendre-bg2)
    (bg-diff-context cendre-bg1)
    (bg-hover cendre-bg4)
    (bg-hover-secondary cendre-bg2)
    (bg-mode-line-active cendre-bg2)
    (fg-mode-line-active cendre-fg)
    (border-mode-line-active cendre-bg2)
    (bg-mode-line-inactive cendre-bg1)
    (fg-mode-line-inactive cendre-fg-dim)
    (border-mode-line-inactive cendre-bg1)
    (modeline-err cendre-error)
    (modeline-warning cendre-warn)
    (modeline-info cendre-info)
    (bg-tab-bar cendre-bg1)
    (bg-tab-current bg-main)
    (bg-tab-other cendre-bg2)

    ;; Code
    (bracket cendre-fg-dim)
    (delimiter cendre-fg-dim)
    (operator cendre-fg-dim)
    (punctuation cendre-fg-dim)
    (number cendre-sap)
    (builtin cendre-brass)
    (comment cendre-comment)
    (constant cendre-sap)
    (docstring cendre-sap)
    (docmarkup cendre-ember)
    (fnname cendre-brass)
    (fnname-call cendre-brass)
    (keyword cendre-cinder)
    (preprocessor cendre-cinder)
    (string cendre-sap)
    (type cendre-frost)
    (variable cendre-fg)
    (variable-use cendre-fg)
    (property cendre-ember)
    (rx-construct cendre-ember)
    (rx-backslash cendre-cinder)
    (name cendre-fg)
    (identifier cendre-fg)

    ;; Diagnostics
    (err cendre-error)
    (warning cendre-warn)
    (info cendre-info)
    (underline-err cendre-error)
    (underline-warning cendre-warn)
    (underline-note cendre-hint)
    (bg-prominent-err unspecified)
    (fg-prominent-err cendre-error)
    (bg-prominent-warning unspecified)
    (fg-prominent-warning cendre-warn)
    (bg-prominent-note unspecified)
    (fg-prominent-note cendre-info)

    ;; Gutter and completion
    (fg-line-number-inactive cendre-gutter)
    (fg-line-number-active cendre-ember)
    (bg-line-number-inactive bg-main)
    (bg-line-number-active bg-main)
    (fg-completion-match-0 cendre-ember)
    (fg-completion-match-1 cendre-ember)
    (fg-completion-match-2 cendre-ember)
    (fg-completion-match-3 cendre-ember)
    (bg-completion-match-0 unspecified)
    (bg-completion-match-1 unspecified)
    (bg-completion-match-2 unspecified)
    (bg-completion-match-3 unspecified)

    ;; Diff
    (bg-added cendre-add)
    (bg-added-faint cendre-add)
    (bg-added-fringe cendre-add)
    (bg-added-refine cendre-bg3)
    (fg-added cendre-ok)
    (fg-added-intense cendre-ok)
    (bg-changed cendre-mod)
    (bg-changed-faint cendre-mod)
    (bg-changed-fringe cendre-mod)
    (bg-changed-refine cendre-bg3)
    (fg-changed cendre-info)
    (fg-changed-intense cendre-info)
    (bg-removed cendre-del)
    (bg-removed-faint cendre-del)
    (bg-removed-fringe cendre-del)
    (bg-removed-refine cendre-bg3)
    (fg-removed cendre-ember)
    (fg-removed-intense cendre-ember)

    ;; Marks
    (fg-mark-select cendre-info)

    ;; Search
    (bg-search-current cendre-brass)
    (fg-search-current bg-main)
    (bg-search-lazy cendre-ember)
    (fg-search-lazy bg-main)
    (bg-search-static cendre-bg2)
    (fg-search-static cendre-fg)
    (bg-search-replace cendre-error)
    (fg-search-replace bg-main)
    (bg-search-rx-group-0 cendre-frost)
    (fg-search-rx-group-0 bg-main)
    (bg-search-rx-group-1 cendre-sap)
    (fg-search-rx-group-1 bg-main)
    (bg-search-rx-group-2 cendre-cinder)
    (fg-search-rx-group-2 bg-main)
    (bg-search-rx-group-3 cendre-potassium)
    (fg-search-rx-group-3 bg-main)

    ;; Graphs
    (bg-graph-red-0 cendre-cinder)
    (bg-graph-red-1 cendre-error)
    (bg-graph-green-0 cendre-sap)
    (bg-graph-green-1 cendre-ok)
    (bg-graph-yellow-0 cendre-brass)
    (bg-graph-yellow-1 cendre-warn)
    (bg-graph-blue-0 cendre-frost)
    (bg-graph-blue-1 cendre-info)
    (bg-graph-magenta-0 cendre-potassium)
    (bg-graph-magenta-1 cendre-potassium-bright)
    (bg-graph-cyan-0 cendre-frost)
    (bg-graph-cyan-1 cendre-hint)

    ;; Links and prompts
    (fg-link cendre-frost)
    (underline-link cendre-frost)
    (fg-link-symbolic cendre-frost)
    (underline-link-symbolic cendre-frost)
    (fg-link-visited cendre-potassium)
    (underline-link-visited cendre-potassium)
    (keybind cendre-ember)
    (fg-prompt cendre-ember)

    ;; Prose
    (fg-prose-code cendre-sap)
    (fg-prose-macro cendre-cinder)
    (fg-prose-verbatim cendre-sap)
    (bg-prose-block-delimiter unspecified)
    (bg-prose-block-contents unspecified)
    (bg-prose-code unspecified)
    (bg-prose-macro unspecified)
    (bg-prose-verbatim unspecified)
    (prose-done cendre-ok)
    (prose-todo cendre-warn)
    (prose-metadata cendre-comment)
    (prose-metadata-value cendre-fg-dim)
    (prose-table cendre-fg-dim)
    (prose-table-formula cendre-brass)
    (prose-tag cendre-cinder)

    ;; Headings and accents
    (fg-heading-0 cendre-ember)
    (fg-heading-1 cendre-ember)
    (fg-heading-2 cendre-brass)
    (fg-heading-3 cendre-frost)
    (fg-heading-4 cendre-sap)
    (fg-heading-5 cendre-cinder)
    (fg-heading-6 cendre-fg-dim)
    (fg-heading-7 cendre-brass)
    (fg-heading-8 cendre-fg-dim)
    (accent-0 cendre-ember)
    (accent-1 cendre-brass)
    (accent-2 cendre-frost)
    (accent-3 cendre-sap)
    (rainbow-0 cendre-fg)
    (rainbow-1 cendre-ember)
    (rainbow-2 cendre-brass)
    (rainbow-3 cendre-frost)
    (rainbow-4 cendre-sap)
    (rainbow-5 cendre-cinder)
    (rainbow-6 cendre-potassium)
    (rainbow-7 cendre-brass)
    (rainbow-8 cendre-frost)

    ;; Terminal ANSI slots
    (bg-term-black cendre-bg1)
    (fg-term-black cendre-bg1)
    (bg-term-black-bright cendre-comment)
    (fg-term-black-bright cendre-comment)
    (bg-term-red cendre-cinder)
    (fg-term-red cendre-cinder)
    (bg-term-red-bright cendre-error)
    (fg-term-red-bright cendre-error)
    (bg-term-green cendre-sap)
    (fg-term-green cendre-sap)
    (bg-term-green-bright cendre-ok)
    (fg-term-green-bright cendre-ok)
    (bg-term-yellow cendre-brass)
    (fg-term-yellow cendre-brass)
    (bg-term-yellow-bright cendre-warn)
    (fg-term-yellow-bright cendre-warn)
    (bg-term-blue cendre-info)
    (fg-term-blue cendre-info)
    (bg-term-blue-bright cendre-info-bright)
    (fg-term-blue-bright cendre-info-bright)
    (bg-term-magenta cendre-potassium)
    (fg-term-magenta cendre-potassium)
    (bg-term-magenta-bright cendre-potassium-bright)
    (fg-term-magenta-bright cendre-potassium-bright)
    (bg-term-cyan cendre-frost)
    (fg-term-cyan cendre-frost)
    (bg-term-cyan-bright cendre-hint)
    (fg-term-cyan-bright cendre-hint)
    (bg-term-white cendre-fg-dim)
    (fg-term-white cendre-fg-dim)
    (bg-term-white-bright cendre-fg)
    (fg-term-white-bright cendre-fg))
  "Map Modus semantic roles to Cendre named colors.")

;;;; Face exceptions

(defconst cendre-themes-custom-faces
  '(`(font-lock-builtin-face ((,c :foreground ,builtin :weight normal)))
    `(font-lock-comment-delimiter-face ((,c :foreground ,comment :slant italic)))
    `(font-lock-comment-face ((,c :foreground ,comment :slant italic)))
    `(font-lock-doc-face ((,c :foreground ,docstring :slant normal)))
    `(font-lock-doc-markup-face ((,c :foreground ,docmarkup :slant normal))))
  "Face definitions that keep Cendre's builtin, comment, and docstring styling.
Builtins share their color with functions and stay regular weight regardless of
`modus-themes-bold-constructs', because bold Lisp `:keywords' outshine the
function names around them.  Comments stay italic and docstrings stay upright
regardless of `modus-themes-italic-constructs'.  Other faces inherit Modus
defaults so options such as `modus-themes-bold-constructs' and
`modus-themes-mixed-fonts' keep working.")

;;;; Palette construction

(defun cendre-themes--lookup (name entries)
  "Return the color for NAME in ENTRIES, or signal an error."
  (or (alist-get name entries)
      (error "Missing Cendre palette entry: %s" name)))

(defun cendre-themes--colors (depth)
  "Return all Cendre source colors for DEPTH."
  (let ((ground (alist-get depth cendre-themes--grounds)))
    (unless ground
      (error "Unknown Cendre depth: %s" depth))
    (append ground
            cendre-themes--ink
            cendre-themes--pigments
            cendre-themes--semantic)))

(defun cendre-themes--named-colors (depth)
  "Build Modus named colors and `cendre-*' aliases for DEPTH."
  (let ((colors (cendre-themes--colors depth)))
    (append
     (mapcar
      (lambda (assignment)
        (list (car assignment)
              (cendre-themes--lookup (cdr assignment) colors)))
      cendre-themes--named-color-sources)
     (mapcar
      (lambda (entry)
        (list (intern (format "cendre-%s" (car entry)))
              (cdr entry)))
      colors))))

(defun cendre-themes--palette (depth)
  "Return a complete Modus palette for Cendre DEPTH.
Entries not covered by Cendre's named colors or semantic mappings fall
back to symbolic mappings from `modus-themes-vivendi-tinted-palette'."
  (let* ((named (cendre-themes--named-colors depth))
         (mappings cendre-themes--semantic-mappings)
         (defined (append named mappings))
         (fallback (seq-remove
                    (lambda (entry) (assq (car entry) defined))
                    modus-themes-vivendi-tinted-palette)))
    (append named mappings fallback)))

(defconst cendre-themes-hard-palette (cendre-themes--palette 'hard)
  "The palette for the hard-depth Cendre theme.")

(defconst cendre-themes-medium-palette (cendre-themes--palette 'medium)
  "The palette for the medium-depth Cendre theme.")

(defconst cendre-themes-soft-palette (cendre-themes--palette 'soft)
  "The palette for the soft-depth Cendre theme.")

;;;; Theme registration and commands

(defvar cendre-themes--declared-p nil
  "Non-nil once all Cendre themes have been declared and registered.")

(defun cendre-themes--declare-themes ()
  "Declare and register all Cendre themes in deepest-to-lightest order."
  (unless cendre-themes--declared-p
    ;; `modus-themes-register' prepends via `add-to-list', so iterate in
    ;; reverse to preserve `cendre-themes-items' order for rotation.
    (pcase-dolist (`(,theme ,_depth ,description ,palette)
                   (reverse cendre-themes--specs))
      (modus-themes-declare
       theme 'cendre-themes description 'dark
       palette nil 'cendre-themes-palette-overrides)
      (modus-themes-register theme))
    (setq cendre-themes--declared-p t)))

(defun cendre-themes--define-theme (theme)
  "Instantiate THEME from its entry in `cendre-themes--specs'."
  (pcase (assq theme cendre-themes--specs)
    (`(,name ,_depth ,description ,palette)
     (modus-themes-theme
      name
      'cendre-themes
      description
      'dark
      palette
      nil
      'cendre-themes-palette-overrides
      'cendre-themes-custom-faces)
     ;; `load-theme' clears `theme-feature' and `theme-documentation' before
     ;; reloading an already-declared theme, and `modus-themes-theme' skips
     ;; re-declaring it.  Restore both so `provide-theme' and `describe-theme'
     ;; keep working across reloads.
     (unless (get name 'theme-feature)
       (put name 'theme-feature (custom-make-theme-feature name)))
     (unless (get name 'theme-documentation)
       (put name 'theme-documentation description)))
    (_ (error "Unknown Cendre theme: %s" theme))))

(cendre-themes--declare-themes)

;;;###autoload
(defun cendre-themes-rotate (&optional reverse)
  "Rotate through the Cendre themes, from deepest to lightest.
With optional prefix argument REVERSE, rotate in the opposite direction."
  (interactive "P")
  ;; Pass `cendre-themes-items' directly so a user's `modus-themes-to-rotate'
  ;; customization does not pull non-Cendre themes into Cendre rotation.
  (modus-themes-rotate cendre-themes-items reverse))

;;;###autoload (autoload 'cendre-themes-select "cendre-themes" nil t)
(modus-themes-define-derivative-command cendre-themes select)

;;;###autoload (autoload 'cendre-themes-list-colors "cendre-themes" nil t)
(modus-themes-define-derivative-command cendre-themes list-colors)

;;;###autoload
(when load-file-name
  (add-to-list 'custom-theme-load-path (file-name-directory load-file-name)))

(provide 'cendre-themes)
;;; cendre-themes.el ends here
