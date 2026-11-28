;; -*- lexical-binding: t; -*-
(setq evil-want-keybinding nil)
(setq evil-want-integration t)

(use-package evil
  :ensure t
  :config
  (evil-mode 1)
  (evil-define-key '(normal motion insert) 'global
    (kbd "C-h") #'evil-window-left
    (kbd "C-j") #'evil-window-down
    (kbd "C-k") #'evil-window-up
    (kbd "C-l") #'evil-window-right))

(use-package evil-collection
  :after evil
  :ensure t
  :config
  (evil-collection-init))

(use-package evil-surround
  :after evil
  :ensure t
  :config
  (global-evil-surround-mode))

(use-package evil-easymotion
  :ensure t
  :config
  (evilem-default-keybindings "SPC")) 
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;; 
;; cursor style in tty
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(defun my/evil-update-tty-cursor ()
  "在终端 Emacs 中按 Evil 状态切换光标形状。"
  (unless (display-graphic-p)
    (send-string-to-terminal
     (pcase evil-state
       ('insert  "\e[6 q")    ; 静止竖杠（想要闪烁改为 "\e[5 q"）
       ('replace "\e[4 q")    ; 静止下划线
       (_        "\e[2 q"))))) ; 静止实心长方形（想要闪烁改为 "\e[1 q"）

(dolist (hook '(evil-normal-state-entry-hook
                evil-insert-state-entry-hook
                evil-visual-state-entry-hook
                evil-replace-state-entry-hook
                evil-motion-state-entry-hook
                tty-setup-hook))
  (add-hook hook #'my/evil-update-tty-cursor))


(provide 'init-evil)
