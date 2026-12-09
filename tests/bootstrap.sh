#!/usr/bin/env bash
set -Eeuo pipefail
shopt -s nullglob

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
test_dir="$(mktemp -d)"
trap 'rm -rf -- "$test_dir"' EXIT
test_case=setup
trap 'printf "Bootstrap test failed in %s at line %s\n" "$test_case" "$LINENO" >&2' ERR

stub_bin="$test_dir/bin"
mkdir "$stub_bin"
cat > "$stub_bin/command-stub" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

case "${0##*/}" in
  sudo)
    [[ "$1" == apt-get && ( "$2" == update || "$2" == install ) ]]
    ;;
  mise)
    [[ "$*" == install && -r "$MISE_GLOBAL_CONFIG_FILE" ]]
    ;;
  zed)
    [[ "$*" == --version ]]
    printf '%s\n' 'Zed 1.0.0'
    ;;
  ghostty)
    [[ "$*" == +show-config ]]
    printf 'command = %s\n' "$SHELL"
    ;;
  systemctl)
    [[ "$*" == '--user reload app-com.mitchellh.ghostty.service' ]]
    [[ -L "$XDG_CONFIG_HOME/ghostty/config" ]]
    printf '%s\n' reload >> "$BOOTSTRAP_TEST_RELOAD_LOG"
    [[ "$BOOTSTRAP_TEST_SERVICE" == active ]]
    ;;
  curl)
    printf '%s\n' 'Unexpected download during bootstrap test' >&2
    exit 1
    ;;
esac
EOF
chmod +x "$stub_bin/command-stub"
for name in sudo mise zed ghostty systemctl curl; do
  ln -s command-stub "$stub_bin/$name"
done

setup_case() {
  test_case="$1"
  case_dir="$test_dir/$test_case"
  case_config="$case_dir/xdg config"
  ghostty_dir="$case_config/ghostty"
  mkdir -p "$case_dir/home" "$ghostty_dir"
}

run_bootstrap() {
  env HOME="$case_dir/home" XDG_CONFIG_HOME="$case_config" SHELL=/bin/bash \
    PATH="$stub_bin:/usr/bin:/bin" BOOTSTRAP_TEST_SERVICE="$1" \
    BOOTSTRAP_TEST_RELOAD_LOG="$case_dir/reload.log" \
    "$repo_dir/bootstrap.sh"
}

printf '%s\n' 'command = /bin/bash' > "$test_dir/legacy-config"
printf '%s\n' 'command = direct:/usr/bin/zsh' 'shell-integration = zsh' > "$test_dir/zsh-config"

setup_case 'legacy Bash override'
cp "$test_dir/legacy-config" "$ghostty_dir/config.local"
run_bootstrap active > "$case_dir/first.log"
cmp "$test_dir/zsh-config" "$ghostty_dir/config.local"
backups=("$ghostty_dir"/config.local.dotfiles-backup-*)
[[ ${#backups[@]} -eq 1 ]]
cmp "$test_dir/legacy-config" "${backups[0]}"
grep -Fxq 'Ghostty configuration reloaded.' "$case_dir/first.log"

run_bootstrap active > "$case_dir/repeat.log"
cmp "$test_dir/zsh-config" "$ghostty_dir/config.local"
backups=("$ghostty_dir"/config.local.dotfiles-backup-*)
[[ ${#backups[@]} -eq 1 ]]
cmp "$test_dir/legacy-config" "${backups[0]}"
[[ "$(cat "$case_dir/reload.log")" == $'reload\nreload' ]]

setup_case 'custom local configuration'
printf '%s\n' 'command = /bin/bash' 'font-size = 14' > "$case_dir/original"
cp "$case_dir/original" "$ghostty_dir/config.local"
run_bootstrap inactive > "$case_dir/run.log"
cmp "$case_dir/original" "$ghostty_dir/config.local"
backups=("$ghostty_dir"/config.local.dotfiles-backup-*)
[[ ${#backups[@]} -eq 0 ]]
[[ "$(cat "$case_dir/reload.log")" == reload ]]
grep -Fq 'Ctrl+Shift+,' "$case_dir/run.log"

setup_case 'empty Ghostty configuration'
touch "$ghostty_dir/config.ghostty"
run_bootstrap active > "$case_dir/run.log"
grep -Fxq 'command = direct:/usr/bin/zsh' "$ghostty_dir/config.local"
grep -Fxq 'shell-integration = zsh' "$ghostty_dir/config.local"

printf '%s\n' 'Bootstrap migration, repeat run, custom settings, and reload checks passed.'
