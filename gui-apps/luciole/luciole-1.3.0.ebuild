# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit meson optfeature toolchain-funcs xdg

DESCRIPTION="Native Wayland file manager with tabs, split view and Miller columns"
HOMEPAGE="
	https://noctalia.dev/luciole
	https://github.com/noctalia-dev/luciole
"
SRC_URI="https://github.com/noctalia-dev/luciole/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

# Bundled Tabler icon font is MIT as well
LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

COMMON_DEPEND="
	app-arch/libarchive:=
	app-arch/xz-utils
	>=dev-cpp/tomlplusplus-3.4
	>=dev-libs/glib-2.76:2
	dev-libs/libxml2:2=
	dev-libs/wayland
	gnome-base/librsvg:2
	media-libs/fontconfig
	media-libs/freetype:2
	media-libs/harfbuzz:=
	media-libs/libglvnd
	media-libs/libpng:=
	net-misc/curl
	sys-apps/acl
	x11-libs/cairo
	>=x11-libs/gdk-pixbuf-2.42:2
	>=x11-libs/pango-1.50
	x11-libs/libxkbcommon
"
DEPEND="
	${COMMON_DEPEND}
	dev-cpp/nlohmann_json
	dev-libs/stb
	>=dev-libs/wayland-protocols-1.49
"
# GVfs provides trash:// and network locations
RDEPEND="
	${COMMON_DEPEND}
	gnome-base/gsettings-desktop-schemas
	gnome-base/gvfs
	x11-misc/shared-mime-info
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
		-Dbuild_revision=v${PV}
		-Dnative_optimizations=false
		-Dbenchmarks=false
		# The suites need a Glycin-enabled gdk-pixbuf, FFmpeg, Poppler,
		# 7-Zip and a session bus
		-Dtests=disabled
	)
	meson_src_configure
}

src_install() {
	meson_src_install

	rm -r "${ED}"/usr/share/licenses || die
	dodoc README.md
}

pkg_postinst() {
	xdg_pkg_postinst

	optfeature "video thumbnails and media metadata" media-video/ffmpeg
	optfeature "video thumbnail filmstrips" media-video/ffmpegthumbnailer
	optfeature "PDF previews" "app-text/poppler[utils]"
	optfeature "AVIF, HEIF and JPEG XL previews" \
		"media-libs/libavif[gdk-pixbuf]" \
		"media-libs/libheif[gdk-pixbuf]" \
		"media-libs/libjxl[gdk-pixbuf]"
	optfeature "syntax highlighting in text previews" sys-apps/bat
	optfeature "sandboxing third-party thumbnailers" sys-apps/bubblewrap
	optfeature "encrypted 7z archives" app-arch/7zip
	optfeature "mounting drives and unlocking LUKS volumes" "gnome-base/gvfs[udisks]"
	optfeature "SMB network locations" "gnome-base/gvfs[samba]"
	optfeature "SFTP network locations" "gnome-base/gvfs[sftp]"
	optfeature "WebDAV network locations" "gnome-base/gvfs[http]" \
		"net-libs/glib-networking[ssl]"
	optfeature "DNS-SD network discovery" "gnome-base/gvfs[zeroconf]"
	optfeature "administrator access (admin://)" "gnome-base/gvfs[policykit]"
	optfeature "the file chooser portal backend" sys-apps/xdg-desktop-portal

	elog "To use ${PN} as the file chooser, select it in portals.conf, e.g."
	elog "  [preferred]"
	elog "  org.freedesktop.impl.portal.FileChooser=luciole;gtk"
	elog "and restart xdg-desktop-portal."
}
