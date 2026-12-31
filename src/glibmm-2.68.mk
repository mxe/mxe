# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := glibmm-2.68
$(PKG)_WEBSITE  := https://www.gtkmm.org/
$(PKG)_DESCR    := GLibmm (glibmm-2.68 ABI for GTK4 C++ bindings)
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 2.90.0
$(PKG)_CHECKSUM := e2efa45643f16b9fea2d6299f2f403d672eaeacddf0ff7f8094e1af9b0f5980b
$(PKG)_SUBDIR   := glibmm-$($(PKG)_VERSION)
$(PKG)_FILE     := glibmm-$($(PKG)_VERSION).tar.xz
$(PKG)_URL      := https://download.gnome.org/sources/glibmm/$(call SHORT_PKG_VERSION,$(PKG))/$($(PKG)_FILE)
$(PKG)_DEPS     := cc meson-wrapper glib libsigc++-3

define $(PKG)_UPDATE
    git ls-remote --tags 'https://gitlab.gnome.org/GNOME/glibmm.git' | \
    $(SED) -n 's,.*refs/tags/\(2\.\(68\|[789][02468]\)\.[0-9.]*\)$$,\1,p' | \
    $(SORT) -V | \
    tail -1
endef

define $(PKG)_BUILD
    '$(MXE_MESON_WRAPPER)' $(MXE_MESON_OPTS) \
        -Dbuild-documentation=false \
        -Dbuild-examples=false \
        '$(BUILD_DIR)' '$(SOURCE_DIR)'
    '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)'
    '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)' install
endef

# Shared-only to match the GTK4/gtkmm4 stack (see src/gtk4.mk).
$(PKG)_BUILD_STATIC =
