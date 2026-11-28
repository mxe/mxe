# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := libslirp
$(PKG)_WEBSITE  := https://gitlab.freedesktop.org/slirp/libslirp
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 4.9.7
$(PKG)_SUBDIR   := libslirp-v$($(PKG)_VERSION)
$(PKG)_FILE     := $(PKG)_$($(PKG)_VERSION).orig.tar.bz2
$(PKG)_CHECKSUM := 363dfacf2821758c52388303b691093030b43ce8fd63142a55e878cbeb9a889c
$(PKG)_URL      := https://deb.debian.org/debian/pool/main/libs/$(PKG)/$($(PKG)_FILE)
$(PKG)_DEPS     := cc glib meson-wrapper

define $(PKG)_UPDATE
    git ls-remote --tags 'https://gitlab.freedesktop.org/slirp/libslirp.git' | \
    $(SED) -n 's,.*refs/tags/v\([0-9][^^]*\)$$,\1,p' | \
    $(SORT) -V | \
    tail -1
endef

define $(PKG)_BUILD
    '$(MXE_MESON_WRAPPER)' $(MXE_MESON_OPTS) \
        $(if $(BUILD_STATIC),-Dc_args='-DLIBSLIRP_STATIC') \
        $(PKG_MESON_OPTS) \
        '$(BUILD_DIR)' '$(SOURCE_DIR)'
    '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)' install
    $(if $(BUILD_STATIC),\
        $(SED) -i 's|^Cflags:.*|& -DLIBSLIRP_STATIC|' '$(PREFIX)/$(TARGET)/lib/pkgconfig/slirp.pc')

    '$(TARGET)-gcc' \
        '$(TEST_FILE)' -o '$(PREFIX)/$(TARGET)/bin/test-libslirp.exe' \
        `'$(TARGET)-pkg-config' slirp --cflags --libs`
endef
