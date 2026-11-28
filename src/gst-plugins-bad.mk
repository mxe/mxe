# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := gst-plugins-bad
$(PKG)_WEBSITE  := https://gstreamer.freedesktop.org/modules/gst-plugins-bad.html
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 1.28.6
$(PKG)_CHECKSUM := 6636f2c2289ceda52c4aba971338c81e2b5780d3381bd3673c1c116ec87587c3
$(PKG)_SUBDIR   := $(PKG)-$($(PKG)_VERSION)
$(PKG)_FILE     := $(PKG)-$($(PKG)_VERSION).tar.xz
$(PKG)_URL      := https://gstreamer.freedesktop.org/src/$(PKG)/$($(PKG)_FILE)
$(PKG)_DEPS     := cc chromaprint directx-headers directxmath faad2 fdk-aac gst-plugins-base gstreamer gtk3 \
                   libass libbs2b libdvdnav libdvdread libgcrypt libmms libmodplug librsvg \
                   librtmp libsndfile libxml2 libwebp neon openal opencv openexr \
                   openjpeg openssl vo-aacenc vo-amrwbenc

$(PKG)_UPDATE = $(gstreamer_UPDATE)

define $(PKG)_BUILD
    # review meson_options.txt
    CFLAGS='-DHAVE_AUDCLNT_STREAMOPTIONS' \
    CXXFLAGS='-DD3DX12_NO_STATE_OBJECT_HELPERS -DD3DX12_NO_STATE_OBJECT_DATABASE_HELPERS$(if $(findstring i686,$(TARGET)), -D_XM_NO_INTRINSICS_)' \
    '$(MXE_MESON_WRAPPER)' $(MXE_MESON_OPTS) \
        -Dtests=disabled \
        -Dexamples=disabled \
        -Dintrospection=disabled \
        -Ddoc=disabled \
        -Dd3d11=disabled \
        -Dd3d12=enabled \
        $(PKG_MESON_OPTS) \
        '$(BUILD_DIR)' '$(SOURCE_DIR)'
    '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)'
    '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)' install

    # some .dlls are installed to lib - no obvious way to change
    $(if $(BUILD_SHARED),
        $(INSTALL) -d '$(PREFIX)/$(TARGET)/bin/gstreamer-1.0'
        mv -vf '$(PREFIX)/$(TARGET)/lib/gstreamer-1.0/'*.dll '$(PREFIX)/$(TARGET)/bin/gstreamer-1.0/'
    )
endef
