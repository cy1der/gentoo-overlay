# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit udev unpacker

MY_PN=${PN%-bin}
# Canonical's build for Ubuntu 24.04, the only one linked against OpenSSL 3
MY_PV=${PV}+2404-0ubuntu1

DESCRIPTION="Proprietary ELAN 04f3:0c4b driver for libfprint's Touch OEM Driver (TOD) API"
HOMEPAGE="https://launchpad.net/libfprint-2-tod1-elan"
SRC_URI="https://launchpad.net/~libfprint-tod1-group/+archive/ubuntu/ppa/+files/${MY_PN}_${MY_PV}_amd64.deb"
S=${WORKDIR}

LICENSE="ELAN-TOD"
SLOT="0"
KEYWORDS="-* ~amd64"

RESTRICT="strip"

RDEPEND="
	dev-libs/glib:2
	dev-libs/libgusb
	dev-libs/libusb:1
	dev-libs/openssl:0/3
	>=sys-auth/libfprint-1.94.9-r1:2[tod]
"

QA_PREBUILT="usr/lib*/libfprint-2/tod-1/${MY_PN}-*.so"

src_install() {
	insinto /usr/$(get_libdir)/libfprint-2/tod-1
	doins usr/lib/x86_64-linux-gnu/libfprint-2/tod-1/${MY_PN}-0c4b-${PV}.so

	udev_dorules lib/udev/rules.d/60-${MY_PN}.rules
}

pkg_postinst() {
	udev_reload
}

pkg_postrm() {
	udev_reload
}
