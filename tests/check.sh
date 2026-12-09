#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fixture="$(mktemp -d)"
trap 'rm -rf -- "$fixture"' EXIT

test_home="$fixture/home"
config_home="$fixture/xdg config"
test_bin="$fixture/bin"
mkdir "$test_home" "$test_bin"
for command in bash cp date dirname grep ln mkdir mktemp readlink rm sed; do
  ln -s "$(command -v "$command")" "$test_bin/$command"
done

cat > "$test_bin/diagnostic-stub" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

case "${0##*/}" in
  ps) printf '%s\n' bash ;;
  ghostty)
    case "$1" in
      +validate-config) [[ -f "$XDG_CONFIG_HOME/ghostty/config" ]] ;;
      +show-config) printf '%s\n' 'command = direct:/bin/sh' ;;
      *) exit 1 ;;
    esac
    ;;
  atuin)
    [[ "$*" == 'init zsh' && "$ATUIN_DOTFILES__ENABLED" == false ]]
    [[ "$ATUIN_CONFIG_DIR" != "$TEST_ATUIN_CONFIG_DIR" ]]
    grep -Fqx 'search_mode = "fuzzy"' "$ATUIN_CONFIG_DIR/config.toml"
    printf '%s\n' '# simulated init script'
    ;;
esac
EOF
chmod +x "$test_bin/diagnostic-stub"
for name in zsh ghostty atuin starship lazygit ps; do
  ln -s diagnostic-stub "$test_bin/$name"
done

run_in_fixture() {
  env -u ATUIN_HOME -u SSH_CONNECTION -u TMUX \
    HOME="$test_home" PATH="$test_bin" XDG_CONFIG_HOME="$config_home" \
    ATUIN_CONFIG_DIR="$fixture/atuin override" TEST_ATUIN_CONFIG_DIR="$fixture/atuin override" \
    TERM_PROGRAM=ghostty "$@"
}

run_in_fixture "$repo_dir/install.sh" >/dev/null
ln -srf -- "$repo_dir/config/starship.toml" "$config_home/starship.toml"
mkdir "$fixture/atuin override"
cp "$repo_dir/config/atuin/config.toml" "$fixture/atuin override/config.toml"
run_in_fixture "$repo_dir/check.sh" --installed > "$fixture/ok.log"
grep -Fq "ok    $config_home/starship.toml -> " "$fixture/ok.log"
grep -Fxq 'Calling shell: bash' "$fixture/ok.log"
grep -Fxq 'Ghostty command = direct:/bin/sh' "$fixture/ok.log"
grep -Fxq 'warn  Ghostty is configured for sh, but the calling shell is bash' "$fixture/ok.log"
grep -Fxq "ok    Atuin loaded $fixture/atuin override/config.toml" "$fixture/ok.log"
cmp "$repo_dir/config/atuin/config.toml" "$fixture/atuin override/config.toml"

ln -sfn -- "$fixture/missing-link-source" "$test_home/.bashrc"
rm "$test_bin/lazygit"
printf '%s\n' 'search_mode = "demon-fuzzy"' > "$fixture/atuin override/config.toml"
if run_in_fixture "$repo_dir/check.sh" --installed > "$fixture/error.log" 2>&1; then
  printf '%s\n' 'Installed check unexpectedly succeeded with broken settings' >&2
  exit 1
fi
grep -Fq "error $test_home/.bashrc " "$fixture/error.log"
grep -Fxq "ok    atuin ($test_bin/atuin)" "$fixture/error.log"
grep -Fxq "error Atuin could not load $fixture/atuin override/config.toml" "$fixture/error.log"
grep -Fxq 'error lazygit is missing from PATH' "$fixture/error.log"
[[ "$(readlink "$test_home/.bashrc")" == "$fixture/missing-link-source" ]]

printf '%s\n' 'Installed-state diagnostics, relative links, and error aggregation passed.'
