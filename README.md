# rx-arch

Parts of my Arch/CachyOS setup, with chezmoi-inspired tooling. Not a full
system manifest: a new install is done by hand, this repo holds the pieces
worth keeping.

## Layout

- `dotfiles/` mirrors `$HOME`, with plain file names (`dotfiles/.bashrc` is
  `~/.bashrc`). `dotfiles/.local/share/rx/bin/` holds the `rx-*` scripts.
- `agents/` and `system/` are empty for now.
- `rx-setup` copies files between a topic directory and its target.

## Usage

```sh
./rx-setup dotfiles packages   # install the packages the dotfiles need
./rx-setup dotfiles diff       # show what install would change
./rx-setup dotfiles install    # copy repo -> $HOME, then run post-install
./rx-setup dotfiles sync       # copy changed files from $HOME back to the repo
```

Only files that exist in the repo are touched. To start tracking a new file,
copy it into `dotfiles/` once. Removing a file from the repo does not remove
it from `$HOME`.

`install` overwrites without asking, so run `diff` first.

## Templates

A file named `x.tmpl` is rendered and installed as `x`
(`dotfiles/.gitconfig.tmpl` becomes `~/.gitconfig`). Placeholders look like
`${RX_EMAIL}`; the available names are the `vars` list in `rx-setup`.

The values live outside the repo in `~/.config/rx-setup/vars.env`. `rx-setup`
asks for any value that file does not have yet and appends it.

`diff` compares the rendered result with the installed file. `sync` cannot
copy a template back, so it only reports it as skipped.
