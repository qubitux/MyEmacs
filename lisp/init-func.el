;;; -*- lexical-binding: t; -*-
;;---------------------------
;;ensure program have been installed in PATH which is system environmental varible
;;---------------------------
(defun init-func-ensure-program (prog &optional pkg)
  "检查 PROG 是否在 PATH 中存在；不存在则用系统包管理器交互式安装 PKG（默认=PROG）。"
  (unless pkg (setq pkg prog))
  (if (executable-find prog)
      (message "✅ %s has existed" prog)
    (progn
      (message "⚠️  %s hasn't existed, ready to install %s" prog pkg)
      (cond
        ;; Debian/Ubuntu/Linux Mint
        ((executable-find "apt")
         (shell-command (format "sudo apt install %s" pkg)))
        ;; Fedora/RHEL/CentOS
        ((executable-find "dnf")
         (shell-command (format "sudo dnf install %s" pkg)))
        ;; Arch/Manjaro
        ((executable-find "pacman")
         (shell-command (format "sudo pacman -S %s" pkg)))
        ;; openSUSE
        ((executable-find "zypper")
         (shell-command (format "sudo zypper install %s" pkg)))
        (t (error "❌ 不支持的包管理器，请手动安装 %s" pkg)))
      ;; 安装后刷新 Emacs 的 PATH 缓存
      (exec-path-from-shell-copy-env "PATH")
      (message "✅ %s 安装完成" pkg))))

;; 示例：确保安装 ripgrep（程序名和包名一样）
;;(init-func-ensure-program "zsh")

;; 示例：确保安装 fzf(程序名=rg，包名=rigrep)
;;(init-func-ensure-program "rg" "rigrep")

(defun my/org-src-babel-eglot ()
  "在 C-c ' 临时编辑窗口中为特定语言启动 Eglot"
  (when (derived-mode-p 'python-mode 'python-ts-mode) ; 可按需添加其他语言
    ;; 为临时 buffer 分配一个当前目录下的虚拟文件名，满足 LSP 协议要求
    (unless buffer-file-name
      (setq-local buffer-file-name
                  (expand-file-name (format "org-src-tmp-%s.py" (md5 (buffer-name)))
                                    default-directory)))
    (eglot-ensure)))

;; 进入 C-c ' 编辑模式时自动挂载
(add-hook 'org-src-mode-hook #'my/org-src-babel-eglot)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;
;;;self-define lifetime hooks
;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(defvar my/gui-setup-hook nil
  "Trigger the hook after making a GUI first")

(defvar my/terminal-setup-hook nil
  "Trigger the hook after making a Termianl first")

;; record the status for above two hooks. make sure triggered only once
(defvar my/--gui-initialized nil)
(defvar my/--terminal-initialized nil)

(defun my/trigger-env-hooks (&optional frame)
  "根据 FRAME 类型触发对应的环境钩子。"
  (let ((target-frame (or frame (selected-frame))))
    (if (display-graphic-p target-frame)
        (unless my/--gui-initialized
          (setq my/--gui-initialized t)
          (with-selected-frame target-frame
            (run-hooks 'my/gui-setup-hook)))
      (unless my/--terminal-initialized
        (setq my/--terminal-initialized t)
        (with-selected-frame target-frame
          (run-hooks 'my/terminal-setup-hook))))))

;; 3. 挂载到 Emacs 启动与新建窗口流程
(if (daemonp)
    ;; Daemon 模式：等待 client 连接创建窗口时再判断并触发
    (add-hook 'after-make-frame-functions #'my/trigger-env-hooks)
  ;; 普通启动模式：Emacs 初始化完成后立即触发
  (add-hook 'emacs-startup-hook #'my/trigger-env-hooks))


(provide 'init-func)
