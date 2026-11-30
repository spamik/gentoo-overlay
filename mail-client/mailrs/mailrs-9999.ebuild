# Copyright 1999-2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cargo git-r3 desktop xdg

DESCRIPTION="A native Linux desktop email client built with GTK4 and libadwaita"
HOMEPAGE="https://gitlab.spamik.cz/spm/mailrs"

EGIT_REPO_URI="https://gitlab.spamik.cz/spm/mailrs.git"
EGIT_BRANCH="master"

LICENSE="MIT"
SLOT="0"
# Live ebuild: no KEYWORDS, unmask with `=mail-client/mailrs-9999 **` in
# package.accept_keywords.

RDEPEND="
	gui-libs/gtk:4
	gui-libs/libadwaita:1
	net-libs/webkit-gtk:6
"
DEPEND="${RDEPEND}"
BDEPEND="virtual/pkgconfig"

QA_FLAGS_IGNORED="usr/bin/mailrs-ui"

APP_ID="dev.mailrs.App"

src_unpack() {
	git-r3_src_unpack
	# cargo.eclass (2026-11) no longer enters ${S} itself before running
	# `cargo fetch`/`cargo vendor`, so they would run in ${WORKDIR} and fail
	# with "could not find Cargo.toml".
	pushd "${S}" > /dev/null || die
	cargo_live_src_unpack
	popd > /dev/null || die
}

src_install() {
	# Workspace, no root package -- point cargo at the actual bin crate.
	cargo_src_install --path ./crates/mailrs-ui

	domenu "crates/mailrs-ui/resources/${APP_ID}.desktop"

	insinto /usr/share/metainfo
	doins "crates/mailrs-ui/resources/${APP_ID}.metainfo.xml"

	doicon -s scalable "crates/mailrs-ui/resources/icons/hicolor/scalable/apps/${APP_ID}.svg"
	local size
	for size in 16 22 24 32 48 64 128 256 512; do
		doicon -s "${size}" "crates/mailrs-ui/resources/icons/hicolor/${size}x${size}/apps/${APP_ID}.png"
	done

	dodoc README.md
}
