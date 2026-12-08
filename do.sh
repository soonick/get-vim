#!/bin/bash

set -euo pipefail

# Directory containing this script, used to locate the bundled nvim config.
script_dir="$(cd "$(dirname "$0")" && pwd)"

# This makes this script work when the command is run by root (which is
# common when running inside a docker container)
sudo ()
{
    [[ $EUID = 0 ]] || set -- command sudo "$@"
    "$@"
}

read -r -p "Where do you want to install Neovim? " location

if [ -z "$location" ]; then
  echo "No install location given." >&2
  exit 1
fi

# Fail fast if the config already exists.
if [ -e "$HOME/.config/nvim" ]; then
  echo "Config already exists at $HOME/.config/nvim; refusing to overwrite it." >&2
  echo "Move or remove it, then run this script again." >&2
  exit 1
fi

# Install dependencies, using whichever package manager is available.
if [ -n "$(command -v dnf)" ]; then
  sudo dnf install -y \
      ninja-build cmake gcc gcc-c++ make gettext curl glibc-gconv-extra git \
      unzip ripgrep xclip nodejs java-latest-openjdk-headless
elif [ -n "$(command -v apt-get)" ]; then
  sudo apt-get update
  sudo apt-get install -y \
      ninja-build gettext cmake curl build-essential git unzip ripgrep xclip \
      nodejs npm default-jre-headless
else
  echo "Unsupported distribution: neither dnf nor apt-get was found." >&2
  echo "Install Neovim's build prerequisites manually, then re-run this script." >&2
  exit 1
fi

# Verify the build tools are now available.
for tool in git make; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "Required tool '$tool' not found after installing dependencies." >&2
    exit 1
  fi
done

# nvim-treesitter needs tree-sitter-cli 0.26.1 or later to build parsers.
# Distribution packages are older than that, so use the upstream release.
case "$(uname -m)" in
  x86_64) ts_arch=x64 ;;
  aarch64) ts_arch=arm64 ;;
  *)
    echo "No tree-sitter-cli release for $(uname -m); install it manually." >&2
    exit 1
    ;;
esac
curl -fsSL "https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-$ts_arch.gz" \
  | gunzip > /tmp/tree-sitter
sudo install -m 0755 /tmp/tree-sitter /usr/local/bin/tree-sitter
rm -f /tmp/tree-sitter

# Clone Neovim, or update it if it is already a checkout.
if [ -d "$location" ]; then
  if [ -d "$location/.git" ] && git -C "$location" remote get-url origin 2>/dev/null | grep -q 'neovim/neovim'; then
    echo "Reusing existing Neovim checkout at $location"
    git -C "$location" checkout stable
    git -C "$location" pull --ff-only
  else
    echo "$location exists but is not a Neovim checkout; refusing to touch it." >&2
    exit 1
  fi
else
  git clone --depth=1 -b stable https://github.com/neovim/neovim "$location"
fi

# Build and install. Do NOT add a -j flag: ninja (installed above) parallelizes
# the build automatically and the Neovim docs warn against passing -j to make.
make -C "$location" CMAKE_BUILD_TYPE=RelWithDebInfo
sudo make -C "$location" install

# The install may be shadowed by a distro-provided nvim earlier in PATH.
hash -r
if ! command -v nvim >/dev/null 2>&1; then
  echo "Neovim was installed but could not be found on PATH." >&2
  exit 1
fi
nvim_path="$(readlink -f "$(command -v nvim)")"
case "$nvim_path" in
  /usr/local/*) ;;
  *)
    echo "Warning: 'nvim' resolves to $nvim_path, not the freshly built /usr/local/bin/nvim." >&2
    echo "A distribution package may be shadowing the build you just installed." >&2
    ;;
esac

# Install the config. The check at the top of this script guarantees the
# destination does not already exist, so this cannot nest on a re-run.
mkdir -p "$HOME/.config"
cp -r "$script_dir/nvim" "$HOME/.config/nvim"

# Bootstrap plugins and (re)generate the lock file non-interactively.
nvim --headless "+Lazy! sync" +qa

# Keep the tracked lock file in sync with what was just installed.
cp "$HOME/.config/nvim/lazy-lock.json" "$script_dir/nvim/lazy-lock.json"

echo "Neovim installed. Run ':Copilot setup' to enable Copilot."
