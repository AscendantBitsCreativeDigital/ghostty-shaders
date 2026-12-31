# Getting these shaders on another computer

Everything lives in the fork: https://github.com/AscendantBitsCreativeDigital/ghostty-shaders
`main` has the bash 3.2 fix for `shader.sh` and `ascendant-bits.glsl`.

> Always clone the **fork**, not `hackr-sh/ghostty-shaders` (the upstream original).

## First time on a new computer

```sh
git clone https://github.com/AscendantBitsCreativeDigital/ghostty-shaders ~/ghostty-shaders
cd ~/ghostty-shaders
./shader.sh        # interactive picker, enable ascendant-bits.glsl
```

`shader.sh` writes absolute paths into `~/.config/ghostty/config`
(e.g. `custom-shader = /Users/<you>/ghostty-shaders/ascendant-bits.glsl`), so
clone to the same place on each machine or re-run the picker there.
Then reload Ghostty's config.

## Already cloned, just updating

```sh
cd ~/ghostty-shaders
git pull
```

A fresh clone of the fork has one remote, `origin`, pointing at the fork, so a
plain `git pull` is safe. On the original machine `origin` is the upstream
repo and the fork is named `fork`. There, use `git pull fork main` and
`git push fork main`.

## Pushing changes later

```sh
git push origin main     # on a fresh clone of the fork
git push fork main       # on the original machine
```

Never push to `hackr-sh/ghostty-shaders`.
