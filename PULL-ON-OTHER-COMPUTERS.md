# Getting these shaders on another computer

Everything lives in the fork: https://github.com/AscendantBitsCreativeDigital/ghostty-shaders
The work is on the `macos-bash32-fix` branch (it has the bash 3.2 fix for
`shader.sh` and `ascendant-bits.glsl`). It has **not** been merged into `main`,
so a plain clone gives you the wrong branch unless you check it out.

> Always clone the **fork**, not `hackr-sh/ghostty-shaders` (the upstream original).

## First time on a new computer

```sh
git clone --branch macos-bash32-fix https://github.com/AscendantBitsCreativeDigital/ghostty-shaders ~/ghostty-shaders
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
git fetch origin
git checkout macos-bash32-fix
git pull origin macos-bash32-fix
```

If this clone was made from upstream, it has two remotes. Check with
`git remote -v` and make sure you pull from the one that points at
`AscendantBitsCreativeDigital`. On the original machine that remote is named
`fork`, so use `git pull fork macos-bash32-fix` there.

## Pushing changes later

```sh
git push <your-fork-remote> macos-bash32-fix
```

Never push to `hackr-sh/ghostty-shaders`.
