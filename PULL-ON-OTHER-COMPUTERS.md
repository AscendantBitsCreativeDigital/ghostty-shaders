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

## Updating later

```sh
cd ~/ghostty-shaders
git pull
git push     # after committing changes
```

`main` tracks the fork, so plain `git pull` and `git push` are safe.
Never push to `hackr-sh/ghostty-shaders`.
