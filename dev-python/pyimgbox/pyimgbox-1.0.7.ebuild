# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{13..14} )

inherit distutils-r1 pypi

DESCRIPTION="Upload images to imgbox.com"
HOMEPAGE="
	https://codeberg.org/plotski/pyimgbox
	https://pypi.org/project/pyimgbox/
"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

RDEPEND="
	dev-python/beautifulsoup4[${PYTHON_USEDEP}]
	dev-python/httpx2[${PYTHON_USEDEP}]
"

EPYTEST_PLUGINS=( pytest-{asyncio,httpserver,mock} )
distutils_enable_tests pytest

src_prepare() {
	distutils-r1_src_prepare

	# dev-python/httpx is deprecated in ::gentoo, use its drop-in fork
	sed -i -e 's/^import httpx$/import httpx2 as httpx/' pyimgbox/_http.py || die
	sed -i -e 's/"httpx==0\.\*"/"httpx2"/' \
		-e 's/^find = {}$/find = { include = ["pyimgbox*"] }/' \
		pyproject.toml || die
}
