# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit java-pkg-2

MY_PN="${PN%-bin}"

DESCRIPTION="Tool for reverse engineering Android APK files"
HOMEPAGE="https://apktool.org/ https://github.com/iBotPeaches/Apktool"
SRC_URI="https://github.com/iBotPeaches/Apktool/releases/download/v${PV}/${MY_PN}_${PV}.jar"
S="${WORKDIR}"

LICENSE="Apache-2.0 BSD"
SLOT="0"
# The jar bundles a prebuilt aapt2 for x86-64 only, which "apktool b" runs
KEYWORDS="-* ~amd64"

RDEPEND=">=virtual/jre-1.8:*"

src_unpack() {
	:
}

src_install() {
	java-pkg_newjar "${DISTDIR}/${MY_PN}_${PV}.jar" ${MY_PN}.jar

	# Same JVM options as upstream's scripts/linux/apktool
	java-pkg_dolauncher ${MY_PN} \
		--main brut.apktool.Main \
		--java_args "-Xmx1024M -Dfile.encoding=utf-8 -Djdk.util.zip.disableZip64ExtraFieldValidation=true -Djdk.nio.zipfs.allowDotZipEntry=true"
}
