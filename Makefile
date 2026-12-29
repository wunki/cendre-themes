EMACS ?= emacs
EMACSFLAGS ?= -Q --batch
FILES = cendre-themes.el cendre-theme.el cendre-medium-theme.el cendre-soft-theme.el
ALL_FILES = $(FILES) test/cendre-themes-test.el

.PHONY: check test compile checkdoc clean

check: compile test checkdoc clean

compile:
	$(EMACS) $(EMACSFLAGS) -L . \
		--eval '(setq byte-compile-error-on-warn t)' \
		-f batch-byte-compile $(ALL_FILES)

test:
	$(EMACS) $(EMACSFLAGS) -L . -L test \
		-l test/cendre-themes-test.el \
		-f ert-run-tests-batch-and-exit

checkdoc:
	$(EMACS) $(EMACSFLAGS) \
		--eval '(progn \
			(require '\''checkdoc) \
			(let ((checkdoc-diagnostic-buffer "*checkdoc*") (found nil)) \
				(dolist (f '\''($(patsubst %,"%",$(ALL_FILES)))) \
					(with-current-buffer (get-buffer-create checkdoc-diagnostic-buffer) \
						(let ((inhibit-read-only t)) (erase-buffer))) \
					(with-current-buffer (find-file-noselect f) \
						(checkdoc-current-buffer t)) \
					(with-current-buffer checkdoc-diagnostic-buffer \
						(goto-char (point-min)) \
						(when (re-search-forward "^[a-zA-Z0-9._/-]+:[0-9]+:" nil t) \
							(setq found t) \
							(princ (buffer-string))))) \
				(when found (kill-emacs 1))))'

clean:
	rm -f $(addsuffix c,$(ALL_FILES))
