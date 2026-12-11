# Ryoku palette for fish and fzf. Rendered by the theme daemon; do not edit.
#
# Dropped straight into conf.d, which fish sources on its own, so nothing in the
# shipped config has to include it. Your ~/.config/fish/user.fish loads last and
# still wins.

# Syntax highlighting.
set -g fish_color_normal f0dfd8
set -g fish_color_command ffb690
set -g fish_color_keyword cfc890
set -g fish_color_quote e6beab
set -g fish_color_redirection d7c2b9
set -g fish_color_end cfc890
set -g fish_color_error ffb4ab
set -g fish_color_param f0dfd8
set -g fish_color_option d7c2b9
set -g fish_color_comment d7c2b9
set -g fish_color_selection --background=703715
set -g fish_color_operator cfc890
set -g fish_color_escape e6beab
set -g fish_color_autosuggestion d7c2b9
set -g fish_color_cancel ffb4ab
set -g fish_color_search_match --background=703715
set -g fish_color_valid_path --underline

# Completion pager.
set -g fish_pager_color_progress d7c2b9
set -g fish_pager_color_prefix ffb690
set -g fish_pager_color_completion f0dfd8
set -g fish_pager_color_description d7c2b9
set -g fish_pager_color_selected_background --background=703715

# fzf takes the same palette, so Ctrl-R and Ctrl-T match the terminal they open
# in. Appended to whatever options are already set rather than replacing them.
set -gx FZF_DEFAULT_OPTS "$FZF_DEFAULT_OPTS \
--color=fg:#f0dfd8,bg:-1,hl:#ffb690 \
--color=fg+:#f0dfd8,bg+:#703715,hl+:#ffb690 \
--color=info:#e6beab,prompt:#ffb690,pointer:#cfc890 \
--color=marker:#cfc890,spinner:#e6beab,header:#d7c2b9 \
--color=border:#52443d"
