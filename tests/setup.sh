#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
test_dir="$(mktemp -d)"
trap 'rm -rf -- "$test_dir"' EXIT

fixture_dir="$test_dir/dotfiles checkout"
mkdir "$fixture_dir"
cp "$repo_dir/setup.sh" "$fixture_dir/"

cat > "$fixture_dir/stub" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

name="${0##*/}"
printf '%s %s\n' "$name" "${1:-apply}" >> "$SETUP_TEST_LOG"
[[ "$name ${1:-apply}" != "${SETUP_TEST_FAIL:-}" ]] || exit 7
EOF
chmod +x "$fixture_dir/stub"
for script in bootstrap.sh install.sh setup-latex.sh; do
  ln -s stub "$fixture_dir/$script"
done

export SETUP_TEST_LOG="$test_dir/calls"
cd "$test_dir"

"$fixture_dir/setup.sh" < /dev/null > /dev/null
[[ ! -e "$SETUP_TEST_LOG" ]]

printf '9\n2\n' | "$fixture_dir/setup.sh" > /dev/null
diff -u <(printf '%s\n' 'install.sh --dry-run') "$SETUP_TEST_LOG"

printf '3\nn\n' | "$fixture_dir/setup.sh" > /dev/null
diff -u <(printf '%s\n' 'install.sh --dry-run' 'setup-latex.sh --dry-run') "$SETUP_TEST_LOG"

: > "$SETUP_TEST_LOG"
printf '4\ny\n' | "$fixture_dir/setup.sh" > /dev/null
diff -u <(printf '%s\n' 'bootstrap.sh --dry-run' 'setup-latex.sh --dry-run' \
  'bootstrap.sh apply' 'setup-latex.sh apply') "$SETUP_TEST_LOG"

: > "$SETUP_TEST_LOG"
status=0
printf '4\ny\n' | SETUP_TEST_FAIL='bootstrap.sh apply' "$fixture_dir/setup.sh" > /dev/null || status=$?
[[ "$status" == 7 ]]
diff -u <(printf '%s\n' 'bootstrap.sh --dry-run' 'setup-latex.sh --dry-run' \
  'bootstrap.sh apply') "$SETUP_TEST_LOG"

printf '%s\n' 'Interactive setup preview, confirmation, and failure checks passed.'
