# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := libnice
$(PKG)_WEBSITE  := https://libnice.freedesktop.org
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 0.1.24
$(PKG)_CHECKSUM := cfb5e8e778534f2f5b3c6f4958a1eb057c6b95c537c0f100817a537cf5d64fcc
$(PKG)_SUBDIR   := $(PKG)-$($(PKG)_VERSION)
$(PKG)_FILE     := $($(PKG)_SUBDIR).tar.gz
$(PKG)_URL      := https://libnice.freedesktop.org/releases/$($(PKG)_FILE)
$(PKG)_DEPS     := cc meson-wrapper glib gnutls

define $(PKG)_UPDATE
    git ls-remote --tags 'https://gitlab.freedesktop.org/libnice/libnice.git' | \
    $(SED) -n 's,.*refs/tags/\([0-9][^^]*\)$$,\1,p' | \
    $(SORT) -V | \
    tail -1
endef

define $(PKG)_BUILD
    '$(MXE_MESON_WRAPPER)' $(MXE_MESON_OPTS) \
        -Dtests=disabled \
        -Dexamples=disabled \
        -Dintrospection=disabled \
        -Dgtk_doc=disabled \
        -Dgstreamer=disabled \
        -Dgupnp=disabled \
        -Dcrypto-library=gnutls \
        '$(BUILD_DIR)' '$(SOURCE_DIR)'
    '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)'
    DESTDIR="/" \
        '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)' install
    $(TARGET)-gcc \
        '$(SOURCE_DIR)/examples/simple-example.c' -o '$(PREFIX)/$(TARGET)/bin/test-$(PKG).exe' \
        `$(TARGET)-pkg-config nice --cflags --libs`
endef
