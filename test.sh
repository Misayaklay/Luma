#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p .build
clang -fobjc-arc -Wall -Werror -fsyntax-only main.m
clang -fobjc-arc -Wall -Werror -Wno-unused-function tests.m -framework Cocoa -o .build/keyboard-tests
.build/keyboard-tests
if [[ "${1:-}" == --menu ]];then
 clang -Wall -Werror -fobjc-arc Tests/KeyboardPanel.m -framework Cocoa -framework Carbon -framework ServiceManagement -framework ImageIO -o .build/KeyboardPanel
 .build/KeyboardPanel
fi
