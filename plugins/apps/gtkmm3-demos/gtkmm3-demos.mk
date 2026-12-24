# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := gtkmm3-demos
$(PKG)_WEBSITE  := https://www.gtkmm.org/
$(PKG)_DESCR    := GTKMM 3 demo bundle
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 3.24.11
$(PKG)_CHECKSUM := 19e383c82d5dd89db275e00b82864e90414d4c3fb3d100b2f996bcc2338a4cc7
$(PKG)_SUBDIR   := gtkmm-$($(PKG)_VERSION)
$(PKG)_FILE     := gtkmm-$($(PKG)_VERSION).tar.xz
$(PKG)_URL      := https://download.gnome.org/sources/gtkmm/$(call SHORT_PKG_VERSION,$(PKG))/$($(PKG)_FILE)
$(PKG)_DEPS     := cc meson-wrapper adwaita-icon-theme gtkmm3

$(PKG)_UPDATE = $(gtkmm3_UPDATE)

define $(PKG)_BUILD
    '$(MXE_MESON_WRAPPER)' $(MXE_MESON_OPTS) \
        -Dbuild-documentation=false \
        -Dbuild-tests=false \
        -Dbuild-demos=true \
        '$(BUILD_DIR)' '$(SOURCE_DIR)'
    '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)'

    # --- DEPLOYMENT PHASE ---
    rm -rf '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)'
    mkdir -p '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/share/glib-2.0'
    cp '$(BUILD_DIR)/demos/gtk-demo/gtkmm-demo.exe' \
       '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/'
    cp -r '$(PREFIX)/$(TARGET)/share/glib-2.0/schemas' \
       '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/share/glib-2.0/'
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
