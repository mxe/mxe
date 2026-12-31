# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := gtkmm4-demos
$(PKG)_WEBSITE  := https://www.gtkmm.org/
$(PKG)_DESCR    := GTKMM 4 demo bundle
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 4.24.0
$(PKG)_CHECKSUM := 7fd9cea356e7d3b74bf7d2a51d7e0e6763f3f9f1cddc5e77c8b0b5b7fa9d5e5a
$(PKG)_SUBDIR   := gtkmm-$($(PKG)_VERSION)
$(PKG)_FILE     := gtkmm-$($(PKG)_VERSION).tar.xz
$(PKG)_URL      := https://download.gnome.org/sources/gtkmm/$(call SHORT_PKG_VERSION,$(PKG))/$($(PKG)_FILE)
$(PKG)_DEPS     := cc meson-wrapper gtkmm4

$(PKG)_UPDATE = $(gtkmm4_UPDATE)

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
       '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/share/' || true
    '$(TOP_DIR)/tools/copydlldeps.sh' -c \
        -d '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/' \
        -S '$(PREFIX)/$(TARGET)/bin' \
        -F '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/'
endef

# Depends on gtk4/gtkmm4, which are shared-only (see src/gtk4.mk).
$(PKG)_BUILD_STATIC =
