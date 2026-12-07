# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop optfeature xdg

MY_PN="${PN%-bin}"
APP_ID="org.jeffvli.feishin"

DESCRIPTION="Music player for Jellyfin, Navidrome and OpenSubsonic servers"
HOMEPAGE="https://github.com/jeffvli/feishin"
# Upstream's Linux assets carry no version in their names
SRC_URI="
	https://github.com/jeffvli/${MY_PN}/releases/download/v${PV}/${APP_ID}.metainfo.xml
		-> ${P}.metainfo.xml
	amd64? (
		https://github.com/jeffvli/${MY_PN}/releases/download/v${PV}/Feishin-linux-x64.tar.xz
			-> ${P}-amd64.tar.xz
	)
	arm64? (
		https://github.com/jeffvli/${MY_PN}/releases/download/v${PV}/Feishin-linux-arm64.tar.xz
			-> ${P}-arm64.tar.xz
	)
"
S="${WORKDIR}"

LICENSE="GPL-3"
# Bundled Electron/Chromium, node modules and fonts
LICENSE+="
	0BSD AGPL-3+ Apache-2.0 BlueOak-1.0.0 BSD BSD-2 ISC LGPL-2.1+ LGPL-3+ MIT
	MPL-2.0 OFL-1.1 PSF-2
"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"

RESTRICT="strip test"

RDEPEND="
	app-accessibility/at-spi2-core:2
	dev-libs/expat
	dev-libs/glib:2
	dev-libs/nspr
	dev-libs/nss
	media-libs/alsa-lib
	media-libs/mesa[gbm(+)]
	net-print/cups
	sys-apps/dbus
	virtual/udev
	x11-libs/cairo
	x11-libs/gtk+:3
	x11-libs/libX11
	x11-libs/libXcomposite
	x11-libs/libXdamage
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXrandr
	x11-libs/libxcb
	x11-libs/libxkbcommon
	x11-libs/pango
	x11-misc/xdg-utils
"

QA_PREBUILT="opt/${MY_PN}/*"

src_unpack() {
	local arch
	case ${ARCH} in
		amd64) arch=x64 ;;
		arm64) arch=arm64 ;;
	esac
	unpack ${P}-${ARCH}.tar.xz
	mv Feishin-linux-${arch} ${MY_PN} || die
}

src_prepare() {
	default
	rm ${MY_PN}/{LICENSE.electron.txt,LICENSES.chromium.html} || die
}

src_install() {
	insinto /opt
	doins -r ${MY_PN}

	local f
	pushd ${MY_PN} >/dev/null || die
	for f in ${MY_PN} chrome-sandbox chrome_crashpad_handler *.so *.so.*; do
		fperms +x /opt/${MY_PN}/${f}
	done
	popd >/dev/null || die
	fperms u+s /opt/${MY_PN}/chrome-sandbox

	# Updates come from the package manager, not electron-updater
	newbin - ${MY_PN} <<-EOF
		#!/bin/sh
		export DISABLE_AUTO_UPDATES=1
		exec /opt/${MY_PN}/${MY_PN} "\$@"
	EOF

	local size
	for size in 16 24 32 48 64 72 96 128 256 512; do
		newicon -s ${size} ${MY_PN}/resources/assets/icons/${size}x${size}.png \
			${APP_ID}.png
	done

	make_desktop_entry --eapi9 ${MY_PN} -d ${APP_ID} -n Feishin -i ${APP_ID} \
		-C "A player for your self-hosted music server" \
		-c "AudioVideo;Audio;Player;Music;" \
		-e "GenericName=Music player" \
		-e "Keywords=Navidrome;Jellyfin;Subsonic;OpenSubsonic;" \
		-e "SingleMainWindow=true" \
		-e "StartupWMClass=${MY_PN}"

	insinto /usr/share/metainfo
	newins "${DISTDIR}"/${P}.metainfo.xml ${APP_ID}.metainfo.xml
}

pkg_postinst() {
	xdg_pkg_postinst
	optfeature "the MPV playback backend" media-video/mpv
	optfeature "saving server passwords in the Secret Service" app-crypt/libsecret
}
