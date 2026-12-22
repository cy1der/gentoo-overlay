# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=uv-build
PYTHON_COMPAT=( python3_{13..14} )

inherit distutils-r1 git-r3 optfeature

DESCRIPTION="Uploading tool for Gazelle-based music trackers"
HOMEPAGE="https://github.com/smokin-salmon/smoked-salmon"
EGIT_REPO_URI="https://github.com/smokin-salmon/smoked-salmon.git"

LICENSE="Apache-2.0"
SLOT="0"

RESTRICT="test"

RDEPEND="
	>=app-arch/brotli-1.2.1[python,${PYTHON_USEDEP}]
	>=dev-python/aiohttp-3.14.5[${PYTHON_USEDEP}]
	>=dev-python/aiohttp-jinja2-1.6[${PYTHON_USEDEP}]
	>=dev-python/aiohttp-socks-0.12.0[${PYTHON_USEDEP}]
	>=dev-python/anyio-4.16.0[${PYTHON_USEDEP}]
	>=dev-python/asyncclick-8.4.2.1[${PYTHON_USEDEP}]
	>=dev-python/av-19.0.2[${PYTHON_USEDEP}]
	>=dev-python/beautifulsoup4-4.15.0[${PYTHON_USEDEP}]
	>=dev-python/deluge-client-1.10.2[${PYTHON_USEDEP}]
	>=dev-python/humanfriendly-10.1[${PYTHON_USEDEP}]
	>=dev-python/jinja2-3.1.2[${PYTHON_USEDEP}]
	dev-python/lxml[${PYTHON_USEDEP}]
	>=dev-python/msgspec-0.23.0[${PYTHON_USEDEP}]
	>=dev-python/numpy-2.5.5[${PYTHON_USEDEP}]
	>=dev-python/packaging-26.4[${PYTHON_USEDEP}]
	>=dev-python/pillow-13.0.0[${PYTHON_USEDEP}]
	>=dev-python/platformdirs-4.14.10[${PYTHON_USEDEP}]
	>=dev-python/pycambia-0.2.0[${PYTHON_USEDEP}]
	>=dev-python/pyimgbox-1.0.7[${PYTHON_USEDEP}]
	>=dev-python/pyoxipng-9.1.0[${PYTHON_USEDEP}]
	>=dev-python/pyperclip-1.8.2[${PYTHON_USEDEP}]
	>=dev-python/qbittorrent-api-2026.11.0[${PYTHON_USEDEP}]
	>=dev-python/requests-2.34.2[${PYTHON_USEDEP}]
	>=dev-python/send2trash-2.2.0[${PYTHON_USEDEP}]
	>=dev-python/tenacity-9.2.1[${PYTHON_USEDEP}]
	dev-python/tomli-w[${PYTHON_USEDEP}]
	>=dev-python/tomlkit-0.15.3[${PYTHON_USEDEP}]
	>=dev-python/torf-4.3.0[${PYTHON_USEDEP}]
	>=dev-python/tqdm-4.70.1[${PYTHON_USEDEP}]
	>=dev-python/transmission-rpc-7.0.12[${PYTHON_USEDEP}]
	>=dev-python/unidecode-1.3.8[${PYTHON_USEDEP}]
	>=media-libs/mutagen-1.48.1[${PYTHON_USEDEP}]
	media-libs/flac
	media-sound/lame[frontend]
	media-sound/mp3val
	media-sound/sox[flac,mad,png]
	$(python_gen_cond_dep '
		>=dev-python/backports-zstd-1.3.0[${PYTHON_USEDEP}]
	' python3_13)
"

python_install() {
	distutils-r1_python_install

	# salmon shows the commit of a git install in its version (0.26.0+alpha.dfff99a)
	# and reads it from PEP 610 metadata, which the wheel install doesn't write
	local distinfo=( "${D}$(python_get_sitedir)"/salmon-*.dist-info )
	[[ -d ${distinfo[0]} ]] || die "salmon dist-info not found"
	cat > "${distinfo[0]}"/direct_url.json <<-EOF || die
		{"url": "${EGIT_REPO_URI}", "vcs_info": {"vcs": "git", "commit_id": "${EGIT_VERSION}"}}
	EOF
}

pkg_postinst() {
	optfeature "transferring uploads to remote seedboxes" net-misc/rclone
	optfeature "viewing spectrals with feh" media-gfx/feh
	optfeature "opening spectrals in the default image viewer" x11-misc/xdg-utils
	optfeature "editing tags by hand during upload" media-sound/puddletag

	elog "For AI metadata review, emerge dev-python/openai::guru"
	elog "For retrying Bandcamp pages behind a bot challenge, emerge dev-python/curl-cffi::guru"
}
