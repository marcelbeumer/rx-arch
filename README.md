# rx-arch

Personal Arch setup, managed with [chezmoi](https://www.chezmoi.io/).

## Install

```sh
chezmoi init --apply <repo-url>
```

This clones the source into `~/.local/share/chezmoi` and applies it, writing
real files (no symlinks) to `$HOME`. The `run_once_setup-rx.sh` script creates
state dirs and applies the default theme on first apply.

## Source layout

The repo root is the chezmoi source: `dot_*` maps to `~/.<name>`, `dot_config/*`
to `~/.config/*`, and `dot_local/share/rx/*` is the shared rx namespace (bin
scripts, themes, agent config) referenced by the `rx-*` tools.

## Maintain package manifest

```sh
rx-update-installed-packages   # regenerates ~/installed-packages.txt and
                               # syncs it back into this repo via chezmoi re-add
```
