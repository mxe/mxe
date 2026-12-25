# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := gtk4
$(PKG)_WEBSITE  := https://gtk.org/
$(PKG)_DESCR    := GTK4
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 4.24.2
$(PKG)_CHECKSUM := 05561abc25d1b1400136bf79ab68830cb4b053d1922ae97e551b3f19755bf3cb
$(PKG)_SUBDIR   := gtk-$($(PKG)_VERSION)
$(PKG)_FILE     := gtk-$($(PKG)_VERSION).tar.xz
$(PKG)_URL      := https://download.gnome.org/sources/gtk/$(call SHORT_PKG_VERSION,$(PKG))/$($(PKG)_FILE)
$(PKG)_DEPS     := meson-wrapper directx-headers glib gdk-pixbuf pango libiconv gettext fontconfig cairo libepoxy gst-plugins-bad graphene lzo

define $(PKG)_UPDATE
    git ls-remote --tags 'https://gitlab.gnome.org/GNOME/gtk.git' | \
    $(SED) -n 's,.*refs/tags/\(4\.[0-9]*[02468]\.[0-9.]*\)$$,\1,p' | \
    $(SORT) -V | \
    tail -1
endef

define $(PKG)_BUILD
    # Meson configure, with additional options for GTK
    '$(MXE_MESON_WRAPPER)' $(MXE_MESON_OPTS) \
        -Dbuild-testsuite=false \
        -Dbuild-examples=false \
        -Dbuild-tests=false \
        -Dbuild-demos=false \
        -Dintrospection=disabled \
        -Dmedia-gstreamer=enabled \
        -Dvulkan=disabled \
        -Dc_args='-Wno-incompatible-pointer-types' \
        '$(BUILD_DIR)' '$(SOURCE_DIR)'
    '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)'
    DESTDIR="/" \
        '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)' install
endef

# Upstream hardcodes shared_library('gtk-4', ...) in gtk/meson.build, so on
# static targets GLib/GObject/GIO/Cairo end up duplicated in both the exe and
# libgtk-4-1.dll.
$(PKG)_BUILD_STATIC =
