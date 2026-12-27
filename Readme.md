> **Fork note:** `shader.sh` has been fixed to work on modern macOS. macOS still ships
> bash 3.2 (`/bin/bash`), which lacks associative arrays (`declare -A`) and `mapfile`, so
> the original script failed there. This fork replaces both with bash 3.2-compatible
> equivalents (helper functions that look up active shaders via `grep`, and a `while read` loop).

## Installation

Clone the repository:

```sh
git clone --depth 1 https://github.com/hackr-sh/ghostty-shaders
cd ghostty-shaders
```

Copy your preferred shader file to the Ghostty config directory:

```sh
cp <your-choice>.glsl ~/.config/ghostty/shaders/shader.glsl
```

Add the following line to your `~/.config/ghostty/config` file to enable the custom shader:

```ini
custom-shader = ~/.config/ghostty/shaders/shader.glsl
```
