# ~/.config/fish/user.fish — WehttamSnaps CachyOS overrides (survives ryoku update)

# Package management
abbr -a update "paru -Syu"
abbr -a pacup "sudo pacman -Syu"
abbr -a search "paru -Ss"
abbr -a in "paru -S"
abbr -a un "paru -Rns"
alias clean="paru -Sc; and sudo pacman -Rns (pacman -Qtdq) 2>/dev/null; or true"

# Ryoku & iNiR sync
function ryoku-sync --description "Update Ryoku and run inir doctor"
    ryoku update
    and inir doctor
end

# PipeWire & WehttamSnaps audio routing
alias set-game="~/.config/wehttamsnaps/scripts/audio-routing.sh gaming"
alias set-chill="~/.config/wehttamsnaps/scripts/audio-routing.sh music_only"
alias audio-graph="qpwgraph &"
alias audio-reset="systemctl --user restart pipewire wireplumber; and sleep 1; and ~/.config/wehttamsnaps/scripts/audio-routing.sh gaming"

# Quick helpers
alias ff="clear; and fastfetch"
alias sys="btop"
alias wscc="ws-control-center &"
