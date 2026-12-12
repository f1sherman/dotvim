# Brian's vim config

## Installation

Install `fzf` 0.63 or later and `ripgrep` with your package manager.
The Vim plugins use the `fzf` binary on `PATH`. Do not use the plugin's
binary download prompt. Update `fzf` with your package manager instead.

```shell
git clone git@github.com:f1sherman/dotvim.git ~/.vim
ln -s ~/.vim/vimrc ~/.vimrc
mkdir -p ~/.vimtmp ~/.local/share/nvim/sessions
```

Start `vim` or `nvim -u ~/.vim/vimrc`. On first use, the editor downloads
vim-plug and installs the plugins at the commits in `vimrc`.

## Clipboard in Herdr

Neovim sends copies from the `+` and `*` registers to the local clipboard
through OSC 52. Herdr does not answer OSC 52 clipboard read requests.
Register previews and register paste use the last value copied to each
register in the current Neovim session. They do not read the system clipboard.
Use the terminal paste command to insert new text from the system clipboard.
Nested tmux keeps its automatic clipboard provider.

Run `bash tests/clipboard-provider.sh` to check clipboard writes, register
reads, and nested tmux provider selection.

## Update

```shell
git -C ~/.vim pull origin main
```

Run `:PlugUpdate` in the editor to apply the new plugin pins. Restart the
editor. Vim and Neovim share their plugin directory, but each editor loads
its own colorscheme. Run `:PlugUpdate` in both if you use both editors.
If your shell still adds `~/.fzf/bin` to `PATH`, remove that entry so the
editor uses the package-managed `fzf`.

To add a plugin, copy a `Plug` line in `vimrc`. Set its GitHub repository,
full commit SHA, and upstream branch. The comment at the end of the line
tells Renovate which branch to follow. Run `:PlugInstall` to test the pin.

## Dependency reviews

Give the existing `renovate-f1sherman` GitHub app access to `dotvim` through
**Only select repositories**, not account-wide access. Add these repository
Actions secrets from that app:

- `RENOVATE_APP_ID`: the app ID.
- `RENOVATE_APP_PRIVATE_KEY`: the app's private key.

The `Renovate` workflow runs hourly or manually from `main`. Its app token
is scoped to `dotvim`. The action and Renovate container image are pinned;
Renovate manages updates to both. Do not enable the public Renovate app.

Keep **Allow GitHub Actions to create and approve pull requests** enabled
for the repository. The `Dependency review` workflow reviews pull requests
from `renovate-f1sherman[bot]` and checks them again daily.

The workflow approves and tries to merge a single Vim pin update only when
its upstream diff modifies existing top-level Markdown docs and no other
files. GitHub still enforces the branch rules. Code changes, workflow
updates, and unresolved comparisons need human review.

External releases wait seven days. For Vim pins that track a Git branch,
Renovate can open the pull request immediately, but the workflow waits
seven days from the upstream commit date before approving it. Repositories
under `f1sherman` have no cooldown. GitHub security alerts that Renovate can
identify open without a cooldown and need human review. GitHub does not
track advisories for the Vim pins. If you know a Vim update fixes a
vulnerability, label it `security` and review it without waiting.
