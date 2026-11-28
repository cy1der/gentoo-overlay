# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

DISTUTILS_USE_PEP517=setuptools
PYPI_NO_NORMALIZE=1
PYTHON_COMPAT=( python3_{13..14} )

inherit distutils-r1 pypi

DESCRIPTION="Simple Deluge RPC client"
HOMEPAGE="
	https://github.com/JohnDoee/deluge-client/
	https://pypi.org/project/deluge-client/
"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

# Tests need a running Deluge daemon
RESTRICT="test"
