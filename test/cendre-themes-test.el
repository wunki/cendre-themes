;;; cendre-themes-test.el --- Tests for Cendre themes -*- lexical-binding: t -*-

;; Copyright (c) 2026 Petar Radosevic
;; SPDX-License-Identifier: MIT

;;; Commentary:

;; ERT test suite for `cendre-themes'.

;;; Code:

(require 'cl-lib)
(require 'ert)
(require 'cendre-themes)

(defconst cendre-themes-test--depths
  (mapcar #'cadr cendre-themes--specs)
  "Depth symbols covered by the test suite.")

(defun cendre-themes-test--resolve (name palette &optional seen)
  "Resolve NAME to a hexadecimal color or `unspecified' in PALETTE.
SEEN tracks visited symbols to reject cycles."
  (when (memq name seen)
    (error "Cyclic palette entry: %s" name))
  (let ((entry (assq name palette)))
    (unless entry
      (error "Unknown palette entry: %s" name))
    (let ((value (cadr entry)))
      (cond
       ((stringp value) value)
       ((eq value 'unspecified) value)
       ((symbolp value)
        (cendre-themes-test--resolve value palette (cons name seen)))
       (t (error "Invalid palette value for %s: %S" name value))))))

(defmacro cendre-themes-test--with-clean-themes (&rest body)
  "Run BODY and restore enabled themes and palette overrides afterward."
  (declare (indent 0))
  `(let ((orig-enabled (copy-sequence custom-enabled-themes))
         (orig-overrides cendre-themes-palette-overrides)
         (modus-themes-to-rotate nil))
     (unwind-protect
         (progn
           (mapc #'disable-theme (copy-sequence custom-enabled-themes))
           (setq cendre-themes-palette-overrides nil)
           ,@body)
       (mapc #'disable-theme (copy-sequence custom-enabled-themes))
       (setq cendre-themes-palette-overrides orig-overrides)
       (dolist (theme (reverse orig-enabled))
         (enable-theme theme)))))

(defun cendre-themes-test--face-plist (theme face)
  "Return the display-spec property list for FACE defined by THEME."
  (let ((spec (car (alist-get theme (get face 'theme-face)))))
    (cdar spec)))

(defun cendre-themes-test--luminance (hex)
  "Return WCAG 2.1 relative luminance for 6-digit hexadecimal color HEX."
  (let ((channels (mapcar
                   (lambda (offset)
                     (let ((c (/ (float (string-to-number
                                         (substring hex offset (+ offset 2)) 16))
                                 255.0)))
                       (if (<= c 0.03928)
                           (/ c 12.92)
                         (expt (/ (+ c 0.055) 1.055) 2.4))))
                   '(1 3 5))))
    (+ (* 0.2126 (nth 0 channels))
       (* 0.7152 (nth 1 channels))
       (* 0.0722 (nth 2 channels)))))

(defun cendre-themes-test--contrast (fg bg)
  "Return WCAG 2.1 contrast ratio between hexadecimal colors FG and BG."
  (let ((l1 (cendre-themes-test--luminance fg))
        (l2 (cendre-themes-test--luminance bg)))
    (/ (+ (max l1 l2) 0.05)
       (+ (min l1 l2) 0.05))))

(ert-deftest cendre-themes-palettes-use-only-depth-colors ()
  (dolist (depth cendre-themes-test--depths)
    (let ((allowed (mapcar (lambda (entry) (downcase (cdr entry)))
                           (cendre-themes--colors depth))))
      (dolist (entry (cendre-themes--palette depth))
        (when (stringp (cadr entry))
          (should (member (downcase (cadr entry)) allowed)))))))

(ert-deftest cendre-themes-palettes-cover-modus ()
  (let ((required (mapcar #'car modus-themes-vivendi-tinted-palette)))
    (dolist (depth cendre-themes-test--depths)
      (let ((palette (cendre-themes--palette depth)))
        (dolist (name required)
          (should (assq name palette))
          (should (cendre-themes-test--resolve name palette)))))))

(ert-deftest cendre-themes-translation-tables-have-unique-targets ()
  (let* ((named (mapcar #'car (cendre-themes--named-colors 'hard)))
         (semantic (mapcar #'car cendre-themes--semantic-mappings))
         (combined (append named semantic)))
    (should (= (length combined)
               (length (delete-dups (copy-sequence combined)))))))

(ert-deftest cendre-themes-preserve-role-map ()
  (let ((palette (cendre-themes--palette 'hard)))
    (should (equal (cendre-themes-test--resolve 'keyword palette) "#d1766e"))
    (should (equal (cendre-themes-test--resolve 'builtin palette) "#fcba81"))
    (should (equal (cendre-themes-test--resolve 'property palette) "#ea9875"))
    (should (equal (cendre-themes-test--resolve 'fnname palette) "#fcba81"))
    (should (equal (cendre-themes-test--resolve 'string palette) "#99af6b"))
    (should (equal (cendre-themes-test--resolve 'docstring palette) "#99af6b"))
    (should (equal (cendre-themes-test--resolve 'type palette) "#4e89a2"))
    (should (equal (cendre-themes-test--resolve 'variable palette) "#e6d5c2"))
    (should (equal (cendre-themes-test--resolve 'operator palette) "#a09384"))
    (should (equal (cendre-themes-test--resolve 'err palette) "#d25780"))
    (should (equal (cendre-themes-test--resolve 'cyan-cooler palette) "#4e89a2"))))

(ert-deftest cendre-themes-shared-colors-do-not-change-with-depth ()
  (let ((hard (cendre-themes--palette 'hard))
        (medium (cendre-themes--palette 'medium))
        (soft (cendre-themes--palette 'soft)))
    (should (equal (cendre-themes-test--resolve 'bg-main hard) "#171311"))
    (should (equal (cendre-themes-test--resolve 'bg-main medium) "#1d1917"))
    (should (equal (cendre-themes-test--resolve 'bg-main soft) "#231f1d"))
    (dolist (name '(fg-main keyword property fnname string type err warning info))
      (should (equal (cendre-themes-test--resolve name hard)
                     (cendre-themes-test--resolve name medium)))
      (should (equal (cendre-themes-test--resolve name medium)
                     (cendre-themes-test--resolve name soft))))))

(ert-deftest cendre-themes-preserve-terminal-role-map ()
  (let ((palette (cendre-themes--palette 'hard)))
    (dolist (expected '((fg-term-black . "#201b19")
                        (fg-term-red . "#d1766e")
                        (fg-term-green . "#99af6b")
                        (fg-term-yellow . "#fcba81")
                        (fg-term-blue . "#58bdff")
                        (fg-term-magenta . "#9480ba")
                        (fg-term-cyan . "#4e89a2")
                        (fg-term-white . "#a09384")
                        (fg-term-black-bright . "#73665b")
                        (fg-term-red-bright . "#d25780")
                        (fg-term-green-bright . "#43b16a")
                        (fg-term-yellow-bright . "#f4a21c")
                        (fg-term-blue-bright . "#8bcfff")
                        (fg-term-magenta-bright . "#a692cd")
                        (fg-term-cyan-bright . "#20c9cb")
                        (fg-term-white-bright . "#e6d5c2")))
      (should (equal (cendre-themes-test--resolve (car expected) palette)
                     (cdr expected)))
      (let ((bg-slot (intern (concat "bg-" (substring (symbol-name (car expected)) 3)))))
        (should (equal (cendre-themes-test--resolve bg-slot palette)
                       (cdr expected)))))))

(ert-deftest cendre-themes-report-invalid-input ()
  (should-error (cendre-themes--palette 'unknown))
  (should-error (cendre-themes--define-theme 'unknown))
  (should-error
   (cendre-themes-test--resolve 'unknown
                                (cendre-themes--palette 'hard)))
  (should-error
   (cendre-themes-test--resolve 'a '((a b) (b a)))))

(ert-deftest cendre-themes-register-and-rotate-in-depth-order ()
  (cendre-themes-test--with-clean-themes
    (should (equal (modus-themes-get-all-known-themes 'cendre-themes)
                   '(cendre cendre-medium cendre-soft)))
    (let ((modus-themes-to-rotate '(modus-operandi modus-vivendi)))
      (dolist (expected '(cendre cendre-medium cendre-soft cendre))
        (call-interactively #'cendre-themes-rotate)
        (should (eq (modus-themes-get-current-theme) expected))
        (should (equal custom-enabled-themes (list expected))))
      (cendre-themes-rotate t)
      (should (eq (modus-themes-get-current-theme) 'cendre-soft)))))

(ert-deftest cendre-themes-select-and-list-colors-commands ()
  (cendre-themes-test--with-clean-themes
    (let (prompted-themes)
      (cl-letf (((symbol-function 'completing-read)
                 (lambda (_prompt table &rest _args)
                   (setq prompted-themes (all-completions "" table))
                   "cendre-medium")))
        (call-interactively #'cendre-themes-select)
        (should (equal prompted-themes '("cendre" "cendre-medium" "cendre-soft")))
        (should (eq (modus-themes-get-current-theme) 'cendre-medium))
        (call-interactively #'cendre-themes-list-colors)
        (unwind-protect
            (should (get-buffer "*cendre-medium-list-all*"))
          (when-let* ((buf (get-buffer "*cendre-medium-list-all*")))
            (kill-buffer buf)))))))

(ert-deftest cendre-themes-overrides-and-modus-helpers ()
  (cendre-themes-test--with-clean-themes
    ;; Palette inspection works before any theme file has been loaded.
    (should (assq 'bg-main (modus-themes-get-theme-palette 'cendre-soft)))
    (should (equal (modus-themes-get-color-value 'bg-main nil 'cendre-soft)
                   "#231f1d"))
    (setq cendre-themes-palette-overrides
          '((bg-main "#101010")
            (cendre-brass "#ffffff")
            (keyword cendre-frost)
            (bg-line-number-active cendre-bg2)))
    (load-theme 'cendre t)
    ;; Reloading an already-loaded theme keeps `provide-theme' and metadata intact.
    (load-theme 'cendre t)
    (should (featurep 'cendre-theme))
    (should (stringp (get 'cendre 'theme-documentation)))
    (should (equal (modus-themes-get-color-value 'fnname t) "#ffffff"))
    (should (equal (modus-themes-get-color-value 'bg-search-current t) "#ffffff"))
    (should (equal (modus-themes-get-color-value 'bg-tab-current t) "#101010"))
    (should (equal (modus-themes-get-color-value 'fg-search-current t) "#101010"))
    (should (equal (with-no-warnings
                     (modus-themes-with-colors
                       (list fnname bg-search-current bg-region)))
                   '("#ffffff" "#ffffff" "#2f1e17")))
    (should (equal (plist-get (cendre-themes-test--face-plist 'cendre 'font-lock-keyword-face)
                              :foreground)
                   "#4e89a2"))
    (should (equal (plist-get (cendre-themes-test--face-plist 'cendre 'line-number-current-line)
                              :background)
                   "#2a2422"))))

(ert-deftest cendre-themes-preserve-comment-and-docstring-faces ()
  (cendre-themes-test--with-clean-themes
    (load-theme 'cendre t)
    (let ((comment (cendre-themes-test--face-plist 'cendre 'font-lock-comment-face))
          (doc (cendre-themes-test--face-plist 'cendre 'font-lock-doc-face))
          (line-cur (cendre-themes-test--face-plist 'cendre 'line-number-current-line)))
      (should (equal (plist-get comment :foreground) "#73665b"))
      (should (eq (plist-get comment :slant) 'italic))
      (should (equal (plist-get doc :foreground) "#99af6b"))
      (should (eq (plist-get doc :slant) 'normal))
      (should (equal (plist-get line-cur :foreground) "#ea9875"))
      (should (equal (plist-get line-cur :background) "#171311")))))

(ert-deftest cendre-themes-keep-builtins-regular-with-bold-constructs ()
  (cendre-themes-test--with-clean-themes
    (let ((modus-themes-bold-constructs t))
      (load-theme 'cendre t)
      (let ((builtin (cendre-themes-test--face-plist
                      'cendre 'font-lock-builtin-face)))
        (should (equal (plist-get builtin :foreground) "#fcba81"))
        (should (eq (plist-get builtin :weight) 'normal))))))

(ert-deftest cendre-themes-maintain-ui-contrast-floors ()
  (dolist (depth cendre-themes-test--depths)
    (let ((palette (cendre-themes--palette depth)))
      (pcase-dolist (`(,fg ,bg ,minimum)
                     '((fg-main bg-main 7.0)
                       (fg-dim bg-main 4.5)
                       (fg-alt bg-main 4.5)
                       (fg-mode-line-active bg-mode-line-active 7.0)
                       (fg-mode-line-inactive bg-mode-line-inactive 4.5)
                       (fg-line-number-active bg-line-number-active 7.0)
                       (fg-main bg-region 7.0)
                       (fg-paren-match bg-paren-match 4.5)
                       (fg-main bg-popup 7.0)
                       (fg-dim bg-popup 4.5)
                       (fg-main bg-completion 7.0)
                       (fg-search-current bg-search-current 7.0)
                       (fg-search-lazy bg-search-lazy 7.0)
                       (fg-mark-select bg-mark-select 4.5)
                       (fg-added bg-added 4.5)
                       (fg-changed bg-changed 4.5)
                       (fg-changed-intense bg-changed-refine 4.5)
                       (fg-removed bg-removed 4.5)
                       (fg-removed-intense bg-removed-refine 4.5)
                       (keyword bg-main 4.5)
                       (fnname bg-main 4.5)
                       (builtin bg-main 4.5)
                       (property bg-main 4.5)
                       (string bg-main 4.5)
                       (docstring bg-main 4.5)
                       (variable bg-main 4.5)
                       (operator bg-main 4.5)
                       (warning bg-main 4.5)
                       (info bg-main 4.5)))
        (let ((ratio (cendre-themes-test--contrast
                      (cendre-themes-test--resolve fg palette)
                      (cendre-themes-test--resolve bg palette))))
          (should (>= ratio minimum))))
      ;; Upstream `frost' and `error' clear 4.5 on hard, sit at 4.51/4.499 on
      ;; medium, and sit at 4.22/4.21 on soft.
      (let ((floor (pcase depth
                     ('hard 4.5)
                     ('medium 4.49)
                     ('soft 4.2))))
        (dolist (role '(type err))
          (should (>= (cendre-themes-test--contrast
                       (cendre-themes-test--resolve role palette)
                       (cendre-themes-test--resolve 'bg-main palette))
                      floor)))))))

(provide 'cendre-themes-test)
;;; cendre-themes-test.el ends here
