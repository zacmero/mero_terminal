# Mero Terminal

This repository contains my personal dotfiles for a portable, universal terminal environment. It is designed to work across **Ubuntu, Debian, Arch Linux, and WSL**, automatically detecting the architecture (x86 or ARM) and distribution to install the correct tools.

## Lightweight / headless installation

Run `./install_lite.sh` as your normal login user, with non-interactive sudo available.
It installs **zoxide, Atuin, Neovim (0.12+ nightly by default), the existing LazyVim
configuration, Oh My Posh with the custom Bash prompt, ripgrep (`rg`), fastfetch,
croc, GitHub CLI (`gh`), tmux with TPM/plugins, and Herdr**. Git, curl, archive
utilities, Python (for release metadata), and `fd` provide
editor/install support. Prebuilt release binaries avoid Rust/Go builds. No
WezTerm, image/video renderers, desktop fonts, AI runtimes, or language/toolchain
managers are installed by this path. LSP servers requested by your existing
LazyVim config may still need their language runtimes when you use them.

```bash
./install_lite.sh
# Install/repair every managed dotfile without downloading tools:
./install_lite.sh --configs-only
```

**Both installers link all managed configurations before tool installation**, even
for tools that are skipped or fail: Bash/profile, tmux, Neovim, Atuin, prompt,
fastfetch, WezTerm, Yazi, Superfile, Herdr, LazyGit, AIChat, OpenCode, Codex,
Antigravity, desktop entries, and repository helper scripts. Existing configs
are backed up under `~/mero_terminal_backup/<timestamp>/`, preserving their
relative paths. Histories, credentials, and application databases stay local.
Do not move this checkout after installation, because these are symlinks.

Lite mode links the tracked `lite-session.sh` to
`~/.config/mero-terminal/session.sh`; the full installer links `full-session.sh`.
Lite mode disables Neovim image/video rendering and limits plugin/build
concurrency to one. Lite mode uses Neovim’s bundled parsers and disables
automatic parser downloads, compilation, and bulk updates. No compiler is
installed. If you later choose to add a parser with `:TSInstall <language>`,
install a C compiler and the Tree-sitter CLI first; Tree-sitter’s separate job pool is capped at one,
but large grammars can still exceed this machine’s memory. The shared Bash config guards absent navigation/history
commands and falls back to standard `ls`/`rm` when eza/trash are absent. Directory
changes no longer print automatic listings in either mode. Nerd Font
icons use the font on your connecting terminal; no server fonts are required.

**Lazy loading is the default** for slow shell integrations that provide
functionality only when used. Their normal commands initialize them on first use.

If NVM is installed, your first `nvm` command loads it and enables completion
for the rest of the Bash session. Run `nvm use default` to select the default
version, or `nvm use` in a project with an `.nvmrc`. Before activation,
`node` and `npm` resolve from your existing `PATH`.
Create `~/.config/mero-terminal/disable-nvm` to opt out of lazy loading on a host.

Installers preserve timestamped output and failure logs under
`~/.local/state/mero-terminal/`. Tool failures continue to independent steps and
configuration verification; a run with recorded failures exits **1**, so it is
never reported as fully successful. `install.sh` also exposes its latest failure
log at `~/failed-installations.txt` and preserves the previous log. Invalid OS,
architecture, or missing package privileges still stop tool setup, with configs
already linked where possible. Rerun the same installer to retry failed steps.
The full installer defaults to skipping WezTerm without an active display;
`MERO_INSTALL_WEZTERM=1` explicitly enables it. Arch refreshes use a full
`pacman -Syu` rather than a partial upgrade. Fastfetch uses the distro package,
and the DOC preview helper uses an isolated Python venv rather than system pip.
Neovim downloads are validated before replacing the active executable. Full-suite
Fabric downloads use the current architecture-specific tarball asset names.
Packages within a full-suite group are attempted independently.

Package setup checks for at least 160 MiB available RAM and records a failure
instead of starting when memory is already too tight.

On a machine with about 1 GB RAM and no swap, avoid running several agent/editor
processes or bulk language-server installs at once. Lite mode reduces installation
work but cannot prevent unrelated processes from exhausting memory.

### Diagnosis of this machine (2026-10-10)

The original failure file recorded **Fabric** and **DOC preview helper**. Fabric's
installer searched for `fabric-linux-amd64`, but the upstream release now ships
`fabric_Linux_x86_64.tar.gz` (and an ARM64 tarball); the full installer now handles
those assets. The DOC helper attempted `pip install --user` against Ubuntu
26.04's externally managed Python, making PEP 668 the likely cause; it now uses a
venv. The original file contained labels only, so the exact DOC error was not
retained. Bash/profile and editor symlinks were absent because linking happened
late in the original script. Disk capacity was adequate (41 GB free).
Separately, the kernel recorded an out-of-memory kill of Codex at 21:02 on this
951 MiB/no-swap machine; that confirms RAM pressure, but does not establish why
the installer stopped. New logs retain actual command output for diagnosis.

## Features

-   **Shell:** Bash with a tracked `oh-my-posh` lean rainbow prompt, `zoxide` navigation, and Atuin shell history and [agent sessions](#atuin-threads). The prompt is shell-level, so it applies in any Bash session, not just WezTerm.
-   **Terminal:** WezTerm with a tracked config and best-effort default-terminal handoff.
-   **Editor:** Neovim nightly (0.12+) with LazyVim configuration (fully tracked in this repo).
-   **Tools:** `eza` (ls replacement), `bat` (cat replacement), `fzf`, `tmux`, `lazygit`, `lazydocker`, `trash-cli`, `yazi` and `superfile` (`spf`) as independent terminal file managers, `croc` (secure file transfer), `mise` (environment manager), `atuin` (shell history), `herdr` (agent multiplexer), `aichat` (LLM CLI), `fabric` (AI prompt/pattern toolkit), `rtk` (Rust token killer CLI proxy), `antigravity`/`agy` (agent CLI, configs, MCPs, skills, and plugins), and `merodoc-preview` (lightweight Word document preview helper).
-   **Media Viewers:** Yazi auto-detects the richest image renderer supported by the terminal or desktop session, with `chafa` as its low-resource fallback. The installer adds `ueberzugpp` on GUI machines. Neovim uses `image.nvim` with a `chafa` fallback when the terminal cannot render images directly.
-   **Universal:** Single script setup for different Linux distributions and architectures.

## Bash Readline Vi Mode

Bash keeps the normal emacs/readline editing mode by default, but includes a tracked vi-mode toggle for fast command-line editing when you want it.

### Behavior:
*   **Default mode:** Bash starts in standard `emacs` mode.
*   **Vi toggle:** `F8` toggles the current shell session between `vi` and `emacs`, and in WezTerm it also injects an automatic `Enter` so the prompt redraws cleanly on a fresh line. In vi mode, `Esc` switches between insert and command mode inside the command line.
*   **Prompt indicator:** When vi mode is active, the prompt bar shows a single green `` icon beside the project language badges.
*   **WezTerm-safe:** WezTerm maps `F8` to a stable shell control sequence, and Bash also keeps the standard terminal F8 escape as a fallback.
*   **Line editor bridge:** In vi command mode, `v` opens the current prompt buffer in `$VISUAL`/`$EDITOR` and writes the edited text back into the command line when you quit the editor. It does not auto-execute the result, so `:wq` returns you to the prompt with the updated command ready.
*   **Readline boundary:** Bash readline vi mode still does not implement true Vim visual selection inside the prompt. The supported high-level path is `Esc`, then `v`, edit in Neovim, then `:wq` back to the prompt buffer.
*   **Portable:** The behavior is tracked in `bashrc`, so fresh installs get it automatically.

### Mero Vim Mode Workflow:
*   **Enter Mero vi mode:** Press `F8`. The prompt redraws on a new line and the green `` marker confirms vi mode is active.
*   **Switch to command mode:** Press `Esc` while editing the current command line.
*   **Open the current line in Neovim:** Press `v` from vi command mode.
*   **Return the edited line to the prompt:** Quit Neovim with `:wq`. The edited command comes back into the shell buffer and waits there for you to run or keep editing.
*   **Leave Mero vi mode:** Press `F8` again to go back to the normal emacs/readline mode.

---

## Yazi (Terminal File Manager)

Yazi is an advanced, fast terminal file manager. This setup automatically installs `yazi` and its companion `ya` utility.

### Features:
*   **Automatic `cd` on exit:** When you quit `yazi`, your shell's current directory will automatically change to the last directory you were browsing in `yazi`.
*   **Predictable `Ctrl+C` exit:** Closing `yazi` with `Ctrl+C` leaves the shell in the directory where Yazi was closed.
*   **Neovim-first editing:** `nvim` is exported as the default `EDITOR`/`VISUAL`, and pressing `Enter` on text/code files in `yazi` opens them in Neovim. DOCX files can route through the same Neovim path as lightweight previews, and legacy `.doc` files fall back to LibreOffice/soffice when it is installed. You can also call `:MeroDoc` directly inside Neovim to reopen a Word file as a preview.
*   **Git status in Yazi:** The official `git.yazi` plugin shows per-file Git state inside Git repositories: `M` modified, `A` added, `?` untracked, `D` deleted, and `U` updated. The installer installs the pinned plugin and links these fetcher rules on every machine.
*   **Selection-friendly mode:** Use `yazi-select` when you want the same file manager view but need to mouse-select/copy text from the terminal instead of letting Yazi capture mouse events.
*   **Opt-in launcher:** `yazi-select` is separate from the normal `yazi` command, so you can keep the regular mouse behavior unless you explicitly want terminal selection.
*   **IDE mode for Neovim:** Run `ide` (or `nvide`) inside any project folder to open the tracked `MeroIde` layout: one Neo-tree sidebar on the left and one real editor buffer in the center. It resumes a recent project file when possible, otherwise falls back to a smart starter file such as `README.md`, `main.*`, `index.*`, `app.*`, or `init.*`, then to the first tracked Git file. Snacks Explorer and netrw are disabled so Neo-tree remains the only explorer path.
*   **Rich previews:** Yazi automatically selects a terminal graphics protocol or `ueberzugpp` desktop overlay when available. On headless, SSH, and terminals without graphics support, it falls back to `chafa` text rendering. The installer provides these dependencies, so capable machines get rich previews and low-resource machines retain readable previews without per-machine config changes.
*   **Neovim media:** Image files, Markdown image links, and common video files can render inside Neovim through `3rd/image.nvim` when the terminal supports richer graphics. Videos are previewed by extracting a representative frame and then rendering it through the same backend. If the backend is unavailable, Neovim falls back to `chafa` text rendering automatically. `MERO_IMAGE_BACKEND=chafa|kitty|sixel|ueberzug` can force a backend when you want to test a specific path.
*   **File operations:** Easily copy, move, delete, and manage files.
*   **On-demand Metadata:** Press `Shift+i` to toggle native file-size metadata next to files; toggle it again to return to the Git-status-only column. `Ctrl+i` remains Yazi's `Spot` shortcut because terminals encode it as `Tab`.
*   **Post-exit listing:** After `yazi` exits, the shell runs your normal `ls` alias in the resulting directory.
*   **Zoxide jumper:** Press `g`, then `z` inside Yazi to open its native zoxide directory picker. This changes Yazi's active directory directly and works in local terminals, tmux, and SSH sessions. Uppercase `Z` remains Yazi's native shortcut for the same picker; lowercase `z` opens Yazi's fzf file/directory jumper.
*   **Full border:** The official `full-border.yazi` plugin adds a rounded border around the complete file-manager layout. It is pinned in `yazi/package.toml` and installed automatically with the other Yazi packages.

## systemctl-tui (Systemd Manager)

`systemctl-tui` is a lightweight TUI for browsing systemd units and logs, and starting, stopping, or editing services and timers. Run:

```bash
systemctl-tui
```

The installer uses Arch's official package on Arch Linux and the official static release on Debian/Ubuntu for both x86_64 and ARM64.

## Herdr (Agent Multiplexer)

Herdr is installed from the official stable Linux release for x86_64 and ARM64. Its tracked configuration lives in `herdr/config.toml` and is linked to `~/.config/herdr/config.toml`.

Herdr and tmux share the Mero Terminal keymap below. All actions follow `Ctrl+Space`; terminal-emulator shortcuts remain separate. The installer also installs Herdr's Codex and Pi integrations when those harness directories exist, and writes the official global Herdr agent skill from `herdr --skill` (with the package installer as a compatibility fallback).

Herdr's generated hooks and extensions remain in the owning harness directories (`~/.codex` and `~/.pi`); they are app-managed runtime integration files, not secrets or repository configuration.

---

## Superfile (Lean File Manager)

Superfile is installed alongside Yazi and does not replace it. Use `sf` (alias for the official `spf` command) for a lean, fast, modern file-management TUI; keep Yazi for legacy machines, previews, and more complex filing automation. Superfile is installed from Arch's native `superfile` package or from its official Linux release archive on Debian/Ubuntu.

Superfile's tracked configuration lives in `superfile/config.toml` and `superfile/hotkeys.toml`; the installer symlinks them to `~/.config/superfile/`. Its navigation remains Vim-like, but file actions use deliberate `y`, `p`, `X`, `Delete`, and `Shift+Delete` bindings instead of ambiguous Ctrl shortcuts. `M` changes panel mode, `e` opens the selected file in Neovim, and `G` opens the current directory in Neovim. `Esc` or `q` saves the active directory and exits; `Esc` only cancels while a text prompt is open. `Q` exits without changing the shell directory. `sf` reads Superfile's native saved-directory state after exit, so it does not wrap the TUI or print an exit path. `spf` and `sf` select Superfile's portable ANSI image renderer in WezTerm because WezTerm does not yet support the Kitty Unicode-placeholder method used by Superfile. This avoids the broken placeholder preview and works without a GPU; use Yazi when you want its higher-fidelity native image preview. The app owns its keys while focused, so Bash Vim mode, tmux, and Hyprland bindings are not modified.

---

## WezTerm

The full installer sets up WezTerm automatically when run from a graphical session. Set `MERO_INSTALL_WEZTERM=0` to skip WezTerm package and desktop setup, or `MERO_INSTALL_WEZTERM=1` to install the package without an active display. The shared configuration lives in `wezterm/`.

### Features:
*   **Repo-managed config:** Both installers symlink `wezterm/` under `$XDG_CONFIG_HOME` and link the launcher and XFCE helper under `$XDG_DATA_HOME`.
*   **Desktop default:** In an active graphical session, the full installer sets WezTerm as the per-user terminal for XFCE and `xdg-terminal-exec` where a user preference has yet to be set. XFCE's standard `Ctrl+Alt+T` shortcut and panel launcher follow its preferred terminal. Existing terminal preferences and custom shortcuts are preserved.
*   **Channel-aware install path:** `MERO_WEZTERM_CHANNEL=auto|stable|nightly` controls how WezTerm is installed. On Arch, `auto` prefers `wezterm-nightly-bin` when `yay`/`paru` is available and falls back to the native package otherwise. Debian/Ubuntu still falls back to an official WezTerm release if needed.
*   **Pane shortcuts:** `Ctrl+Shift+/` splits horizontally and `Ctrl+Shift+-` splits vertically.
*   **Fast close confirm:** `Alt+w` arms a short close-confirm mode, and pressing `w` again closes the current tab without invoking WezTerm's slower built-in confirmation overlay.
*   **Lean tab locator:** WezTerm keeps its normal tab labels hidden and instead renders a compact bottom-right Roman numeral tracker. It only appears when there is more than one tab, highlights the active tab in cyan, and keeps the strip itself transparent so the numbers feel like a floating HUD element instead of a full tab bar.
*   **Slim scroll bar:** WezTerm also shows a very thin, faint cyan scrollbar on the right for long sessions, keeping the indicator subtle while still making deep scrollback easy to orient.
  Adjust `scroll_bar_width` at the top of `wezterm/wezterm.lua` when you need a wider hit area.
*   **Theme font:** WezTerm uses `CaskaydiaCove Nerd Font Mono` with the larger spacing profile already established in this setup.
*   **Mouse bypass:** WezTerm keeps `Shift` as the mouse-reporting bypass modifier, so terminal-side selection and paste can still be forced when terminal apps capture the mouse.
*   **Wheel tuning:** Plain mouse-wheel scroll in shell scrollback is intentionally slower, while `Ctrl + mouse wheel` is the fast-scroll path.
*   **Wayland renderer override:** On Hyprland/Wayland, WezTerm now defaults to `front_end = "OpenGL"` on this setup because it behaved better than the software fallback during artifact testing. Override with `MERO_WEZTERM_FRONTEND=OpenGL`, `WebGpu`, or `Software` if you want to test another renderer.
*   **XFCE/X11 layout:** The full installer enables borderless, maximized windows using a local marker at `${XDG_STATE_HOME:-$HOME/.local/state}/mero-terminal/wezterm-xfce-x11`. The window fills the work area, and restoring it returns it to a 100×28 grid. A Git pull or config-only setup does not create this marker. Hyprland/Wayland retains its borderless layout.
*   **XFCE/X11 window controls:** Alt+apostrophe makes the focused WezTerm window fullscreen. Alt+Shift+apostrophe steps down through near-full, medium, and compact sizes on the current monitor. The bindings recognize the apostrophe position on Brazilian ABNT2 keyboards and on US keyboards. The shrink shortcut uses Python GObject introspection and libwnck (`python3-gi` and `gir1.2-wnck-3.0` on Debian). After shrinking, hold Alt and right-drag near a corner to resize freely, or press Alt+F8 and use the arrow keys, then Enter.

---

## Croc (File Transfer)

Croc is a tool that allows any two computers to simply and securely transfer files and folders without port-forwarding or setting up a server.

### Features:
*   **Simple Sending:** Run `croc send <file>` to generate a random code.
*   **Simple Receiving:** On the receiving computer, run `croc <code>` to download the file.
*   **Secure & Fast:** Uses relay servers but encrypts end-to-end using PAKE (Password-Authenticated Key Exchange).

---

## AIChat

AIChat is now a default tracked tool in `mero_terminal`. On Arch it installs from the native `extra/aichat` package, and on Debian/Ubuntu the installer falls back to the latest official GitHub release binary.

### Features:
*   **Tracked config:** `aichat/config.yaml` is repo-managed and linked into `~/.config/aichat/config.yaml`.
*   **Tracked roles:** The default `coder` and `suzy-brain` role prompts are tracked under `aichat/roles/` and linked into `~/.config/aichat/roles/`.
*   **OpenRouter default:** The default model is `openrouter:openrouter/free`. This keeps the HUD portable while still letting OpenRouter pick a free routed model for the prompt.
*   **Secret isolation:** The OpenRouter API key is kept outside the repo in `/opt/mero_terminal/aichat.env`, and Bash sources that file at shell startup so AIChat can load it without ever placing the key in git.
*   **Vi-first UX:** AIChat starts with `vi` keybindings and uses the tracked `coder` role as the REPL prelude.
*   **PDF loading:** `pdftotext` is configured as the default PDF document loader for `.file` / `-f`.

### First-time secret setup:

```bash
sudoedit /opt/mero_terminal/aichat.env
```

Set:

```bash
OPENROUTER_API_KEY="your-real-openrouter-api-key"
```

Useful commands:

```bash
aichat
aichat -r coder
aichat -r suzy-brain
aichat --serve
aichat --list-roles
```

---

## Fabric

Fabric is now a default tracked tool in `mero_terminal`.

### Features:
*   **Arch path:** On Arch, the installer prefers the AUR binary package `fabric-ai-bin`.
*   **Debian/Ubuntu fallback:** On Debian/Ubuntu, the installer falls back to the latest official Fabric binary release.
*   **Unified command:** `mero_terminal` ensures `fabric` works even when the package exposes the binary as `fabric-ai`.

---

## RTK (Rust Token Killer)

RTK is a standalone, blazing-fast Rust CLI proxy that filters and condenses terminal and command outputs (such as `git`, `cargo`, `npm`, `pytest`, `ls`, and `docker`) before they reach LLM context windows.

### Features:
*   **Standalone Binary:** Installed to `/usr/local/bin/rtk` and `$HOME/.local/bin/rtk`, independent of any agent harness.
*   **Compact Output Commands:**
    - `rtk ls`: Token-optimized directory listings.
    - `rtk git status` / `rtk git diff`: Ultra-condensed Git outputs.
    - `rtk test`: Runs tests and prints failures only.
    - `rtk err <cmd>`: Executes commands filtering only errors and warnings.
    - `rtk gain`: Displays historical token savings metrics.

---

## Antigravity (Google Antigravity Agent Configuration)

Antigravity (AGY) global configurations are tracked in this repository under `antigravity/` and symlinked into `~/.gemini/config/`. This allows agent rules, MCP server definitions, custom skills, plugins, and hooks to persist seamlessly across machines.

The installer also uses Google's official `agy` CLI installer when the host supports its architecture. On older x86_64 CPUs without `pclmulqdq`, the upstream binary is skipped and recorded in `~/failed-installations.txt` instead of being executed and failing with `Illegal instruction`; the tracked Antigravity configuration and MCP launchers still install.

### Features:
*   **Tracked Configs:** `antigravity/config.json`, `antigravity/mcp_config.json`, and `antigravity/hooks.json` are linked to `~/.gemini/config/`.
*   **MaltOS RTK Hook:** The Antigravity plugin uses the MaltOS command hook when its system dependencies are installed. On other hosts, it allows commands to proceed normally.
*   **MCP Servers:** Preconfigured global integrations for **Serena** (semantic code intelligence) and **Morph** (fast apply & WarpGrep).
*   **Toggleable Plugins:** Bundled plugins for **Headroom** (delicate context compression proxy), **Ponytail** (lazy senior dev mode), and **Caveman** (terse communication mode), managed directly in `config.json`.
*   **Custom Skills:** Integrated skills for **Browser Harness** (direct CDP browser automation), Serena, and Morph.
*   **Custom Registries:** `antigravity/skills.json` and `antigravity/plugins.json` allow declaring explicit search paths and inheritance for skills and plugins.
*   **Global Rules:** `antigravity/rules/AGENTS.md` is linked to `~/.gemini/config/rules/` to enforce unified guidelines across all projects and sessions.
*   **Privacy & Local Isolation:** Runtime state, session transcripts, and token stores in `~/.gemini/antigravity-cli/` remain local to the machine and are never tracked in Git.


---

## LazyDocker

LazyDocker is now included by default in `mero_terminal` when the installer can fetch it.

### Features:
*   **Default install:** The installer downloads the latest official release on Arch, Debian, and Ubuntu when `lazydocker` is not already present.
*   **Selection-friendly launcher:** Use `lazydocker-select` when you want to mouse-select/copy text from the terminal while using LazyDocker.
*   **Mouse capture off:** The selection launcher enables `gui.mouseEvents: true` in a temporary config so your terminal emulator can keep normal selection behavior.
*   **Opt-in launcher:** `lazydocker-select` is separate from the normal `lazydocker` command, so menus and log scrolling stay normal unless you explicitly switch into the copy-friendly mode.

---

## Mise-en-place (Environment Manager)

Mise (formerly `rtx`) is a blazing-fast polyglot tool version manager (like `asdf`) and environment variable manager. It is installed automatically and hooked into Bash.

### Features:
*   **Drop-in Replacement:** Replaces `asdf`, `nvm`, `pyenv`, and more in a single tool.
*   **Fast:** Written in Rust, it activates environments significantly faster than traditional shell scripts.
*   **Auto-Activation:** When you enter a directory with a `.mise.toml` or `.tool-versions` file, `mise` automatically activates the required tool versions.

---

## FZF (Fuzzy Finder)

FZF is deeply integrated into this terminal setup, utilizing `ripgrep` for blazing-fast searches that respect `.gitignore` files, and `bat`/`eza` for live syntax and directory previews.

### Shortcuts:
*   **`CTRL-T`**: Search for files in the current directory tree with a live syntax-highlighted preview. Pressing Enter pastes the file path into your command line.
*   **`ALT-C`**: Search for directories with a live tree-view preview. Pressing Enter instantly `cd`s into that directory.
*   **`**<TAB>`**: Fuzzy auto-completion for any command. Type `cd **` or `vim **` and press `<TAB>` to open the fuzzy finder for paths.

---

## Scheme And Clojure Snippets

Blink completion automatically loads the tracked `nvim/snippets/scheme.json` and `nvim/snippets/clojure.json` through the existing Neovim config symlink. No language server, interpreter, or extra completion plugin is installed. Scheme (`.scm`) and Clojure (`.clj`, `.cljs`, `.cljc`) buffers receive their own snippets independently; use `:set filetype?` to inspect detection, or `:set filetype=scheme` / `:set filetype=clojure` for unnamed buffers.

Type a trigger, select its snippet with `Ctrl+n` or Down, and press Enter. Tab / Shift+Tab move through placeholders. Scheme triggers include `def`, `define`, `lambda`, `let`, `cond`, and `if`; Clojure includes `defn`, `def`, `fn`, `let`, `ns`, `thread`, and `threadlast`. Restart Neovim after adding snippet files. These files are portable defaults for future installations.

OpenCode remains available with `<leader>oa` (Space, then `o`, then `a`) or `:Opencode`.

OpenCode's non-secret defaults live in `opencode/opencode.json`, symlinked to `~/.config/opencode/opencode.json`; its Neovim agent pane uses a separate dark background without changing the editor theme. Credentials remain machine-local in `~/.local/share/opencode/auth.json` (mode `600`), never in this repository or an `.env` file. On each machine, launch `opencode`, run `/connect`, and choose OpenRouter to enter an API key or OpenAI → ChatGPT Plus/Pro for browser authentication. Use `/models` to choose a model afterwards. Authentication and free-model availability are provider-controlled; credentials are not copied by the installer. Existing Morph integration settings are preserved.

## Tmux

Tmux is configured for a robust multiplexing experience with plugins managed by TPM.

### Features:
*   **Prefix:** Set to `CTRL+Space` for better ergonomics.
*   **Splits:** Use `prefix + /` for vertical splits and `prefix + -` for horizontal splits.
*   **Theme:** [Rose Pine Moon](https://github.com/rose-pine/tmux), installed through TPM with True Color support. Theme settings live in the tracked `tmux.conf`, symlinked to `~/.tmux.conf`; upstream plugin checkouts are generated, not repository configuration. Existing Dracula checkouts are backed up automatically before migration. No terminal colors, fonts, or WezTerm bindings are changed.
*   **Navigation:** Seamless `vim-tmux-navigator` integration (use `CTRL+h/j/k/l` to move between Vim splits and Tmux panes).
*   **Index & Mouse:** Windows and panes start at index `1`. Full mouse support enabled.
*   **Yanking:** `tmux-yank` is set up with vi-mode keybindings, and tmux is configured to push copies into the host clipboard through `wl-copy`, `xclip`, or `xsel` when available. Neovim is also configured with `clipboard=unnamedplus`, so yanks inside Neovim sessions running under tmux follow the same system clipboard path by default.
*   **Auto-Save & Restore:** Uses `tmux-resurrect` and `tmux-continuum` to continuously auto-save your environment every 15 minutes and automatically restore it on startup.
*   **Plugins:** TPM is installed automatically, and the repo installer now installs the declared tmux plugins for you as part of setup.

### Shared Tmux / Herdr Bindings

The solid Moon status bar retains Rosé Pine's native layout, Nerd Font icons, and separators. It shows the session, active window and window list, plus user, short hostname, and active directory. Host identity and directory context stay visible while working inside Neovim; Git, language, and clock details remain in the prompt rather than being repeated. All single-cell pane dividers use the same subtle Moon gray, with no bright active-pane accent. These settings are repo-owned and apply to new installations automatically; no additional plugin or custom status script is required.

Press `Ctrl+Space`, release it, then press the action below. Tmux windows correspond to Herdr tabs; tmux sessions correspond to Herdr workspaces.

| Action | Key after prefix |
| --- | --- |
| Detach | `d` |
| New tab / window | `Shift+t` |
| New workspace / session | `Shift+w` |
| Rename workspace / session | `.` |
| Rename tab / window | `,` |
| Vertical split (left/right) | `/` |
| Horizontal split (top/bottom) | `-` |
| Previous / next tab | `Shift+p` / `Shift+n` |
| Focus pane | `Shift+Left/Down/Up/Right` |

Reload tmux with `tmux source-file ~/.tmux.conf`. TPM also supports `prefix + I` to install plugins and `prefix + U` to update them. The installer handles installation automatically on both Arch and Debian/Ubuntu, including headless machines. Herdr's bindings are unchanged; tmux's obsolete direct `Ctrl+Alt+Shift` layer is removed on reload.

---

## Fastfetch (Dynamic Responsive System Info)

Fastfetch is configured with an intelligent auto-responsive wrapper that scales its layout and OS logo based on your terminal window width, preventing line wrapping or distorted logos on mobile/phone screens.

### Modes & Subcommands:
*   **Auto-Responsive (Default `fastfetch`):**
    - **Mobile / Narrow (`< 62 cols`):** Uses the `tiny` configuration (small logo placed cleanly at the top, essential metrics, zero text wrapping).
    - **Split-Pane / Half-Screen (`62..104 cols`):** Uses the compact configuration with bounded CPU/GPU values and no package-manager probes.
    - **Full Terminal (`>= 105 cols`):** Uses the clean desktop hardware layout. On `mero-machine`, ArchMerOS branding is always enforced instead of auto-detecting EndeavourOS.
*   **`fastfetch complete` (or `fastfetch full` / `fastfetch -f`):** Displays the full, unconstrained spec sheet with complete details regardless of window size.
*   **`fastfetch compact`:** Explicitly forces the compact side-by-side layout.
*   **`fastfetch tiny`:** Explicitly forces the vertical mobile layout.

On XFCE/X11, Fastfetch briefly waits for a new WezTerm window to finish maximizing if Bash starts at the restored width. The layout then follows the available terminal columns. Automatic startup layouts omit package counts, themes, icons, cursor details, terminal version strings, and secondary disks. Ubuntu and Debian use native branding. The workstation compact and tiny presets use ArchMerOS branding.

---

## ⚠️ Prerequisites (Read First)

### Setting a Sudo Password (Cloud/VPS Users)

If you are running this on a fresh Cloud VM (AWS, Oracle, DigitalOcean, etc.) where you logged in via SSH keys, **you might not have a password set**. The installation script requires `sudo` privileges to install packages.

1.  **Test if you need a password:**
    Run `sudo ls`. If it lists files without asking for a password, you can skip this step.

2.  **If it asks for a password (and you don't have one):**
    Run this command to define a password for your **current** user:

    ```bash
    sudo passwd $(whoami)
    ```

3.  **If you are `root` and want to create a NEW user:**
    (Only do this if you are logged in strictly as `root` and want a separate standard user)

    ```bash
    # Replace 'username' with your desired name
    useradd -m -s /bin/bash username
    passwd username
    usermod -aG sudo username
    su - username
    ```

---

## Installation

1.  **Clone the repository:**

    ```bash
    git clone https://github.com/zacmero/mero_terminal.git ~/mero_terminal
    ```

2.  **Run the installation script:**

    ```bash
    cd ~/mero_terminal
    chmod +x install.sh
    ./install.sh
    ```

    Set `MERO_INSTALL_WEZTERM=0` to skip WezTerm package and desktop setup on this run.

    To force a specific WezTerm channel during install:

    ```bash
    MERO_WEZTERM_CHANNEL=nightly ./install.sh
    ```

    Valid values are:
    - `auto`
    - `stable`
    - `nightly`

### Migrating from the old `~/dotfiles` layout

If a VM still uses the previous `~/dotfiles` repo layout, you do **not** need to manually delete old symlinks first.

```bash
git clone https://github.com/zacmero/mero_terminal.git ~/mero_terminal
cd ~/mero_terminal
./install.sh
```

The installer now detects existing managed files and directories, backs them up to `~/mero_terminal_backup`, and relinks them to the current repo automatically.

### What the script does:
*   **Detects Environment:** Checks if you are on Arch, Debian/Ubuntu, and whether the chip is Intel/AMD (x64) or ARM.
*   **Installs Dependencies:** Automates the installation of `curl`, `git`, build tools, and related packages using the correct package manager for the host (`pacman` on Arch, `apt` on Debian/Ubuntu). The installer only refreshes package databases before installs; it does not run a full system upgrade.
*   **Installs Tools:** Sets up WezTerm when selected at startup, plus Oh My Posh, Zoxide, Atuin (history), Herdr (agent multiplexer and integrations), Eza, Neovim, LazyGit, Yazi, Superfile, Chafa, Ueberzugpp (conditionally if GUI is detected), AIChat, Fabric, and the Antigravity CLI/runtime tools. Re-running the installer refreshes the important CLI tools instead of only filling in missing ones.
*   **Configures Environment:** Sets up useful aliases (like replacing `ls` with `eza`, `cat` with `bat`, and `rm` with `trash-cli`) to improve your workflow.
*   **Backups & Symlinks:** Automatically backs up and relinks managed shell files and config directories, including `.bashrc`, `.profile`, `.tmux.conf`, `~/.config/nvim`, `~/.config/yazi`, `~/.config/herdr`, the tracked Superfile files under `~/.config/superfile`, `~/.config/lazygit`, `~/.config/oh-my-posh`, `~/.config/starship.toml`, `~/.config/atuin/config.toml`, the tracked AIChat files under `~/.config/aichat`, and the Antigravity configuration files under `~/.gemini/config`. When WezTerm is enabled, it also manages `~/.config/wezterm`.
*   **Plugin bootstrap:** After linking the tracked configs, the installer runs `Lazy! restore` for Neovim so new machines install the pinned plugin versions from `nvim/lazy-lock.json`, then loads `nvim-treesitter` and installs the tracked Treesitter parsers (`vim` and `vimdoc`) so the Vimscript highlighter stays valid. It also runs `ya pkg install` for Yazi so Git status, the rounded full border, and the Catppuccin Mocha flavor are present from the first install; video preview is native in current Yazi. The installer also bootstraps the lightweight `merodoc-preview` helper so the `:MeroDoc` workflow can render Word docs on demand without adding a heavy Neovim plugin stack.
*   **Repo Path Awareness:** Uses the directory containing `install.sh` as the source of truth, so the script can migrate configs correctly even if the repo was moved from the old `~/dotfiles` path.

The installer is intentionally unattended. Run `sudo -v` once before starting when using a normal user account; the script checks for a cached sudo session and exits with instructions instead of opening a password prompt halfway through setup.

### Yazi navigation

Yazi uses the same Catppuccin Mocha palette as Superfile. Launch it with `yazi`
or `y`; leaving with `Ctrl+C` returns Bash in the directory where Yazi was
closed. The tracked Bash function is required because a child process cannot
directly change its parent shell's working directory.

### Install or update Atuin

Both setup scripts install Atuin from the official v18.25.1 release into
`~/.atuin/bin` and link it from `~/.local/bin`. The updater installs at least
Atuin 18.26.0 and keeps newer managed clients to protect their local databases.
Atuin 18.26.0 adds native Antigravity CLI (`agy`) session import.
On Arch, Debian, and Ubuntu (x86_64 and ARM64), run this from the repository to
install or update Atuin on its own:

```bash
bash install.sh --update-atuin
hash -r
command -v atuin
atuin --version
```

Run it as your regular user. It uses the same installer as both setup scripts
and works even when a system package is already installed or a system upgrade
is blocked. If your shell still finds `/usr/bin/atuin`, put `~/.local/bin`
ahead of `/usr/bin` on `PATH` and open a new shell.

### Atuin Threads

Threads captures new conversations from supported agents and can sync them
through your existing Atuin account. On an existing Mero Terminal host, update
the checkout and run these commands as the user who runs the agents. The
configuration-only installer works over SSH and keeps an existing local Atuin
config if it belongs to another checkout or contains machine-specific settings.

```bash
git pull --ff-only
bash install.sh --update-atuin
bash install_lite.sh --configs-only
hash -r
atuin info
atuin config check
atuin config get --resolved threads.enabled
atuin config get --resolved threads.capture_tools
atuin doctor
atuin status
```

Atuin 18.25 defaults to `~/.atuin/config.toml` on fresh installs and can
continue using an existing `~/.config/atuin/config.toml`. The configuration
link follows Atuin's path selection, including `ATUIN_CONFIG_DIR` and `ATUIN_HOME`.

If the installer keeps a local config, use the path shown by `atuin info` and
merge `[threads]` and `[security]` from `atuin/config.toml` into the existing
tables. Preserve the sync address, data paths, account, encryption key, and
local filters. The old `[sync].records` setting can be removed on 18.25.1,
which uses record sync. The expected settings are `threads.enabled = true`
and `threads.capture_tools = true`. Use `atuin daemon restart` and check
`atuin daemon status` after changing policy or upgrading the client. For
a systemd-managed daemon, restart its existing user service instead. Start
the daemon with the same `CODEX_HOME`, `PI_CODING_AGENT_DIR`, XDG directories,
and other agent path overrides that your sessions use.

The default keeps conversation text, tool arguments and results, and diffs
that supported agents record. Atuin filters sensitive data and limits captured
tool details. In 18.25.1, a patch with more than 64 KiB of hunk text retains
file metadata and drops the hunks. Built-in `secrets_filter` and `[security]`
patterns redact recognized values in conversation text and tool details.
Sensitive files include AIChat's environment files and `codex-secrets.toml`.
Review your `history_filter`, `cwd_filter`, `[output].command_filter`, and
`[security]` rules together. Leading-space history exclusions cover commands.
A matching Threads `cwd_filter` restricts detail while conversation text remains. An
unrecognized value pasted into a conversation may still sync. Policy changes
apply to subsequent capture and import. Existing Threads records retain the
content they already stored. Reimporting a recorded message skips it, so
earlier messages captured with tool details disabled keep that limited detail.
[Atuin filtering documentation](https://docs.atuin.sh/18.25/guide/excluding-commands/)

#### Migrate an archive

Run `mero-threads-inventory` on each source host to count candidate files
before importing. SQLite entries are database files. Keep the native
archives until samples are recoverable elsewhere.
Gemini CLI needs separate preservation while native Atuin support is pending.
The [Gemini CLI archive](#find-migrated-gemini-cli-sessions)
documents the sessions already migrated to Pi and synced. Run
`mero-threads-inventory --help` for custom roots and
the optional private local backup. Inventory and backup run offline. To
preserve the additional Antigravity full transcripts, pass
`--include-antigravity-full` alongside `--backup` and keep the archive private.
[Atuin 18.26.0 release notes](https://github.com/atuinsh/atuin/releases/tag/v18.26.0)

Test your policy with synthetic secrets in a disposable profile before
importing old conversations. Starting or continuing a supported native
session captures it automatically, including earlier messages in a continued
session. An explicit import covers the rest of the local archive. Import can
feed automatic daemon sync, so review the archive before running it on a
profile connected to your account.

```bash
harness=codex
log=$(mktemp "${TMPDIR:-/tmp}/atuin-import-$harness.XXXXXX")
atuin threads import --harness "$harness" --style ndjson >"$log"
tail -n 1 "$log"
```

Repeat with `pi`, `claude-code`, `opencode`, `omp`, or `antigravity` as applicable on each
source host with distinct archives. Check the command's exit status and the
final `summary` event. A `failed` count above zero indicates a partial import,
even if Atuin exits successfully. After checking the summary, run `time atuin sync`.
Record the import summary, message counts, data directory growth, and sync
duration. A repeat import skips messages
already captured. `atuin threads import` scans all default supported stores,
including active and archived Codex rollouts. Amp needs its authenticated CLI
and an explicit `--harness amp`. Deleted transcripts and unsupported remote
agent sessions require their original backups or exports. Atuin's published
docs give no numeric hosted archive quota or fixed retention for Threads.
Watch the first sync for service errors before moving to the next batch.
[Atuin Threads documentation](https://docs.atuin.sh/18.25/ai/threads/)

#### Import Antigravity CLI sessions

Update to Atuin 18.26.0 or newer on each machine with local `agy` sessions.
Restart the daemon with the same service or launch environment it normally uses.
For a daemon started by Atuin, run the following commands on the session host.

```bash
rtk bash install.sh --update-atuin
hash -r
rtk atuin daemon restart
rtk atuin threads import --harness antigravity --style json
```

Check that the import reports `failed: 0`, then run `rtk atuin sync`.
Open `rtk atuin resume 'agent:antigravity '` and type a project name or words
from the conversation. Repeat the import on each source host to capture its
local sessions.

#### Find and continue sessions

**Run `rtk atuin resume`** and type a project name or words from the
conversation. Inside Pi, choose `/resume`, press **Tab** for **All**, then
type your search and press **Enter**.

In the Atuin picker, press Ctrl+T until the desired agent is selected, then
press Space and type your search. The picker matches a prefix on the last
unfinished word. Use Ctrl+O to inspect the selected thread, Enter to open the
resume chooser, and Esc to leave. At the Bash prompt, Ctrl+T still opens FZF.

To start with a specific agent, include the space after the filter so you
can type your search right away.

```bash
atuin resume 'agent:codex '
atuin resume 'agent:pi '
atuin resume 'agent:opencode '
atuin resume --filter-mode workspace 'agent:codex '
```

Use the CLI when you want a bounded text search or already know the thread ID.

```bash
atuin sync
atuin threads search --harness codex --limit 10 'search words'
thread_id='paste-thread-id-here'
atuin threads show "$thread_id"
atuin resume "$thread_id"
atuin resume --fork "$thread_id"
atuin resume --in pi "$thread_id"
atuin threads tail --style ndjson
```

Set `thread_id` to the ID from `search`. On the destination
host, enter the intended repo checkout before resuming and confirm the original
path or local checkout it resolves to. Atuin prefers the original path if it
exists, can match a differently located checkout by repo directory name, and
can fall back to the current directory. Keep project files, dependencies, and
credentials available through their usual setup. Use `--fork` to continue
independently and `--branch` to choose among diverged hosts. Cross-agent
continuation reconstructs a new native session using the stored messages and
supported tool mappings. The destination agent determines which tool details
it can reconstruct. `--print` can restore files while printing the launch command.
`atuin threads show "$thread_id" | less` shows the conversation and captured
unified diffs. For shell command history, press Ctrl+R in Bash or run
`atuin history list`.

To verify a second host, sync and inspect representative oldest and newest
sessions from the import. Resume a harmless session in the local checkout,
continue it, and verify the new turn on the source host. Keep `tail` open
while syncing to observe new messages. Latency depends on sync frequency and
`[daemon].sync_frequency` controls daemon scheduling.
[Atuin cross-machine resume guide](https://atuin.sh/guides/resume-agent-sessions/)

#### Find migrated Gemini CLI sessions

The Gemini CLI migration on the archive host synced **173 transcript versions
from 164 sessions** to Atuin Cloud as Pi sessions. Titles start with
`[Gemini CLI]` and include the saved project labels.

```bash
rtk atuin resume ElizaOS
rtk atuin threads search --harness pi --limit 0 'Gemini CLI'
rtk atuin threads search --harness pi --limit 0 ElizaOS
```

The first command opens the picker for Eliza. Use **Ctrl+O** inside the
picker to read a thread or **Enter** to open the resume chooser. The search
commands list matching thread IDs. Use `rtk atuin threads show "$thread_id"`
to read one or `rtk atuin resume "$thread_id"` to continue it.

In Pi, enter `/resume` and press **Tab** to search all local sessions.
Type `Gemini CLI`, `ElizaOS`, `Mero Protocol`, or `Suzy Mero Steele`.
On a second host with Pi installed and the same Atuin account, run
`rtk atuin sync` and open the Atuin picker to recover the thread into Pi.

Eliza originally lived at `~/workspace2/eliza`. It has 26 transcript
versions, including two from a legacy folder named by its hash. The ElizaOS
project label in the title distinguishes those versions from sessions that
mention ElizaOS in the conversation. Other archived projects include Suzy Mero
Steele, Mero Protocol, Stock Bubble, Content Factory Stack, Veritas Trader,
Diespar Trader, Mero Terminal, Mero Vault, Mero 2nd Brain, Dotfiles, and
Obsidian Migration. The archive index also lists the home and workspace
folders and five legacy folders with unresolved project names.

##### Gemini CLI originals and local index

On the archive host, open
`~/.local/share/gemini-cli-archive/snapshot/index.md` for the project indexes,
Markdown transcripts, Pi JSONL files, and the map from Atuin IDs to original
Gemini IDs. Atuin keeps the original event timestamps. In 11 transcript
versions, events extend beyond the original session header dates, so Atuin
displays the bounds of those events. The local index links to the original
date ranges.

The source sessions are still in `~/.gemini/tmp/<project>/chats/`. To back up
the originals, copy the entire
`~/.local/share/gemini-cli-archive/snapshot/raw/` folder. It contains the raw
transcripts, checkpoints, saved tool outputs, images, project mappings,
source paths, and checksums. Run `rtk sha256sum -c SHA256SUMS` from inside the
copied `raw` folder to verify it. Use the raw archive for tool payloads and
attachments beyond Atuin's capture limits.

#### Enable MCP for one invocation

```bash
codex -c 'mcp_servers.atuin.enabled=true'
pi -e "$HOME/.config/mero/pi-atuin-mcp.mjs"
```

These launch options expose read-only Threads access. Keep a persistent
`atuin` server entry out of Pi's config so ordinary sessions leave it off
and the opt-in extension can register its own settings. Native Pi exposes
the tools through codemode. Mero Pi's MCP adapter uses its existing proxy.
Use bounded search results and read the specific thread you need. Text
returned by MCP can enter requests to the configured model provider even with
encrypted Atuin sync. Regular capture, sync and the `atuin threads` CLI work
independently of MCP. [Atuin MCP documentation](https://docs.atuin.sh/18.25/ai/mcp/)

### Shell hook maintenance

Atuin command capture depends on `bash-preexec.sh` owning the Bash `DEBUG` trap after prompt integrations have finished editing `PROMPT_COMMAND`. Keep `bash-preexec.sh` and `atuin init bash` at the end of `bashrc`, after tools such as Oh My Posh, zoxide, and mise. The tracked `bash-preexec.sh` is intentionally patched to tolerate prompt integrations that use array-style `PROMPT_COMMAND`; do not replace it with a pristine upstream copy without preserving that compatibility.

---

## Post-Installation

1.  **Restart your terminal** or load the changes immediately:
    ```bash
    source ~/.bashrc
    ```

2.  **Authenticate with GitHub CLI:**
    Run the following command to log in to GitHub CLI for easier repository manipulation:
    ```bash
    gh auth login
    ```

3.  **Install a Nerd Font:**
    For icons to appear correctly in the prompt (`oh-my-posh`) and file listing (`eza`), you must install a **Nerd Font** on your host machine (the computer you are viewing the terminal from, e.g., Windows, macOS). The `install.sh` script automatically downloads **Cascadia Code Nerd Font** on Linux systems, but you should install the matching font on your local client as well.
    
    *   **Recommended:** [Cascadia Code Nerd Font](https://www.nerdfonts.com/font-downloads)
    *   **VS Code / Terminal Users:** Remember to configure your terminal emulator to use the downloaded font.

---

## Updating

To update your dotfiles on any machine to the latest version from the repository:

```bash
cd ~/mero_terminal
git pull origin master
./install.sh
```

The installer uses Neovim nightly so the tracked `nvim-treesitter` stack remains compatible with Neovim 0.12+.

Commands prefixed with a leading space are intentionally excluded from shell history, and the tracked Atuin config also filters those commands so they are not recorded there either.

## Plugin Workflow

Neovim plugin changes are only persistent when they land in the repo. Use this rule:

*   **Edit the repo** when you add a new plugin, change plugin options, or want behavior to survive on other machines.
*   **Use Lazy locally** when you only want to install the already-tracked plugin versions or refresh the local plugin cache.
*   **Commit `nvim/lazy-lock.json`** when the repo already contains the plugin spec and you want to pin the resolved version for all machines.

## IDE Navigation

Inside the tracked LazyVim setup:

*   **Open IDE mode:** `ide` or `nvide` in a folder. This calls the tracked `:MeroIde` command and skips the dashboard for project launches. Plain `nvim` still keeps the normal LazyVim dashboard.
*   **Web IDE mode:** `ide -web` keeps the same Mero IDE layout, but also starts a local live-preview server on the target folder without trying to guess the project type. It prefers an app's own `dev` script when present, otherwise falls back to `live-server` if installed, and finally to a simple `python3 -m http.server` preview. It prints a readiness line plus the log file path at `~/.cache/mero_terminal/web-preview.log` so you can confirm it started cleanly.
*   **Toggle Neo-tree:** `<leader>e`
*   **Reopen the left explorer for the current folder:** `<leader>fi` or `<leader>ii`
*   **Open OpenCode agent:** `<leader>oa`
*   **Preview the selected file:** Neo-tree preview is manual in IDE mode. Use `P` to toggle preview and `Ctrl-f`/`Ctrl-b` to scroll it.
*   **Move between left explorer, center file, and right agent split:** `Ctrl+h`, `Ctrl+j`, `Ctrl+k`, `Ctrl+l`

The same `Ctrl+h/j/k/l` navigation also works when the right-side agent window is in terminal mode.

## Neovim Save Flow

The tracked Neovim setup now includes:

*   **`Ctrl+S`**: Save the current file. If the buffer has no path yet, it falls back to the Save As flow.
*   **`Ctrl+Shift+S`**: Opens a picker-backed Save As flow. First you pick a file or directory, then you get a path prompt with completion for the final target.

These mappings are tuned for terminal Neovim usage in `wezterm`. The shell config also disables XON/XOFF flow control so `Ctrl+S` reaches Neovim instead of freezing the terminal.

## Visual Web Work

The tracked Neovim setup now includes a small front-end and visual-work layer for when you need to inspect or build UI-heavy code without falling back to VS Code:

*   **Colorizer:** Hex/RGB/HSL values are highlighted inline in CSS, HTML, JS/TS, React, Vue, Svelte, and Astro buffers.
*   **Color picker:** `ccc.nvim` provides a floating color picker and converters for hex, RGB, and HSL.
*   **Auto tags:** HTML-like buffers auto-close and auto-rename paired tags.
*   **Markdown and LaTeX rendering:** `render-markdown.nvim` renders Markdown tables, checklists, common syntax, and LaTeX math blocks in a cleaner, terminal-friendly view. The installer pins the `latex` Treesitter parser and installs `pylatexenc` for formula conversion. `obsidian.nvim` keeps `ui.enable = false` so its conceal extmarks do not collide with `render-markdown.nvim` overlays.
*   **Web LSPs:** LazyVim uses `cssls`, `html`, `tailwindcss`, `emmet_language_server`, and `ts_ls`. The full installer supplies Node.js and npm if either is missing so Mason can install the servers. The lite installer skips both runtimes. With Node.js available, servers already on `PATH` can also run without npm.

Useful keys:

*   `<leader>cp`: open the color picker
*   `<leader>ch`: toggle live color highlighting
*   `<leader>cc`: convert the current color under the cursor

## Neovim IDE Flow

- `ide`: open Neovim on the current directory with Neo-tree on the left
- `nvide`: alias for `ide`
- `<leader>e`: toggle Neo-tree on the current working directory
- `<leader>ge`: open Neo-tree Git status source
- `<leader>fi`: reopen the current working directory in the left explorer
- `<leader>oa`: open the `opencode.nvim` UI

## Yazi Git Status

- official plugin: `git.yazi`
- package lock: `yazi/package.toml`
- config files: `yazi/init.lua` and `yazi/yazi.toml`

## Git Workflow

- `<leader>ge`: open Neo-tree Git status source
- `<leader>gn`: open Neogit in a split, similar to a source-control panel
- `<leader>gd`: open Diffview for repository diff review
- `<leader>gD`: close Diffview

## Git Visuals

- Neo-tree file rows show explicit Git state symbols
- Neo-tree folder rows do not behave like VS Code's richer mixed-state aggregate badges; use `<leader>ge` when you want the fuller repo change view
- editor buffers now use stronger `gitsigns.nvim` markers with signcolumn + number highlights for faster change scanning

## Minimap

- the IDE now has a right-side minimap powered by `mini.map`
- it highlights Git changes, diagnostics, and current search matches
- it opens automatically for normal editing buffers
- it stays out of Neo-tree, Trouble, terminals, and other utility panes

Commands:

- `<leader>mm`: toggle the minimap
- `<leader>mM`: close the minimap
- `<leader>mf`: focus the minimap for quick navigation

If you want it off in the current session:

- press `<leader>mm` to toggle it off
- or `<leader>mM` to force-close it

Minimap interaction note:

- `mini.map` does not support mouse-dragging the scrollbar by design
- use `<leader>mf` to focus the minimap instead
- while focused, move to the area you want, then:
- `<CR>` accepts the new position
- `<Esc>` returns to the original position
- `<leader>gh`: open file history in Diffview
- `<leader>gg`: LazyGit remains available from LazyVim when `lazygit` is installed
