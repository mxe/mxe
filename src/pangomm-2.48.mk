# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := pangomm-2.48
$(PKG)_WEBSITE  := https://www.pango.org/
$(PKG)_DESCR    := Pangomm (pangomm-2.48 ABI for GTK4 C++ bindings)
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 2.58.0
$(PKG)_CHECKSUM := 217514c1a65035c2fce6e69e33b0d92bafa2594cc474e995a4473441b10f3a33
$(PKG)_SUBDIR   := pangomm-$($(PKG)_VERSION)
$(PKG)_FILE     := pangomm-$($(PKG)_VERSION).tar.xz
$(PKG)_URL      := https://download.gnome.org/sources/pangomm/$(call SHORT_PKG_VERSION,$(PKG))/$($(PKG)_FILE)
$(PKG)_DEPS     := cc meson-wrapper cairomm-1.16 glibmm-2.68 pango

define $(PKG)_UPDATE
    git ls-remote --tags 'https://gitlab.gnome.org/GNOME/pangomm.git' | \
    $(SED) -n 's,.*refs/tags/\(2\.\(48\|[5-9][02468]\)\.[0-9.]*\)$$,\1,p' | \
    $(SORT) -V | \
    tail -1
endef

define $(PKG)_BUILD
    '$(MXE_MESON_WRAPPER)' $(MXE_MESON_OPTS) \
        -Dbuild-documentation=false \
        '$(BUILD_DIR)' '$(SOURCE_DIR)'
    '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)'
    '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)' install
endef

# Shared-only to match the GTK4/gtkmm4 stack (see src/gtk4.mk).
$(PKG)_BUILD_STATIC =
