;;; -*- lexical-binding: t; -*-
;; 提前声明 markdown-mode，让 lsp-mode 能找到它
(use-package python-mode
  :ensure t)
(use-package zig-mode
  :ensure t)
(use-package rust-mode
  :ensure t)
(use-package go-mode
  :ensure t)
(use-package haskell-mode
  :ensure t)

(use-package nix-mode
  :ensure t)

(use-package lsp-mode
  :ensure t
  :hook ((python-mode c++-mode rust-mode go-mode zig-mode c-mode nix-mode) . lsp-deferred)
  :commands lsp
  :init
  (setq lsp-keymap-prefix "C-c L"))

(use-package lsp-ui
  :ensure t
  :after lsp-mode
  :hook (lsp-mode . lsp-ui-mode)
  :bind (:map lsp-ui-mode-map
              ;; 按快捷键手动弹出/关闭文档浮窗 (glance 模式：移动光标自动消失，非常干净)
              ("C-c d" . lsp-ui-doc-glance)
              ;; 如果你想把焦点切进文档浮窗里滚动阅读、复制代码，按这个键：
              ("C-c D" . lsp-ui-doc-focus-frame)
              ;; 原地预览定义与引用（替代默认跳转，支持终端和 GUI）
              ([remap xref-find-definitions] . lsp-ui-peek-find-definitions)
              ([remap xref-find-references]  . lsp-ui-peek-find-references))
  :custom
  ;; --- 1. 保持界面极致干净：关闭所有自动干扰 ---
  (lsp-ui-sideline-enable nil)          ; 彻底关闭行尾文字提示（防界面杂乱和卡顿）
  (lsp-ui-doc-enable t)                 ; 启用文档模块（供快捷键调用）
  (lsp-ui-doc-show-with-cursor nil)     ; 关闭光标停留自动弹窗
  (lsp-ui-doc-show-with-mouse nil)      ; 关闭鼠标悬停自动弹窗
  (lsp-ui-doc-header nil)               ; 隐藏顶部冗余的符号标题栏，更紧凑
  (lsp-ui-doc-include-signature t)      ; 文档内包含完整的函数签名/类型信息
  (lsp-ui-doc-max-width 80)             ; 限制浮窗最大宽度
  (lsp-ui-doc-max-height 20)            ; 限制浮窗最大高度

  ;; --- 2. 兼容 GUI 与 Terminal 终端浮窗 ---
  ;; GUI 下用漂亮的 childframe，Terminal 下自动降级为 overlay 浮窗
  (lsp-ui-doc-use-childframe (display-graphic-p))
  ;; 在光标附近弹出（at-point），Terminal 下定位最准确，不会遮挡视野
  (lsp-ui-doc-position 'at-point)
  ;; 允许在文档浮窗里渲染 Markdown 语法高亮
  (lsp-ui-doc-use-webkit nil))

;;; Corfu in-buffer completion configuration
(use-package corfu
  :ensure t
  :custom
  (corfu-cycle t)                ;; 到达列表首尾时循环
  (corfu-auto t)                 ;; 输入时自动弹出补全框
  (corfu-auto-delay 0.15)        ;; 触发延迟（秒）
  (corfu-auto-prefix 2)          ;; 输入至少 2 个字符后自动弹出
  (corfu-quit-no-match 'separator)
  (corfu-preview-current nil)    ;; 不自动将当前候选项插入 Buffer
  :bind
  (:map corfu-map
        ("TAB" . corfu-insert)
        ([Tab] . corfu-insert))
  :init
  (global-corfu-mode 1))

;; 终端环境下补充 TTY 渲染支持（GUI 下不影响）
(unless (display-graphic-p)
  (use-package corfu-terminal
    :ensure t
    :after corfu
    :config
    (corfu-terminal-mode 1)))

(provide 'init-corfu)
;;; corfu ends here)

;;; cape backend for non-programming
(use-package cape
  :ensure t
  :init
  ;; 全局默认补充文件路径补全和动态单词补全（可选，不需要可删除这两行）
  (add-to-list 'completion-at-point-functions #'cape-file)
  (add-to-list 'completion-at-point-functions #'cape-dabbrev)

  ;; 3. 精准替代原 company 在 org-mode-hook 中的配置：
  ;; 原逻辑：((company-capf company-dabbrev) company-files)
  :hook (org-mode . (lambda ()
                      (setq-local completion-at-point-functions
                                  (list (cape-capf-super
                                         #'cape-dabbrev
                                         ;; 保留 org-mode 自带的原生补全 (对应原 company-capf)
                                         (car completion-at-point-functions))
                                        #'cape-file)))))

;;minibuffer completetion framework UI plugin
(use-package vertico
  :ensure t
  :init
  (vertico-mode 1))

;; search and locate commands
(use-package consult
  :ensure t)

(use-package consult-lsp
  :ensure t)

(add-hook 'prog-mode-hook #'yas-minor-mode)

(provide 'init-lsp)
