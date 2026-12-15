# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson toolchain-funcs

DESCRIPTION="xdg-desktop-portal backend for the Umbriel compositor"
HOMEPAGE="https://github.com/noctalia-dev/xdg-desktop-portal-umbriel"
SRC_URI="https://github.com/noctalia-dev/xdg-desktop-portal-umbriel/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

# Bundled Tabler icon font is MIT as well
LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="test"
RESTRICT="!test? ( test )"

# The rest is for the share picker and the global shortcuts editor
COMMON_DEPEND="
	>=dev-cpp/sdbus-c++-2.0:=
	dev-cpp/tomlplusplus
	dev-libs/wayland
	media-libs/mesa[opengl]
	media-video/pipewire:=
	x11-libs/cairo
	x11-libs/libdrm

	dev-libs/glib:2
	media-libs/fontconfig
	media-libs/freetype:2
	media-libs/harfbuzz:=
	media-libs/libglvnd
	>=x11-libs/pango-1.50
	x11-libs/libxkbcommon
"
DEPEND="
	${COMMON_DEPEND}
	dev-cpp/nlohmann_json
	dev-libs/stb
	>=dev-libs/wayland-protocols-1.39
	test? ( >=dev-libs/libei-1.3 )
"
RDEPEND="
	${COMMON_DEPEND}
	sys-apps/xdg-desktop-portal
"
BDEPEND="
	dev-util/wayland-scanner
	virtual/pkgconfig
	test? ( sys-apps/dbus )
"

pkg_pretend() {
	# std::print and other C++23 library features
	if [[ ${MERGE_TYPE} != binary ]] && tc-is-gcc &&
		[[ $(gcc-major-version) -lt 14 ]]; then
		die "${PN} needs GCC 14 or newer, $(gcc-fullversion) is selected"
	fi
}

src_configure() {
	local emesonargs=(
		-Dpicker=true
		$(meson_use test tests)
	)
	meson_src_configure
}
