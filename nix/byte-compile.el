;;; byte-compile.el --- Build-time Lisp compilation -*- lexical-binding: t; -*-

(require 'bytecomp)

;; Nix builds produce deterministic byte code.
(when (boundp 'native-comp-jit-compilation)
  (setq native-comp-jit-compilation nil))

(let* ((root (or (getenv "MY_EMACS_COMPILE_DIR")
                 (error "MY_EMACS_COMPILE_DIR is missing")))
       (core (expand-file-name "core.el" root))
       (features (directory-files (expand-file-name "features" root) t "\\.el\\'"))
       (layers (directory-files (expand-file-name "layers" root) t "\\.el\\'")))
  (dolist (file (append (list core) features layers))
    (unless (and (byte-compile-file file)
                 (file-exists-p (byte-compile-dest-file file)))
      (error "Failed to byte-compile %s" file))
    (when (equal file core)
      (load (byte-compile-dest-file core) nil nil t))))

;;; byte-compile.el ends here
