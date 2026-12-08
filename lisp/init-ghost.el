(use-package ghostel
  :ensure t
  :config
 (let ((zsh-path (or (executable-find "zsh")
                      (executable-find "bash"))))
    (when zsh-path
      (setq shell-file-name zsh-path)
      (setq explicit-shell-file-name zsh-path)
      (setq ghostel-shell zsh-path)
      )))

(setq ghostel-module-directory
      (expand-file-name "tty/ghostel/" user-emacs-directory))
(make-directory ghostel-module-directory t)

(provide 'init-ghost)
