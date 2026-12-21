# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit desktop xdg

DESCRIPTION="Game about building and maintaining factories"
HOMEPAGE="https://www.factorio.com/"
SRC_URI="
	space-age? (
		amd64? ( factorio-space-age_linux_${PV}.tar.xz )
		arm64? ( factorio-space-age_linux-arm64_${PV}.tar.xz )
	)
	!space-age? (
		amd64? ( factorio_linux_${PV}.tar.xz )
		arm64? ( factorio_linux-arm64_${PV}.tar.xz )
	)
"
S="${WORKDIR}/${PN}"

LICENSE="Factorio-EULA"
SLOT="0"
KEYWORDS="-* ~amd64 ~arm64"
IUSE="doc space-age wayland"

RESTRICT="bindist fetch mirror strip"

# Only glibc is linked; SDL dlopens the rest
RDEPEND="
	elibc_glibc? ( >=sys-libs/glibc-2.35 )
	|| (
		media-libs/libpulse
		media-libs/alsa-lib
	)
	media-libs/libglvnd[X]
	virtual/libudev
	x11-libs/libX11
	x11-libs/libXcursor
	x11-libs/libXext
	x11-libs/libXfixes
	x11-libs/libXi
	x11-libs/libXrandr
	x11-libs/libxkbcommon
	wayland? (
		dev-libs/wayland
		gui-libs/libdecor
	)
"

QA_PREBUILT="opt/factorio/bin/*/factorio"

pkg_nofetch() {
	einfo "Download the $(usex space-age "Space Age" "base game") ${PV} build for Linux ($(usex amd64 x64 arm64))"
	einfo "from factorio.com and place it in ${PORTAGE_ACTUAL_DISTDIR:-your DISTDIR} as:"
	einfo "  ${A}"
}

src_install() {
	local arch
	use amd64 && arch=x64
	use arm64 && arch=arm64

	# The binary reads config-path.cfg from two directories above itself
	exeinto /opt/factorio/bin/${arch}
	doexe bin/${arch}/factorio
	insinto /opt/factorio
	doins "${FILESDIR}"/config-path.cfg
	sed "s|@BIN@|${EPREFIX}/opt/factorio/bin/${arch}/factorio|" \
		"${FILESDIR}"/${PN}-2.1.25-wrapper.sh > "${T}"/${PN} || die
	dobin "${T}"/${PN}

	newicon -s 64 data/core/graphics/factorio-icon.png factorio.png
	newicon -s 128 data/core/graphics/factorio-icon@2x.png factorio.png
	domenu "${FILESDIR}"/com.factorio.Factorio.desktop

	if use doc; then
		docinto html
		dodoc -r doc-html/.
	fi

	# __PATH__system-read-data__ is hardcoded to /usr/share/factorio. The
	# data is ~4.5 GiB, so move it instead of copying it with doins
	dodir /usr/share
	mv data "${ED}"/usr/share/factorio || die
}

pkg_postinst() {
	xdg_pkg_postinst

	[[ -n ${REPLACING_VERSIONS} ]] && return

	elog "Game data is stored in ~/.factorio"
	elog "Updates come through portage; the game's check for updates is turned off."
}
