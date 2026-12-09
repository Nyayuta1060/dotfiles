#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
test_dir="$(mktemp -d)"
trap 'rm -rf -- "$test_dir"' EXIT

export HOME="$test_dir/home"
export XDG_CONFIG_HOME="$test_dir/xdg config"
export GIT_CONFIG_GLOBAL="$HOME/.gitconfig"
mkdir -p "$HOME" "$XDG_CONFIG_HOME/mise"

printf '# existing shell config\n' > "$test_dir/original-zshrc"
cp "$test_dir/original-zshrc" "$HOME/.zshrc"
printf '[tools]\nnode = "24"\n' > "$test_dir/original-mise.toml"
cp "$test_dir/original-mise.toml" "$XDG_CONFIG_HOME/mise/config.toml"

bash "$repo_dir/install.sh" --dry-run > /dev/null
bootstrap_plan="$(bash "$repo_dir/bootstrap.sh" --dry-run)"
[[ "$bootstrap_plan" == *'sudo apt-get install -y '*ghostty* ]]
[[ "$bootstrap_plan" == *' lazygit '* ]]
[[ "$bootstrap_plan" == *'Install tools from '*dotfiles-cli.toml* ]]
[[ "$bootstrap_plan" == *"$XDG_CONFIG_HOME/ghostty/config"* ]]
starship_plan="$(bash "$repo_dir/install.sh" --only starship --dry-run)"
[[ "$starship_plan" == "link  $XDG_CONFIG_HOME/starship.toml -> $repo_dir/config/starship.toml" ]]
[[ ! -L "$HOME/.zshrc" && ! -e "$XDG_CONFIG_HOME/mise/conf.d" ]]
cmp "$test_dir/original-zshrc" "$HOME/.zshrc"

first_run="$(bash "$repo_dir/install.sh")"
backups=("$HOME"/.zshrc.dotfiles-backup-*)
[[ ${#backups[@]} -eq 1 ]]
cmp "$test_dir/original-zshrc" "${backups[0]}"
[[ "$(readlink "$HOME/.zshrc")" == "$repo_dir/home/zshrc" ]]
[[ "$(readlink "$XDG_CONFIG_HOME/shell/fzf.zsh")" == "$repo_dir/home/shell/fzf.zsh" ]]
[[ "$(readlink "$XDG_CONFIG_HOME/mise/conf.d/dotfiles-cli.toml")" == "$repo_dir/config/mise/conf.d/dotfiles-cli.toml" ]]
[[ "$(readlink "$XDG_CONFIG_HOME/starship.toml")" == "$repo_dir/config/starship.toml" ]]
[[ "$(git config --global --includes --get merge.conflictStyle)" == zdiff3 ]]
[[ "$(git config --global --includes --get fetch.prune)" == true ]]
[[ "$(git config --global --includes --get pull.ff)" == only ]]
[[ "$(git config --global --includes --get commit.verbose)" == true ]]

second_run="$(bash "$repo_dir/install.sh")"
[[ "$(grep -c '^link ' <<< "$first_run")" == "$(grep -c '^skip ' <<< "$second_run")" ]]
if grep -qv '^skip ' <<< "$second_run"; then
  printf 'Unexpected changes on the second run\n%s\n' "$second_run" >&2
  exit 1
fi
cmp "$test_dir/original-mise.toml" "$XDG_CONFIG_HOME/mise/config.toml"
printf 'Installer dry run, backup, and repeat run passed.\n'
