# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := gtk3-demos
$(PKG)_WEBSITE  := https://gtk.org/
$(PKG)_DESCR    := GTK+ 3 demo bundle
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 3.24.52
$(PKG)_CHECKSUM := 80931fa472a77b9a164f6740e3c0b444fac6770054632d35a7ff9d679e5e7b9f
$(PKG)_SUBDIR   := gtk-$($(PKG)_VERSION)
$(PKG)_FILE     := gtk-$($(PKG)_VERSION).tar.xz
$(PKG)_URL      := https://download.gnome.org/sources/gtk/$(call SHORT_PKG_VERSION,$(PKG))/$($(PKG)_FILE)
$(PKG)_DEPS     := cc meson-wrapper adwaita-icon-theme gtk3

$(PKG)_UPDATE = $(gtk3_UPDATE)

define $(PKG)_BUILD
    patch -d '$(SOURCE_DIR)' -p1 < '$(TOP_DIR)/src/gtk3-1-fixes.patch'
    $(if $(call gte, $(word 1,$(subst ., ,$(subst -, ,$(gcc_VERSION)))), 12), \
        $(SED) -i '/-Werror=array-bounds/d' '$(SOURCE_DIR)/meson.build')
    '$(MXE_MESON_WRAPPER)' $(MXE_MESON_OPTS) \
        -Dtests=false \
        -Dexamples=false \
        -Ddemos=true \
        -Dinstalled_tests=false \
        -Dbuiltin_immodules=yes \
        -Dc_link_args='-lstdc++' \
        -Dintrospection=false \
        '$(BUILD_DIR)' '$(SOURCE_DIR)'
    '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)'

    # --- DEPLOYMENT PHASE ---
    rm -rf '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)'
    mkdir -p '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/share/glib-2.0'
    cp '$(BUILD_DIR)/demos/gtk-demo/gtk3-demo.exe' \
       '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/'
    cp -r '$(PREFIX)/$(TARGET)/share/glib-2.0/schemas' \
       '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/share/glib-2.0/'
    cp '$(SOURCE_DIR)/demos/gtk-demo/org.gtk.Demo.gschema.xml' \
       '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/share/glib-2.0/schemas/'
    '$(PREFIX)/$(BUILD)/bin/glib-compile-schemas' \
       '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/share/glib-2.0/schemas'
    cp -r '$(PREFIX)/$(TARGET)/share/icons' \
       '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/share/'
    $(if $(BUILD_SHARED), \
        '$(TOP_DIR)/tools/copydlldeps.sh' -c \
            -d '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/' \
            -S '$(PREFIX)/$(TARGET)/bin' \
            -F '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/')
endef
