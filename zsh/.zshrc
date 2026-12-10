# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time Oh My Zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME="bira"

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(
  git
  # zsh-syntax-highlighting
)

source $ZSH/oh-my-zsh.sh

# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='nvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch $(uname -m)"

# Set personal aliases, overriding those provided by Oh My Zsh libs,
# plugins, and themes. Aliases can be placed here, though Oh My Zsh
# users are encouraged to define aliases within a top-level file in
# the $ZSH_CUSTOM folder, with .zsh extension. Examples:
# - $ZSH_CUSTOM/aliases.zsh
# - $ZSH_CUSTOM/macos.zsh
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"
# Vi mode for command-line editing
bindkey -v
export KEYTIMEOUT=15  # 150ms window to type jk (also how long Esc waits); raise if jk feels missed
bindkey -M viins 'jk' vi-cmd-mode   # jk -> normal mode, like in nvim
bindkey '^R' history-incremental-search-backward

# vv in normal mode: open the current command in nvim; save and quit to put it back at the prompt
autoload -Uz edit-command-line
function _edit_command_in_nvim { local VISUAL=nvim; zle edit-command-line }
zle -N _edit_command_in_nvim
bindkey -M vicmd 'vv' _edit_command_in_nvim

# Share vi registers with the macOS clipboard (like nvim's clipboard=unnamedplus):
# y/d/c/x/s copy to the clipboard, p/P paste from it.
if (( $+commands[pbcopy] )); then
  function _vi_clip_copy { zle .$WIDGET; printf '%s' "$CUTBUFFER" | pbcopy }
  for w in vi-yank vi-yank-whole-line vi-yank-eol vi-delete vi-delete-char \
           vi-kill-eol vi-change vi-change-eol vi-change-whole-line vi-substitute; do
    zle -N $w _vi_clip_copy
  done
  function _vi_clip_paste { CUTBUFFER="$(pbpaste)"; zle .$WIDGET }
  zle -N vi-put-after _vi_clip_paste
  zle -N vi-put-before _vi_clip_paste
  unset w
fi

# Cursor shape: block in normal mode, bar in insert mode
function zle-keymap-select {
  if [[ $KEYMAP == vicmd ]]; then
    printf '\e[2 q'
  else
    printf '\e[6 q'
  fi
}
zle -N zle-keymap-select
function zle-line-init {
  (( ${+terminfo[smkx]} )) && echoti smkx   # keep oh-my-zsh's keypad mode (Home/End/PgUp keys)
  printf '\e[6 q'                           # each new prompt starts in insert mode
}
zle -N zle-line-init
preexec_cursor_reset() { printf '\e[2 q' }   # restore block cursor for programs like nvim
autoload -Uz add-zsh-hook
add-zsh-hook preexec preexec_cursor_reset

alias python=python3.12
alias v=nvim
alias ll=ls
alias lla="ls -la"

export PATH="/opt/homebrew/opt/python@3.12/bin:$PATH"

# . "$HOME/.local/bin/env"
[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
# source "$(brew --prefix)/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
