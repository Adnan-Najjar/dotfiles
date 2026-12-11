# Dotfiles installer. Run `just --list` to see all recipes.
# Apply one package (deps + stow): just editor

configs := "browser editor email gnome matrix shell terminal"
scripts := justfile_directory() + "/scripts"

# apply all configs
all: browser editor email gnome matrix shell terminal
    @echo "==> all configs applied"

# apply browser: firefox, xdg-utils
browser: bootstrap (apply "browser" "firefox xdg-utils")
    {{ scripts }}/link-browser {{ justfile_directory() }}

# apply editor: nvim, pi
editor: bootstrap (apply "editor" "neovim bubblewrap")

# apply email: aerc, mbsync, notmuch, rss2email
email: bootstrap render-email (apply "email" "aerc mbsync-git notmuch jq libnotify w3m tidy-viewer lolcat catimg rss2email gnupg") gmail-credentials

# apply gnome: dconf, qalculate, keyd, shell extensions
gnome: bootstrap (apply "gnome" "dconf qalculate-gtk keyd gnome-shell-extensions gnome-shell-extension-appindicator gnome-shell-extension-caffeine") keyd

# apply shell: zsh, git, CLI tools
shell: bootstrap render-git (apply "shell" "git openssh gnupg zsh zsh-autosuggestions zsh-syntax-highlighting eza bat fzf zoxide starship fastfetch trash-cli carapace-bin github-cli mise")

# apply matrix: iamb
matrix: bootstrap render-iamb (apply "matrix" "iamb")

# apply terminal: rex
terminal: bootstrap (apply "terminal" "xurls") # "rex")

# install missing deps of a package, then stow it
[private]
apply pkg deps:
    {{ scripts }}/apply {{ justfile_directory() }} {{ pkg }} {{ deps }}

# install bootstrap deps if missing
[private]
bootstrap:
    {{ scripts }}/bootstrap

# create the mail credential if it is missing
[private]
gmail-credentials:
    {{ scripts }}/gmail-credentials {{ justfile_directory() }}

# render email configs into the package from templates using .env
[private]
render-email:
    {{ scripts }}/render-email {{ justfile_directory() }}

# render git identity into the shell package from templates using .env
[private]
render-git:
    {{ scripts }}/render-git {{ justfile_directory() }}

# render iamb config into the matrix package from templates using .env
[private]
render-iamb:
    {{ scripts }}/render-iamb {{ justfile_directory() }}

# install keyd config to /etc if changed
keyd:
    {{ scripts }}/keyd {{ justfile_directory() }}

# remove all config links
unstow:
    stow --delete --dotfiles --dir={{ justfile_directory() }} --target="$HOME" {{ configs }}

# force apply config: just force email (or: just force all)
force pkg="all": bootstrap
    {{ scripts }}/force {{ justfile_directory() }} {{ pkg }} "{{ configs }}"
