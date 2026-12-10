#!/bin/sh
# Installs or updates git-review, the latest version, on Linux x86_64:
#
#   curl -fsSL https://hodess.github.io/git-review-releases/install.sh | sh
#
# With apt (Ubuntu, Debian…): the .deb package, through `sudo apt install`, which also installs what it needs.
# Elsewhere: the AppImage, in ~/.local/bin/git-review, with an entry in the menu of applications.
# Each file is checked against its .sha256 before anything is installed. Run it again to update.
#
# GIT_REVIEW_DOWNLOAD_URL replaces the address the files come from (for a test).
# GIT_REVIEW_FORMAT=appimage installs the AppImage even where apt exists.

set -eu

DOWNLOAD_URL="${GIT_REVIEW_DOWNLOAD_URL:-https://github.com/hodess/git-review-releases/releases/latest/download}"
ICON_URL="https://hodess.github.io/git-review-releases/icon.svg"

say() {
	printf '%s\n' "git-review: $*"
}

fail() {
	printf '%s\n' "git-review: $*" >&2
	exit 1
}

# Downloads $1 to the file $2.
fetch() {
	if command -v curl >/dev/null 2>&1; then
		curl -fsSL --retry 2 -o "$2" "$1"
	elif command -v wget >/dev/null 2>&1; then
		wget -q -O "$2" "$1"
	else
		fail "il faut curl ou wget pour télécharger l'app."
	fi
}

# Downloads the file $1 and its .sha256 into the current folder, and checks it.
fetch_checked() {
	say "téléchargement de $1…"
	fetch "$DOWNLOAD_URL/$1" "$1" || fail "impossible de télécharger $DOWNLOAD_URL/$1"
	fetch "$DOWNLOAD_URL/$1.sha256" "$1.sha256" || fail "impossible de télécharger l'empreinte de $1"
	sha256sum -c "$1.sha256" >/dev/null 2>&1 || fail "l'empreinte de $1 ne correspond pas : rien n'est installé."
}

# Runs a command as root: directly when already root, else through sudo.
as_root() {
	if [ "$(id -u)" = 0 ]; then
		"$@"
	elif command -v sudo >/dev/null 2>&1; then
		sudo "$@"
	else
		fail "il faut sudo (ou être root) pour installer le paquet .deb."
	fi
}

install_deb() {
	fetch_checked git-review_amd64.deb
	say "installation du paquet .deb (sudo peut demander ton mot de passe)…"
	# Readable by the `_apt` user, which apt uses to read a local package.
	chmod 644 git-review_amd64.deb
	# Not the standard input: with `curl … | sh`, it is the script itself. sudo asks for the password on the terminal.
	as_root apt-get install -y "./git-review_amd64.deb" </dev/null
	say "installé : lance « git-review » ou ouvre-le depuis le menu des applications."
}

install_appimage() {
	fetch_checked git-review_amd64.AppImage
	bin="$HOME/.local/bin"
	apps="${XDG_DATA_HOME:-$HOME/.local/share}/applications"
	icons="${XDG_DATA_HOME:-$HOME/.local/share}/icons/hicolor/scalable/apps"
	mkdir -p "$bin" "$apps" "$icons"
	chmod +x git-review_amd64.AppImage
	mv -f git-review_amd64.AppImage "$bin/git-review"
	fetch "$ICON_URL" "$icons/git-review.svg" || say "l'icône n'a pas pu être téléchargée : le menu en montrera une autre."
	cat >"$apps/git-review.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=git-review
Comment=Relire du code avec Claude
Exec=$bin/git-review
Icon=git-review
Terminal=false
Categories=Development;
StartupWMClass=git-review
EOF
	say "installé dans $bin/git-review, avec une entrée dans le menu des applications."
	case ":$PATH:" in
	*":$bin:"*) ;;
	*) say "$bin n'est pas dans ton PATH : ajoute-le pour lancer « git-review » depuis un terminal." ;;
	esac
	say "l'AppImage a besoin de libfuse2 (libfuse2t64 sur Ubuntu 24.04 et plus)."
}

main() {
	[ "$(uname -s)" = Linux ] || fail "git-review n'existe que pour Linux."
	case "$(uname -m)" in
	x86_64 | amd64) ;;
	*) fail "git-review n'existe que pour les processeurs x86_64 (celui-ci : $(uname -m))." ;;
	esac
	command -v sha256sum >/dev/null 2>&1 || fail "il faut sha256sum pour vérifier les fichiers téléchargés."

	work="$(mktemp -d)"
	trap 'rm -rf "$work"' EXIT
	cd "$work"

	if [ "${GIT_REVIEW_FORMAT:-}" != appimage ] && command -v apt-get >/dev/null 2>&1; then
		install_deb
	else
		install_appimage
	fi

	command -v git >/dev/null 2>&1 || say "il faut aussi git sur le poste."
	command -v claude >/dev/null 2>&1 ||
		say "pour que Claude réponde dans les fils, installe Claude Code (https://claude.com/claude-code) et connecte-le."
}

# Everything runs from here, once the whole script is downloaded: a download cut halfway runs nothing.
main "$@"
