# Sourced by the test scripts. Set these for your machine, here or in the environment.
T=${T:-/tmp/re4-lowspec}                       # scratch folder; power-helper.sh uses this default path
GAME_DIR=${GAME_DIR:-}                         # folder that contains re4.exe
BOTTLE_DIR=${BOTTLE_DIR:-$HOME/.var/app/com.usebottles.bottles/data/bottles/bottles/re4}
SAVE_DIR=${SAVE_DIR:-}                         # live win64_save folder
SAVE_BACKUP=${SAVE_BACKUP:-}                   # copy of your own win64_save folder, made before testing
TEST_SAVES=${TEST_SAVES:-$SAVE_BACKUP}         # folder with the saves used for tests
mkdir -p "$T"
need() { for v in "$@"; do [ -n "${!v}" ] || { echo "set $v in tools/env.sh first" >&2; exit 1; }; done; }
