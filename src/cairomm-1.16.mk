# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := cairomm-1.16
$(PKG)_WEBSITE  := https://cairographics.org/cairomm/
$(PKG)_DESCR    := cairomm (cairomm-1.16 ABI for GTK4 C++ bindings)
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 1.18.1
$(PKG)_CHECKSUM := e0e996a979ee52c840dca3ee74f5d005e3259b94ddce58f255d3b6f47c8cb41d
$(PKG)_SUBDIR   := cairomm-$($(PKG)_VERSION)
$(PKG)_FILE     := cairomm-$($(PKG)_VERSION).tar.xz
$(PKG)_URL      := https://cairographics.org/releases/$($(PKG)_FILE)
$(PKG)_DEPS     := cc meson-wrapper cairo libsigc++-3

define $(PKG)_UPDATE
    git ls-remote --tags 'https://gitlab.freedesktop.org/cairo/cairomm.git' | \
    $(SED) -n 's,.*refs/tags/\(1\.\(1[68]\|[2-9][02468]\)\.[0-9.]*\)$$,\1,p' | \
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
