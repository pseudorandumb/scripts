#!/bin/bash
# Need to chmod in order to run this: chmod 755 setup.sh

# Mac Development Environment Setup Script
# This script is idempotent(maybe) - safe to run multiple times

# Don't exit on error - we want to continue even if some installations fail
set +e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    log_error "This script is designed for macOS only"
    exit 1
fi

log_info "Starting Mac setup script..."

# Install Xcode Command Line Tools
log_info "Checking Xcode Command Line Tools..."
if ! xcode-select -p &> /dev/null; then
    log_info "Installing Xcode Command Line Tools..."
    xcode-select --install
    log_warn "Please complete the Xcode Command Line Tools installation in the dialog"
    log_warn "Press any key after installation completes..."
    read -n 1 -s
else
    log_info "Xcode Command Line Tools already installed"
fi

# Install Homebrew
log_info "Checking Homebrew..."
if ! command -v brew &> /dev/null; then
    log_info "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    
    # Add Homebrew to PATH for Apple Silicon Macs
    if [[ $(uname -m) == 'arm64' ]]; then
        echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
else
    log_info "Homebrew already installed"
    log_info "Updating Homebrew..."
    brew update
fi

# Install zsh (usually pre-installed on modern macOS)
log_info "Checking zsh..."
if ! command -v zsh &> /dev/null; then
    log_info "Installing zsh..."
    brew install zsh
else
    log_info "zsh already installed"
fi

# Set zsh as default shell
log_info "Checking default shell..."
if [[ "$SHELL" != *"zsh"* ]]; then
    log_info "Setting zsh as default shell..."
    if ! grep -q "$(which zsh)" /etc/shells; then
        echo "$(which zsh)" | sudo tee -a /etc/shells
    fi
    chsh -s "$(which zsh)"
    log_info "Default shell set to zsh (restart terminal to take effect)"
else
    log_info "zsh is already the default shell"
fi

# Install iTerm2
log_info "Checking iTerm2..."
if ! brew list --cask iterm2 &> /dev/null; then
    log_info "Installing iTerm2..."
    brew install --cask iterm2
else
    log_info "iTerm2 already installed"
fi

# Configure iTerm2 hotkey window (quake-style)
log_info "Configuring iTerm2 hotkey window..."
ITERM_PREF="$HOME/Library/Preferences/com.googlecode.iterm2.plist"

# Close iTerm2 if running to apply settings
if pgrep -x "iTerm2" > /dev/null; then
    log_warn "Closing iTerm2 to apply settings..."
    osascript -e 'quit app "iTerm2"'
    sleep 2
fi

# Enable hotkey window
defaults write com.googlecode.iterm2 Hotkey -bool true
# Set hotkey to Ctrl+~ (keycode 50, modifiers 262144 = Control)
defaults write com.googlecode.iterm2 HotkeyCode -int 50
defaults write com.googlecode.iterm2 HotkeyModifiers -int 262144
# Enable hotkey window to animate (slide down)
defaults write com.googlecode.iterm2 HotkeyTermAnimationDuration -float 0.25
# Position at top of screen
defaults write com.googlecode.iterm2 HotkeyWindowFloatsOnTop -bool true
defaults write com.googlecode.iterm2 HotKeyTogglesWindow -bool true

log_info "iTerm2 configured with Ctrl+~ hotkey for quake-style terminal"

# Install mise
log_info "Checking mise..."
if ! command -v mise &> /dev/null; then
    log_info "Installing mise..."
    brew install mise
    
    # Add mise to shell config
    if [[ -f ~/.zshrc ]]; then
        if ! grep -q 'mise activate' ~/.zshrc; then
            echo 'eval "$(mise activate zsh)"' >> ~/.zshrc
        fi
    else
        echo 'eval "$(mise activate zsh)"' >> ~/.zshrc
    fi
    
    # Activate mise for current session
    eval "$(mise activate zsh)"
else
    log_info "mise already installed"
fi

# Install Node.js/npm with mise
log_info "Checking Node.js..."
if ! mise list node 2>/dev/null | grep -q "node"; then
    log_info "Installing latest Node.js with mise..."
    mise use --global node@latest
else
    log_info "Node.js already installed via mise"
fi

# Install Elixir with mise
log_info "Checking Elixir..."
if ! mise list elixir 2>/dev/null | grep -q "elixir"; then
    log_info "Installing latest Elixir with mise..."
    mise use --global elixir@latest
else
    log_info "Elixir already installed via mise"
fi

# Install Ghostty
log_info "Checking Ghostty..."
if ! brew list --cask ghostty &> /dev/null; then
    log_info "Installing Ghostty..."
    brew install --cask ghostty
else
    log_info "Ghostty already installed"
fi

# Install Xcode (App Store app - requires manual installation)
log_info "Checking Xcode..."
if ! command -v xcodebuild &> /dev/null; then
    log_warn "Xcode is not installed"
    log_warn "Xcode must be installed manually from the App Store:"
    log_warn "https://apps.apple.com/us/app/xcode/id497799835"
else
    log_info "Xcode already installed"
fi

# Install Claude Desktop
log_info "Checking Claude Desktop..."
if ! brew list --cask claude &> /dev/null; then
    log_info "Installing Claude Desktop..."
    brew install --cask claude
else
    log_info "Claude Desktop already installed"
fi

# Install Obsidian
log_info "Checking Obsidian..."
if ! brew list --cask obsidian &> /dev/null; then
    log_info "Installing Obsidian..."
    brew install --cask obsidian
else
    log_info "Obsidian already installed"
fi

# Install Cursor
log_info "Checking Cursor..."
if ! brew list --cask cursor &> /dev/null; then
    log_info "Installing Cursor..."
    brew install --cask cursor
else
    log_info "Cursor already installed"
fi

# Install Google Chrome
log_info "Checking Google Chrome..."
if ! brew list --cask google-chrome &> /dev/null; then
    log_info "Installing Google Chrome..."
    brew install --cask google-chrome
else
    log_info "Google Chrome already installed"
fi

log_info "================================================"
log_info "Setup complete! 🎉"
log_info "================================================"
log_info ""
log_info "Next steps:"
log_info "1. Restart your terminal or run: source ~/.zshrc"
log_info "2. Open iTerm2 or Ghostty for a better terminal experience"
log_info ""
log_info "Installed tools:"
log_info "  - Homebrew: $(brew --version | head -n1)"
log_info "  - zsh: $(zsh --version)"
log_info "  - mise: $(mise --version)"
if command -v node &> /dev/null; then
    log_info "  - Node.js: $(node --version)"
    log_info "  - npm: $(npm --version)"
fi
if command -v elixir &> /dev/null; then
    log_info "  - Elixir: $(elixir --version | head -n1)"
fi
log_info ""
log_info "Run 'mise list' to see all installed runtimes"