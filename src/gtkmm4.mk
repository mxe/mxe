# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := gtkmm4
$(PKG)_WEBSITE  := https://www.gtkmm.org/
$(PKG)_DESCR    := GTKMM 4
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 4.24.0
$(PKG)_CHECKSUM := 7fd9cea356e7d3b74bf7d2a51d7e0e6763f3f9f1cddc5e77c8b0b5b7fa9d5e5a
$(PKG)_SUBDIR   := gtkmm-$($(PKG)_VERSION)
$(PKG)_FILE     := gtkmm-$($(PKG)_VERSION).tar.xz
$(PKG)_URL      := https://download.gnome.org/sources/gtkmm/$(call SHORT_PKG_VERSION,$(PKG))/$($(PKG)_FILE)
$(PKG)_DEPS     := cc meson-wrapper cairomm-1.16 gdk-pixbuf glibmm-2.68 gtk4 pangomm-2.48

define $(PKG)_UPDATE
    git ls-remote --tags 'https://gitlab.gnome.org/GNOME/gtkmm.git' | \
    $(SED) -n 's,.*refs/tags/\(4\.[0-9]*[02468]\.[0-9.]*\)$$,\1,p' | \
    $(SORT) -V | \
    tail -1
endef

define $(PKG)_BUILD
    '$(MXE_MESON_WRAPPER)' $(MXE_MESON_OPTS) \
        -Dbuild-documentation=false \
        -Dbuild-demos=false \
        -Dbuild-tests=false \
        '$(BUILD_DIR)' '$(SOURCE_DIR)'
    '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)'
    DESTDIR="/" \
        '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)' install

    '$(TARGET)-g++' \
        -W -Wall -std=c++17 \
        '$(TEST_FILE)' -o '$(PREFIX)/$(TARGET)/bin/test-gtkmm4.exe' \
        `'$(TARGET)-pkg-config' gtkmm-4.0 --cflags --libs`
endef

# Depends on gtk4, which is shared-only (see src/gtk4.mk).
$(PKG)_BUILD_STATIC =
