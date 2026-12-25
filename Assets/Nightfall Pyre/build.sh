#!/bin/zsh
# Formats, checks and builds everything as one folder in an rbxm file, which Studio can import by path.
# Then run tools/install.luau in Studio to put each part in its place and build the test arena.
export PATH="$HOME/.rokit/bin:$PATH"; cd ${0:A:h}; mkdir -p /tmp/night-qa
stylua src/NightfallPyre/*.luau src/Demo/*.luau src/NightfallPyre/Textures/init.luau; ./check.sh | grep -v "^!\|0 \|Results\|correctly"
cd src && rojo build -o /tmp/night-qa/pyre.rbxm >/dev/null && echo built
