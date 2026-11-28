# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYTHON_COMPAT=( python3_{13..14} )

inherit distutils-r1 pypi

DESCRIPTION="Create, parse and edit torrent files and magnet links"
HOMEPAGE="
	https://github.com/rndusr/torf/
	https://pypi.org/project/torf/
"

LICENSE="GPL-3+"
SLOT="0"
KEYWORDS="~amd64"

EPYTEST_PLUGINS=( pytest-{httpserver,mock} )
EPYTEST_XDIST=1
distutils_enable_tests pytest
