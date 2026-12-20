# rx-arch

Parts of my Arch/CachyOS setup, with chezmoi-inspired tooling. Not a full
system manifest: a new install is done by hand, this repo holds the pieces
worth keeping.

## Layout

- `user/` is my user-level setup: dotfiles, the `rx-*` scripts in
  `user/.local/share/rx/bin/`, and the packages they need.
- `agents/` and `system/` are empty for now.
- `rx-setup` runs a command (install, diff, sync, packages) for one of these
  topic directories.

## Usage

```sh
./rx-setup user packages   # print the pacman command for the packages the user files need
./rx-setup user diff       # show what install would change
./rx-setup user install    # install the user files, then run post-install
./rx-setup user sync       # bring changed user files back into the repo
```

Only files that exist in the repo are touched. To start tracking a new file,
copy it into `user/` once. Removing a file from the repo does not remove
it from `$HOME`.

`install` overwrites without asking, so run `diff` first.

## Templates

A file named `x.tmpl` is rendered and installed as `x`
(`user/.gitconfig.tmpl` becomes `~/.gitconfig`). Placeholders look like
`${RX_EMAIL}`; the available names are the `vars` list in `rx-setup`.

The values live outside the repo in `~/.config/rx-setup/vars.env`. `rx-setup`
asks for any value that file does not have yet and appends it.

`diff` compares the rendered result with the installed file. `sync` cannot
copy a template back, so it only reports it as skipped.
