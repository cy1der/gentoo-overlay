#!/bin/sh
# Portage installs and updates Factorio, and the install isn't the player's to
# change: turn off the game's check for updates at start. It's set again on
# every start, as the in-game option can turn it back on. A config the game
# hasn't written yet is left for it to create: one without its "; version="
# header is reset. The first start can't check anyway, as it isn't logged in.
config=${HOME}/.factorio/config/config.ini

if [ ! -e "${config}" ] || grep -qx 'check-updates=false' "${config}"; then
	:
elif grep -q '^check-updates=' "${config}"; then
	sed -i 's/^check-updates=.*/check-updates=false/' "${config}"
elif grep -qx '\[other\]' "${config}"; then
	sed -i '/^\[other\]$/a check-updates=false' "${config}"
else
	printf '\n[other]\ncheck-updates=false\n' >> "${config}"
fi

exec @BIN@ "$@"
