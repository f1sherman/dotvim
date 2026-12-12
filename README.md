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

The shared review service receives GitHub webhook events for pull requests
and check results. `automated-pr-review-bot` posts code reviews and separate
risk assessments. The service applies the same review and automatic merge
policy used by the other configured repositories. GitHub still enforces
the branch rules. There is no separate dependency review Actions workflow
and no `pull_request_target` policy exception is needed.

Renovate waits seven days for external releases. For Vim pins that track a
Git branch, it reads the upstream commit date from the GitHub API and waits
seven days before opening the update. Missing timestamps block updates.
Repositories under `f1sherman` have no cooldown. GitHub security alerts that
Renovate can identify open without a cooldown and do not enable Renovate's
automatic merge. GitHub does not track advisories for the Vim pins. For a
known Vim security fix, update the pin manually and request prompt review;
a `security` label alone does not bypass Renovate's cooldown.
