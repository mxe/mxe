# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := gtkmm2-demos
$(PKG)_WEBSITE  := https://www.gtkmm.org/
$(PKG)_DESCR    := GTKMM 2 demo bundle
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 2.24.5
$(PKG)_CHECKSUM := 0680a53b7bf90b4e4bf444d1d89e6df41c777e0bacc96e9c09fc4dd2f5fe6b72
$(PKG)_SUBDIR   := gtkmm-$($(PKG)_VERSION)
$(PKG)_FILE     := gtkmm-$($(PKG)_VERSION).tar.xz
$(PKG)_URL      := https://download.gnome.org/sources/gtkmm/$(call SHORT_PKG_VERSION,$(PKG))/$($(PKG)_FILE)
$(PKG)_DEPS     := cc gtkmm2

$(PKG)_UPDATE = $(gtkmm2_UPDATE)

define $(PKG)_BUILD
    cd '$(1)' && ./configure \
        --host='$(TARGET)' \
        --build="`config.guess`" \
        --disable-shared \
        --prefix='$(PREFIX)/$(TARGET)' \
        MAKE=$(MAKE)
    $(MAKE) -C '$(1)' -j '$(JOBS)' bin_PROGRAMS= sbin_PROGRAMS= noinst_PROGRAMS=
    $(MAKE) -C '$(1)/demos' -j '$(JOBS)' pixbuf-demo.exe gtk-demo/gtkmm-demo.exe

    # --- DEPLOYMENT PHASE ---
    rm -rf '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)'
    mkdir -p '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)'
    cp '$(1)/demos/pixbuf-demo.exe' \
       '$(1)/demos/gtk-demo/gtkmm-demo.exe' \
       '$(TOP_DIR)/plugins/apps/$(PKG)/bundle/$(TARGET)/'
endef

$(PKG)_BUILD_SHARED =
