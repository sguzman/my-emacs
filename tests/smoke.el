;;; smoke.el --- Bootstrap smoke tests -*- lexical-binding: t; -*-

(require 'ert)

(ert-deftest my-emacs-core-loaded ()
  (should (featurep 'my-emacs-core))
  (should (file-directory-p user-emacs-directory))
  (should savehist-mode)
  (should save-place-mode)
  (should recentf-mode))

(ert-deftest my-emacs-selected-layers-loaded ()
  (let ((expected (split-string (or (getenv "MY_EMACS_TEST_LAYERS") "") " " t)))
    (dolist (name '("git" "nix" "rust"))
      (should (eq (not (null (featurep (intern (concat "my-emacs-" name)))))
                  (not (null (member name expected))))))))

(ert-deftest my-emacs-layer-packages-available ()
  (when (featurep 'my-emacs-git)
    (should (locate-library "magit"))
    (should (executable-find "git")))
  (when (featurep 'my-emacs-nix)
    (should (locate-library "nix-mode")))
  (when (featurep 'my-emacs-rust)
    (should (locate-library "rust-mode"))
    (should (locate-library "eglot"))
    (should (executable-find "rust-analyzer"))))
;;; smoke.el ends here
