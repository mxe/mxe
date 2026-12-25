# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := gtk4-demos
$(PKG)_WEBSITE  := https://gtk.org/
$(PKG)_DESCR    := GTK4 demo bundle
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 4.24.2
$(PKG)_CHECKSUM := 05561abc25d1b1400136bf79ab68830cb4b053d1922ae97e551b3f19755bf3cb
$(PKG)_SUBDIR   := gtk-$($(PKG)_VERSION)
$(PKG)_FILE     := gtk-$($(PKG)_VERSION).tar.xz
$(PKG)_URL      := https://download.gnome.org/sources/gtk/$(call SHORT_PKG_VERSION,$(PKG))/$($(PKG)_FILE)
$(PKG)_DEPS     := meson-wrapper gtk4

$(PKG)_UPDATE = $(gtk4_UPDATE)

define $(PKG)_BUILD
    '$(MXE_MESON_WRAPPER)' $(MXE_MESON_OPTS) \
        -Dbuild-testsuite=false \
        -Dbuild-examples=false \
        -Dbuild-tests=false \
        -Dbuild-demos=true \
        -Dintrospection=disabled \
        -Dmedia-gstreamer=enabled \
        -Dvulkan=disabled \
        -Dc_args='-Wno-incompatible-pointer-types' \
        '$(BUILD_DIR)' '$(SOURCE_DIR)'
    '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)'

    # --- DEPLOYMENT PHASE ---
    rm -rf '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)'
    mkdir -p '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/share/glib-2.0'
    cp '$(BUILD_DIR)/demos/gtk-demo/gtk4-demo.exe' \
       '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/'
    cp -r '$(PREFIX)/$(TARGET)/share/glib-2.0/schemas' \
       '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/share/glib-2.0/'
    cp '$(SOURCE_DIR)/demos/gtk-demo/org.gtk.Demo4.gschema.xml' \
       '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/share/glib-2.0/schemas/'
    '$(PREFIX)/$(BUILD)/bin/glib-compile-schemas' \
       '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/share/glib-2.0/schemas'
    cp -r '$(PREFIX)/$(TARGET)/share/icons' \
       '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/share/' || true
    '$(TOP_DIR)/tools/copydlldeps.sh' -c \
        -d '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/' \
        -S '$(PREFIX)/$(TARGET)/bin' \
        -F '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/'
endef

# Depends on gtk4, which is shared-only (see src/gtk4.mk).
$(PKG)_BUILD_STATIC =
