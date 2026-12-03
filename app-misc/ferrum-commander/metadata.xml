# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

RUST_MIN_VER="1.93.0"

inherit cargo desktop flag-o-matic git-r3 toolchain-funcs xdg

DESCRIPTION="Dual-panel file manager inspired by Total Commander (GTK4 + libadwaita)"
HOMEPAGE="https://gitlab.spamik.cz/spm/ferrum-commander"
EGIT_REPO_URI="https://gitlab.spamik.cz/spm/ferrum-commander.git"
EGIT_BRANCH="master"

LICENSE="MIT"
# Dependent crate licenses
LICENSE+="
	Apache-2.0 Apache-2.0-with-LLVM-exceptions BZIP2 MIT Unicode-3.0 ZLIB
"
# Bundled C++ unRAR library (unrar_sys crate)
LICENSE+=" unRAR"
SLOT="0"
# Live ebuild: intentionally no KEYWORDS, so it is masked until accepted
# with "**" in package.accept_keywords.

DEPEND="
	dev-libs/glib:2
	>=gui-libs/gtk-4.16:4
	>=gui-libs/libadwaita-1.6:1
"
RDEPEND="${DEPEND}"
BDEPEND="virtual/pkgconfig"

src_unpack() {
	git-r3_src_unpack
	# cargo fetch runs in the current directory
	cd "${S}" || die
	cargo_live_src_unpack
}

src_configure() {
	# The bundled unRAR (unrar_sys crate) adds -stdlib=libc++ whenever the
	# compiler accepts the flag - GCC >= 15 does even without libc++ installed.
	# Pin the toolchain's own C++ library; the last -stdlib= wins.
	local stdlib
	if stdlib=$(tc-get-cxx-stdlib); then
		append-cxxflags $(test-flags-CXX "-stdlib=${stdlib}")
	fi

	cargo_src_configure
}

src_install() {
	cargo_src_install
	einstalldocs

	# Desktop ID = GTK application ID, so shells match the window to the entry
	make_desktop_entry --eapi9 "${PN}" \
		-n "Ferrum Commander" \
		-C "Dual-panel file manager" \
		-i system-file-manager \
		-c "System;FileTools;FileManager;GTK;" \
		-d cz.spamik.FerrumCommander
}
