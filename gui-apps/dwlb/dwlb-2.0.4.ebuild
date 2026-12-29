# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit savedconfig toolchain-funcs

DESCRIPTION="Custom fork of dwlb, a dwm like status bar for dwl"
HOMEPAGE="https://github.com/GregWills97/${PN}"

if [[ ${PV} == "9999" ]] ; then
	inherit git-r3
	EGIT_REPO_URI="https://github.com/GregWills97/${PN}.git"
else
	SRC_URI="https://github.com/GregWills97/${PN}/archive/${PV}.tar.gz -> ${P}.tar.gz"
	KEYWORDS="amd64"
fi


LICENSE="GPL-3"
SLOT="0"

RDEPEND="
	dev-libs/wayland
	media-fonts/joypixels
	media-libs/fcft
	x11-libs/pixman
"
DEPEND="${RDEPEND}"
BDEPEND="
    dev-libs/wayland-protocols
    virtual/pkgconfig
"

S=${WORKDIR}/${P}

src_prepare() {
	default
	restore_config config.h
}

src_compile() {
    local wayland_cflags
    local wayland_libs

    wayland_cflags="$( $(tc-getPKG_CONFIG) --cflags \
        wayland-client wayland-cursor fcft pixman-1 )"

    wayland_libs="$( $(tc-getPKG_CONFIG) --libs \
        wayland-client wayland-cursor fcft pixman-1 )"

    emake \
        CC="$(tc-getCC)" \
        CFLAGS="${CFLAGS} ${wayland_cflags}" \
        LDFLAGS="${LDFLAGS}" \
        LDLIBS="${wayland_libs} -lrt"
}


src_install() {
	emake PREFIX="${ED}/usr" install

	#Install documentaton
	dodoc README.md

	#Save user config
	save_config config.h
}
