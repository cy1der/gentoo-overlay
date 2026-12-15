# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson shell-completion toolchain-funcs

DESCRIPTION="Wayland compositor with scrolling, dwindle, master and stacking layouts"
HOMEPAGE="
	https://noctalia.dev/umbriel
	https://github.com/noctalia-dev/umbriel
"
SRC_URI="https://github.com/noctalia-dev/umbriel/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

# umbrielfx, the bundled SceneFX fork, is MIT as well
LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="jemalloc lcms +screencast systemd test"
RESTRICT="!test? ( test )"

# umbrielfx builds against wlroots' private struct layouts, hence the
# 0.20 slot rather than any newer wlroots
COMMON_DEPEND="
	>=dev-cpp/tomlplusplus-3.4
	>=dev-libs/libei-1.3
	>=dev-libs/libinput-1.29:=
	>=dev-libs/wayland-1.24
	>=gui-libs/wlroots-0.20.1:0.20[drm,libinput,session,X]
	>=media-libs/libdisplay-info-0.3:=
	media-libs/libglvnd
	media-libs/mesa[opengl]
	virtual/libudev:=
	x11-libs/cairo
	>=x11-libs/libdrm-2.4.129
	x11-libs/libxcb:=
	>=x11-libs/libxkbcommon-1.10:=
	x11-libs/pango
	>=x11-libs/pixman-0.43
	x11-libs/xcb-util-wm
	jemalloc? ( dev-libs/jemalloc:= )
	lcms? ( media-libs/lcms:2 )
"
DEPEND="
	${COMMON_DEPEND}
	dev-cpp/nlohmann_json
	>=dev-libs/wayland-protocols-1.47
"
# libsystemd is dlopen()ed at runtime for systemd-localed keymaps
RDEPEND="
	${COMMON_DEPEND}
	x11-base/xwayland
	x11-misc/xkeyboard-config
	systemd? ( >=sys-apps/systemd-243 )
	screencast? ( sys-apps/xdg-desktop-portal-umbriel )
"
BDEPEND="
	dev-util/wayland-scanner
	virtual/pkgconfig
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
		$(meson_feature jemalloc)
		$(meson_feature lcms lcms2)
		-Dinit=$(usex systemd all dinit)
		$(meson_feature test tests)
		-Dharness=disabled
		-Dtracy=disabled
	)
	meson_src_configure
}

src_test() {
	# hdr-sdr-capture needs a GPU that can allocate 10-bit buffers, and
	# completion expects the commands -Dharness=disabled leaves out
	local skip=( hdr-sdr-capture completion )
	# config-load falls back to the installed config, so a test that expects
	# no config file fails once umbriel is installed
	[[ -e ${EPREFIX}/usr/share/umbriel/config.toml ]] && skip+=( config-load )

	# Lines look like "umbriel:name" or "umbrielfx - umbriel:name"
	local list t tests=()
	list=$(meson test -C "${BUILD_DIR}" --list) || die
	while read -r t; do
		t=${t##*:}
		has "${t}" "${skip[@]}" || tests+=( "${t}" )
	done <<< "${list}"
	meson_src_test "${tests[@]}"
}

src_install() {
	meson_src_install

	# Upstream leaves generating these to packagers
	local umbriel="${BUILD_DIR}"/umbriel
	"${umbriel}" completions bash > "${T}"/umbriel.bash || die
	"${umbriel}" completions zsh > "${T}"/_umbriel || die
	"${umbriel}" completions fish > "${T}"/umbriel.fish || die
	newbashcomp "${T}"/umbriel.bash umbriel
	dozshcomp "${T}"/_umbriel
	dofishcomp "${T}"/umbriel.fish
}
