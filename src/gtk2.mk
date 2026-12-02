# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := gtk2
$(PKG)_WEBSITE  := https://gtk.org/
$(PKG)_DESCR    := GTK+
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 2.24.33
$(PKG)_CHECKSUM := ac2ac757f5942d318a311a54b0c80b5ef295f299c2a73c632f6bfb1ff49cc6da
$(PKG)_SUBDIR   := gtk+-$($(PKG)_VERSION)
$(PKG)_FILE     := gtk+-$($(PKG)_VERSION).tar.xz
$(PKG)_URL      := https://download.gnome.org/sources/gtk+/$(call SHORT_PKG_VERSION,$(PKG))/$($(PKG)_FILE)
$(PKG)_DEPS     := cc atk cairo gdk-pixbuf gettext glib jasper jpeg libpng pango tiff

$(PKG)_EXTRA_WARNINGS := \
    -Wno-incompatible-pointer-types \
    -Wno-implicit-function-declaration

define $(PKG)_UPDATE
    git ls-remote --tags 'https://gitlab.gnome.org/GNOME/gtk.git' | \
    $(SED) -n 's,.*refs/tags/v\?\(2\.24\.[0-9.]*\)$$,\1,p' | \
    $(SORT) -V | \
    tail -1
endef

define $(PKG)_BUILD
    $(if $(BUILD_STATIC), \
        $(SED) -i 's|extern __declspec(dllexport)|extern|g; s|extern __declspec(dllimport)|extern|g' \
            '$(SOURCE_DIR)/gdk/gdktypes.h' \
            '$(SOURCE_DIR)/gtk/gtkdebug.h' \
            '$(SOURCE_DIR)/gtk/gtkmain.h' \
            '$(SOURCE_DIR)/gtk/gtktexttypes.h' && \
        $(SED) -i 's|@GTK_EXTRA_LIBS@|@GTK_DEP_LIBS@ -lwinspool -lcomctl32 -lcomdlg32|' \
            '$(SOURCE_DIR)/gtk+-2.0.pc.in')
    cd '$(BUILD_DIR)' && '$(SOURCE_DIR)/configure' \
        $(MXE_CONFIGURE_OPTS) \
        --enable-explicit-deps \
        --disable-glibtest \
        --disable-modules \
        --disable-cups \
        --disable-test-print-backend \
        --disable-gtk-doc \
        --disable-man \
        --with-included-immodules \
        --without-x \
        CFLAGS='-O2 -g $($(PKG)_EXTRA_WARNINGS)'
    $(MAKE) -C '$(BUILD_DIR)' -j '$(JOBS)' $(MXE_DISABLE_CRUFT) EXTRA_DIST=
    $(MAKE) -C '$(BUILD_DIR)' -j 1 install $(MXE_DISABLE_CRUFT) EXTRA_DIST=

    # cleanup to avoid gtk2/3 conflicts (EXTRA_DIST doesn't exclude it)
    # and *.def files aren't really relevant for MXE
    rm -f '$(PREFIX)/$(TARGET)/lib/gailutil.def'

    '$(TARGET)-g++' \
        -W -Wall -Werror -Wno-deprecated-declarations -ansi \
        '$(TEST_FILE)' -o '$(PREFIX)/$(TARGET)/bin/test-gtk2.exe' \
        `'$(TARGET)-pkg-config' gtk+-2.0 gmodule-2.0 --cflags --libs`
endef
