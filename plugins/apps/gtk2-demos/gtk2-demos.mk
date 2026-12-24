# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := gtk2-demos
$(PKG)_WEBSITE  := https://gtk.org/
$(PKG)_DESCR    := GTK+ 2 demo bundle
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 2.24.33
$(PKG)_CHECKSUM := ac2ac757f5942d318a311a54b0c80b5ef295f299c2a73c632f6bfb1ff49cc6da
$(PKG)_SUBDIR   := gtk+-$($(PKG)_VERSION)
$(PKG)_FILE     := gtk+-$($(PKG)_VERSION).tar.xz
$(PKG)_URL      := https://download.gnome.org/sources/gtk+/$(call SHORT_PKG_VERSION,$(PKG))/$($(PKG)_FILE)
$(PKG)_DEPS     := cc gtk2

$(PKG)_UPDATE = $(gtk2_UPDATE)

$(PKG)_EXTRA_WARNINGS := \
    -Wno-incompatible-pointer-types \
    -Wno-implicit-function-declaration

define $(PKG)_BUILD
    patch -d '$(SOURCE_DIR)' -p1 < '$(TOP_DIR)/src/gtk2-1-fixes.patch'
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
    $(MAKE) -C '$(BUILD_DIR)/demos/gtk-demo' -j '$(JOBS)' gtk-demo.exe

    # --- DEPLOYMENT PHASE ---
    rm -rf '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)'
    mkdir -p '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/share/gtk-2.0/demo'
    cp '$(BUILD_DIR)/demos/gtk-demo/$(if $(BUILD_SHARED),.libs/)gtk-demo.exe' \
        '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/'
    $(MAKE) -C '$(BUILD_DIR)/demos/gtk-demo' -j 1 install-democodeDATA \
        democodedir='$(abspath $(TOP_DIR))/plugins/apps/$(PKG)/bundle/$(TARGET)/share/gtk-2.0/demo'
    $(if $(BUILD_SHARED), \
        '$(TOP_DIR)/tools/copydlldeps.sh' -c \
            -d '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/' \
            -S '$(PREFIX)/$(TARGET)/bin' \
            -F '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/')
endef
