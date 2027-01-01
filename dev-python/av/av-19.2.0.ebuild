# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_EXT=1
DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{13..14} )

inherit distutils-r1 multiprocessing pypi

DESCRIPTION="Pythonic bindings for FFmpeg's libraries"
HOMEPAGE="
	https://pyav.basswood.io/docs/stable/
	https://pypi.org/project/av/
	https://github.com/PyAV-Org/PyAV/
"

if [[ ${PV} == *9999 ]]; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/PyAV-Org/PyAV.git"
else
	# the GitHub tarball lacks the C sources generated from Nim
	SRC_URI="$(pypi_sdist_url)"
	KEYWORDS="~amd64"
fi

LICENSE="BSD"
SLOT="0"

IUSE="examples"

BDEPEND="
	virtual/pkgconfig
	test? (
		dev-python/numpy[${PYTHON_USEDEP}]
		dev-python/pillow[${PYTHON_USEDEP}]
	)
"
DEPEND="media-video/ffmpeg:="
RDEPEND="
	media-video/ffmpeg:=
	dev-python/numpy[${PYTHON_USEDEP}]
	dev-python/pillow[${PYTHON_USEDEP}]
"

# tests use network
RESTRICT="test"

DOCS=( README.md AUTHORS.rst )

EPYTEST_PLUGINS=()
distutils_enable_tests pytest
distutils_enable_sphinx docs dev-python/sphinx-copybutton

EPYTEST_DESELECT=(
	# needs network access
	tests/test_doctests.py
	tests/test_timeout.py
)

PATCHES=(
	"${FILESDIR}"/${PN}-19.2.0-no-strip-lto.patch
)

src_prepare() {
	default

	# package directory must be deleted due to C ext.
	# use PV instead of reading from pkg. dir.
	sed -i \
	-e 's|about = {}|about = {"__version__": "'"${PV}"'"}|' \
	-e '/with open/,+2d' \
	docs/conf.py || die
}

python_configure_all() {
	# setup.py compiles with one job per CPU unless told otherwise
	DISTUTILS_ARGS=( build_ext -j "$(makeopts_jobs)" )
}

python_compile_all() {
	rm -rf av || die

	sphinx_compile_all
}

python_install_all() {
	if use examples; then
		dodoc -r examples
		docompress -x /usr/share/doc/${PF}/examples
	fi
	distutils-r1_python_install_all
}

python_test() {
	rm -rf av || die

	epytest
}
