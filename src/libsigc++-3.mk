# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := libsigc++-3
$(PKG)_WEBSITE  := https://libsigcplusplus.github.io/libsigcplusplus/
$(PKG)_DESCR    := libsigc++ 3.x (sigc++-3.0 ABI for GTK4 C++ bindings)
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 3.8.1
$(PKG)_CHECKSUM := 4ff41d1474e501d3baeced4c989d154338206ac16471e614376496b63fe252d1
$(PKG)_SUBDIR   := libsigc++-$($(PKG)_VERSION)
$(PKG)_FILE     := libsigc++-$($(PKG)_VERSION).tar.xz
$(PKG)_URL      := https://github.com/libsigcplusplus/libsigcplusplus/releases/download/$($(PKG)_VERSION)/$($(PKG)_FILE)
$(PKG)_URL_2    := https://download.gnome.org/sources/libsigc++/$(call SHORT_PKG_VERSION,$(PKG))/$($(PKG)_FILE)
$(PKG)_DEPS     := cc meson-wrapper

define $(PKG)_UPDATE
    git ls-remote --tags 'https://github.com/libsigcplusplus/libsigcplusplus.git' | \
    $(SED) -n 's,.*refs/tags/\(3\.[0-9.]*\)$$,\1,p' | \
    $(SORT) -V | \
    tail -1
endef

define $(PKG)_BUILD
    '$(MXE_MESON_WRAPPER)' $(MXE_MESON_OPTS) \
        -Dbuild-documentation=false \
        -Dbuild-examples=false \
        -Dbuild-tests=false \
        '$(BUILD_DIR)' '$(SOURCE_DIR)'
    '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)'
    '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)' install
endef

# Shared-only to match the GTK4/gtkmm4 stack (see src/gtk4.mk).
$(PKG)_BUILD_STATIC =
