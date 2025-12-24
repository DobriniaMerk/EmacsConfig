;; MerkD's (mine) emacs config

(add-to-list 'load-path "~/.emacs.d/local/")

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)


(unless (package-installed-p 'use-package)
  ;; only fetch the archives if you don't have use-package installed
  (package-refresh-contents)
  (package-install 'use-package))
(require 'use-package)

;; (setq use-package-always-ensure t)  ;; uncomment to install everything use-package'ed
;; (setq use-package-always-defer nil)
;; (setq use-package-verbose t)
;; (setq use-package-compute-statistics t)

;; Optimisations asked by lsp-doctor
(setq gc-cons-threshold (* 100 (* 1024 1024))) ;; 100mb
(setq read-process-output-max (* 1024 1024))  ;; 1mb
;; Optimisations

(setq load-prefer-newer t)
(defun org-agenda-list-todo ()
  "Displays agenda and all TODO's screen"
  (org-agenda nil "n"))
(add-hook 'after-init-hook 'org-agenda-list-todo)
(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)
(which-key-mode)


(use-package ultra-scroll
  :vc (:url "https://github.com/jdtsmith/ultra-scroll") ; if desired (emacs>=v30)
  :init
  (setq scroll-conservatively 3 ; or whatever value you prefer, since v0.4
        scroll-margin 0)        ; important: scroll-margin>0 not yet supported
  (setq pixel-scroll-precision-interpolate-page t)
  :config
  (ultra-scroll-mode 1))


(setq-default indent-tabs-mode nil)

(defun prosoitos-backward-kill-spaces-or-char-or-word ()
  "Better kill word."  ;; TODO: make even better
  (interactive)
  (cond
    ((looking-back (rx (char word)) 1)
      (backward-kill-word 1))
    ((looking-back (rx (char blank)) 1)
      (delete-horizontal-space t))
    (t
      (backward-delete-char 1))))

(defun beginnig-of-line-or-indentation ()
  "Move point to beginning of indentation, then cycling betwen line and indentation beginning."
  (interactive)
  (let ((prev-point (point)))
    (back-to-indentation)
    (when (eq prev-point (point))
      (beginning-of-line)))
  )

(defun code-format ()
  "Format entire buffer with corresponding formatter."
  (interactive)
  (unless (cond
            ((equal major-mode 'python-mode)
              (python-black-buffer)
              (py-isort-buffer)
              (print "Applied black and isort.")
              t))
    (let* ((region-start (if (use-region-p)
                             (region-beginning)
                           (line-beginning-position)))
           (region-end (if (use-region-p)
                           (region-end)
                         (line-end-position))))
      (lsp-format-region region-start region-end))))

(defun toggle-fold ()
  (interactive)
  (save-excursion
    (beginning-of-line)
    (end-of-line)
    (hs-toggle-hiding)))

(defun org-style-as-code (beg end)
    "Surrounds region from BEG to END by ~."
    (interactive "*r")
    (save-excursion
      (goto-char end)
      (insert "~")
      (goto-char beg)
      (insert "~"))
    (goto-char (+ 1 (point))))

(global-set-key (kbd "<C-backspace>") 'prosoitos-backward-kill-spaces-or-char-or-word)
(global-set-key (kbd "C-a") 'beginnig-of-line-or-indentation)
(keymap-global-set "C-v" #'pixel-scroll-interpolate-down)
;; (keymap-global-set "C-v" #'View-scroll-half-page-forward)
(keymap-global-set "M-v" #'pixel-scroll-interpolate-up)
;; (keymap-global-set "M-v" #'View-scroll-half-page-backward)

(keymap-global-set "M-o" 'other-window)

(use-package lsp-mode
  :hook ((prog-mode . lsp)
          (lsp-mode . lsp-enable-which-key-integration))
  :bind-keymap ("M-l" . lsp-command-map)
  :bind (:map prog-mode-map ("C-c f" . code-format)
         :map lsp-command-map ("r" . lsp-rename))
  :custom
  (lsp-keymap-prefix "M-l")
  (lsp-clients-clangd-args '("-j=4" "-background-index" "-log=error"))
  (push '((asm-mode . "asm")) lsp-language-id-configuration)
  ;; (lsp-auto-guess-root t)
  ;; (lsp-lens-enable nil)
  ;; (lsp-enable-suggest-server-download nil)
  )

(use-package lsp-ui
  ;; :custom (lsp-ui-sideline-show-hover nil)
  )

(use-package company
  :hook (scala-mode . company-mode)
  :custom
  (lsp-completion-provider :capf)
  (company-minimum-prefix-length 2)
  (company-idle-delay 0.0) ;; default is 0.2
  :config
  (yas-global-mode))

(use-package flycheck
  :hook (after-init . global-flycheck-mode))

(use-package projectile
  :config
  (define-key projectile-mode-map (kbd "C-c p") 'projectile-command-map))

(use-package lsp-pyright
  :custom
  (lsp-pyright-langserver-command "pyright")
  :hook (python-mode . (lambda ()
                         (require 'lsp-pyright)
                         (lsp))))

(use-package pet
  :config
  (add-hook 'python-mode-hook 'pet-mode -10)
  (add-hook 'python-ts-mode-hook 'pet-mode -10))


;; (use-package python-black
;;   :after python
;;   :hook (python-mode . python-black-on-save-mode-enable-dwim))

(use-package editorconfig
  :config
  (editorconfig-mode 1))


(use-package devdocs
  :bind (("C-h D" . 'devdocs-lookup)))

(use-package treesit
  :custom
  (treesit-font-lock-level 4))

(use-package treesit-auto
  :custom
  (treesit-auto-install 'prompt)
  :config
  (treesit-auto-add-to-auto-mode-alist 'all)
  (global-treesit-auto-mode))

(use-package vertico
  :custom
  (vertico-scroll-margin 0) ;; Different scroll margin
  (vertico-count 20) ;; Show more candidates
  (vertico-resize t) ;; Grow and shrink the Vertico minibuffer
  (vertico-cycle t) ;; Enable cycling for `vertico-next/previous'
  :init
  (vertico-mode))

(use-package savehist
  :init
  (savehist-mode))

(use-package emacs
  :hook (minibuffer-setup . cursor-intangible-mode)
  :custom
  (enable-recursive-minibuffers t)
  (read-extended-command-predicate #'command-completion-default-include-p)
  :init
  ;; Do not allow the cursor in the minibuffer prompt
  (setq minibuffer-prompt-properties
    '(read-only t cursor-intangible t face minibuffer-prompt))
  (setq inhibit-splash-screen t)
  (add-hook 'window-setup-hook 'toggle-frame-maximized t)
  :config
  (blink-cursor-mode -1) ;; disable cursor blinking
  )


(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

;; Enable rich annotations using the Marginalia package
(use-package marginalia
  :bind (:map minibuffer-local-map
          ("M-A" . marginalia-cycle))
  :init
  (marginalia-mode))


(use-package windresize
  :bind (("C-c r" . 'windresize)))

(use-package doom-modeline
  :init (doom-modeline-mode 1))

;; Ligatures for Cascadia/Fira Mono fonts
(use-package ligature
  :load-path "path-to-ligature-repo"
  :config
  ;; Enable the "www" ligature in every possible major mode
  (ligature-set-ligatures 't '("www"))
  ;; Enable traditional ligature support in eww-mode, if the
  ;; `variable-pitch' face supports it
  (ligature-set-ligatures 'eww-mode '("ff" "fi" "ffi"))
  ;; Enable all Cascadia and Fira Code ligatures in programming modes
  (ligature-set-ligatures 'prog-mode
    '(;; == === ==== => =| =>>=>=|=>==>> ==< =/=//=// =~
       ;; =:= =!=
       ("=" (rx (+ (or ">" "<" "|" "/" "~" ":" "!" "="))))
       ;; ;; ;;;
       (";" (rx (+ ";")))
       ;; && &&&
       ("&" (rx (+ "&")))
       ;; !! !!! !. !: !!. != !== !~
       ("!" (rx (+ (or "=" "!" "\." ":" "~"))))
       ;; ?? ??? ?:  ?=  ?.
       ("?" (rx (or ":" "=" "\." (+ "?"))))
       ;; %% %%%
       ("%" (rx (+ "%")))
       ;; |> ||> |||> ||||> |] |} || ||| |-> ||-||
       ;; |->>-||-<<-| |- |== ||=||
       ;; |==>>==<<==<=>==//==/=!==:===>
       ("|" (rx (+ (or ">" "<" "|" "/" ":" "!" "}" "\]"
                     "-" "=" ))))
       ;; \\ \\\ \/
       ("\\" (rx (or "/" (+ "\\"))))
       ;; ++ +++ ++++ +>
       ("+" (rx (or ">" (+ "+"))))
       ;; :: ::: :::: :> :< := :// ::=
       (":" (rx (or ">" "<" "=" "//" ":=" (+ ":"))))
       ;; // /// //// /\ /* /> /===:===!=//===>>==>==/
       ("/" (rx (+ (or ">"  "<" "|" "/" "\\" "\*" ":" "!"
                     "="))))
       ;; .. ... .... .= .- .? ..= ..<
       ("\." (rx (or "=" "-" "\?" "\.=" "\.<" (+ "\."))))
       ;; -- --- ---- -~ -> ->> -| -|->-->>->--<<-|
       ("-" (rx (+ (or ">" "<" "|" "~" "-"))))
       ;; *> */ *)  ** *** ****
       ("*" (rx (or ">" "/" ")" (+ "*"))))
       ;; www wwww
       ("w" (rx (+ "w")))
       ;; <> <!-- <|> <: <~ <~> <~~ <+ <* <$ </  <+> <*>
       ;; <$> </> <|  <||  <||| <|||| <- <-| <-<<-|-> <->>
       ;; <<-> <= <=> <<==<<==>=|=>==/==//=!==:=>
       ;; << <<< <<<<
       ("<" (rx (+ (or "\+" "\*" "\$" "<" ">" ":" "~"  "!"
                     "-"  "/" "|" "="))))
       ;; >: >- >>- >--|-> >>-|-> >= >== >>== >=|=:=>>
       ;; >> >>> >>>>
       (">" (rx (+ (or ">" "<" "|" "/" ":" "=" "-"))))
       ;; #: #= #! #( #? #[ #{ #_ #_( ## ### #####
       ("#" (rx (or ":" "=" "!" "(" "\?" "\[" "{" "_(" "_"
                  (+ "#"))))
       ;; ~~ ~~~ ~=  ~-  ~@ ~> ~~>
       ("~" (rx (or ">" "=" "-" "@" "~>" (+ "~"))))
       ;; __ ___ ____ _|_ __|____|_
       ("_" (rx (+ (or "_" "|"))))
       ;; Fira code: 0xFF 0x12
       ("0" (rx (and "x" (+ (in "A-F" "a-f" "0-9")))))
       ;; Fira code:
       "Fl"  "Tl"  "fi"  "fj"  "fl"  "ft"
       ;; The few not covered by the regexps.
       "{|"  "[|"  "]#"  "(*"  "}#"  "$>"  "^="))
  ;; Enables ligature checks globally in all buffers. You can also do it
  ;; per mode with `ligature-mode'.
  (global-ligature-mode t))

(use-package avy
  :bind (("M-j" . 'avy-goto-char-timer)))

(use-package drag-stuff
  :config (drag-stuff-define-keys)
  :bind (
          ("M-n" . 'drag-stuff-down)
          ("M-p" . 'drag-stuff-up))
  )

;; Doesn't supports c++ yet.
;; (use-package combobulate
;;   :custom
;;   (combobulate-key-prefix "C-c o")
;;   :hook ((prog-mode . combobulate-mode))
;;   ;; Amend this to the directory where you keep Combobulate's source
;;   ;; code.
;;   :load-path ("~/.emacs.d/combobulate"))

;;-------------------------------------------------_ORG_MODE_---------------------------------------------------;;
(use-package org
  :bind (
          ("C-c a" . 'org-agenda)
          ("C-c l" . 'org-store-link)
          ("C-c c" . 'org-capture)
          ("M-c" . 'org-style-as-code))
  :hook (org-mode . (lambda nil
                      (variable-pitch-mode)
                      (visual-line-mode)
                      (visual-fill-column-mode)
                      (dolist (face '((org-level-1 . 1.4)
                                       (org-level-2 . 1.33)
                                       (org-level-3 . 1.25)
                                       (org-level-4 . 1.15)
                                       (org-level-5 . 1.1)
                                       (org-level-6 . 1.1)
                                       (org-level-7 . 1.1)
                                       (org-level-8 . 1.1)))
                        (set-face-attribute (car face) nil :weight 'bold :height (cdr face) :family "YS Music")))) ;; Yes, i stole header font from Yandex.Music
  :config
  (setq
    org-default-notes-file (concat org-directory "/notes.org")
    org-agenda-files (list "~/org/homework.org" org-default-notes-file)
    org-hierarchical-todo-statistics nil ;; TODO cookie tracks not only direct children
    ;; org-agenda-todo-list-sublevels nil ;; only include top-level TODO's in agenda
    org-hide-emphasis-markers t
    org-edit-src-content-indentation 0
    org-capture-templates '(("n" "Note" entry
                              (file+headline org-default-notes-file "Notes")
                              "** %^{Header}\n%t\n%?"
                              :empty-lines 1)
                             ("t" "Task" entry
                               (file+headline org-default-notes-file "Tasks")
                               "** TODO %^{Header}\n%t\n%?"
                               :empty-lines 1)
                             ("d" "Homework deadline" entry
                               (file "~/org/homework.org")
                               "*** TODO %? %^g\n DEADLINE: %^{Deadline}t\n"
                               :empty-lines 0)
                             ("s" "Homework schedule" entry
                               (file "~/org/homework.org")
                               "*** %? %^g\n SCHEDULED: %^{Deadline}T\n"
                               :empty-lines 0)
                             ("c" "Code TODO" entry
                               (file+headline org-default-notes-file "Code")
                               "** TODO %^{Header}\n%t\n%a\n%?"
                               :empty-lines 1)
                             ))
  (font-lock-add-keywords 'org-mode
    '(("^ +\\([+]\\) "
        (0 (prog1 () (compose-region (match-beginning 1) (match-end 1) "•"))))))

  (custom-theme-set-faces
    'user
    '(org-block ((t (:inherit fixed-pitch))))
    '(org-code ((t (:inherit (shadow fixed-pitch))))))
  (org-babel-do-load-languages 'org-babel-load-languages '(
                                                            (C . t)
                                                            (shell . t)
                                                            (python . t)
                                                            ))
  (setq org-confirm-babel-evaluate nil))

(use-package org-superstar   ;; strangely not listed on MELPA, installed from file
  :hook (org-mode . (lambda () (org-superstar-mode 1))))

(use-package htmlize)

;;-------------------------------------------------_ORG_MODE_---------------------------------------------------;;


(add-hook 'prog-mode-hook 'display-line-numbers-mode)
(add-hook 'prog-mode-hook 'electric-pair-mode)
(add-hook 'prog-mode-hook
  (lambda () (setq-local show-trailing-whitespace t)))
(add-hook 'prog-mode-hook
  (lambda () (add-hook 'before-save-hook 'delete-trailing-whitespace nil t))) ;; IDK what nil sets, but t makes this hook local to buffer
(add-hook 'c++-mode-hook
  (lambda () (setq-local flycheck-clang-language-standard "c++20")))
(add-hook 'c++-ts-mode-hook
  (lambda () (setq-local flycheck-clang-language-standard "c++20")))
(add-hook 'prog-mode-hook 'drag-stuff-mode)
(add-hook 'prog-mode-hook 'column-number-mode)

(add-hook 'prog-mode-hook
  (lambda () (local-set-key (kbd "C-<tab>") 'toggle-fold)))


(use-package gruvbox-theme
  :config (load-theme 'gruvbox-dark-hard t))

(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(custom-safe-themes
    '("5a0ddbd75929d24f5ef34944d78789c6c3421aa943c15218bac791c199fc897d"
       "8363207a952efb78e917230f5a4d3326b2916c63237c1f61d7e5fe07def8d378"
       "9fb69436c074b82a62b78b8d733e6274d0bd16d156f7b094e2afe4345c040c49"
       default))
 '(delete-selection-mode nil)
 '(gdb-many-windows t)
 '(package-selected-packages
    '(ace-window ccls cfrs cmake-font-lock company devdocs doom-modeline
       drag-stuff flycheck golden-ratio-scroll-screen good-scroll
       gruvbox-theme hl-todo htmlize hydra ligature lsp-pyright lsp-ui
       magit marginalia olivetti orderless org-super-agenda
       org-superstar pet pfuture projectile python-black realgud
       treesit-auto tsc ultra-scroll vertico visual-fill-column
       windresize yasnippet-snippets))
 '(package-vc-selected-packages
    '((ultra-scroll :vc-backend Git :url
        "https://github.com/jdtsmith/ultra-scroll")))
 '(safe-local-variable-values '((cmake-tab-width . 2))))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(default ((t (:family "Fira Code" :foundry "CTDB" :slant normal :weight regular :height 120 :width normal))))
 '(org-block ((t (:inherit fixed-pitch))))
 '(org-code ((t (:inherit (shadow fixed-pitch))))))
(put 'narrow-to-region 'disabled nil)
(put 'narrow-to-page 'disabled nil)
