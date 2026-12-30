;;; byte-compile.el --- Build-time Lisp compilation -*- lexical-binding: t; -*-

(require 'bytecomp)

;; Nix builds produce deterministic byte code. Native compilation can run
;; separately on the user's machine.
(when (boundp 'native-comp-jit-compilation)
  (setq native-comp-jit-compilation nil))

(let* ((root (or (getenv "MY_EMACS_COMPILE_DIR")
                 (error "MY_EMACS_COMPILE_DIR is missing")))
       (core (expand-file-name "core.el" root))
       (layers (directory-files (expand-file-name "layers" root) t "\\.el\\'")))
  (dolist (file (cons core layers))
    (unless (and (byte-compile-file file)
                 (file-exists-p (byte-compile-dest-file file)))
      (error "Failed to byte-compile %s" file))
    (when (equal file core)
      (load (byte-compile-dest-file core) nil nil t))))

;;; byte-compile.el ends here
