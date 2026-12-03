# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := directx-headers
$(PKG)_WEBSITE  := https://github.com/microsoft/DirectX-Headers
$(PKG)_DESCR    := Official DirectX headers from Microsoft
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 1.621.0
$(PKG)_CHECKSUM := fbf062d3ab260a94661bbeb1309701061bb1c0e6017f7708f91a1b9a0812980b
$(PKG)_GH_CONF  := microsoft/DirectX-Headers/releases/latest,v
$(PKG)_SUBDIR   := DirectX-Headers-$($(PKG)_VERSION)
$(PKG)_FILE     := $(PKG)-$($(PKG)_VERSION).tar.gz
$(PKG)_URL      := https://github.com/microsoft/DirectX-Headers/archive/refs/tags/v$($(PKG)_VERSION).tar.gz
$(PKG)_DEPS     := cc meson-wrapper

define $(PKG)_BUILD
    '$(MXE_MESON_WRAPPER)' $(MXE_MESON_OPTS) \
        -Dbuild-test=false \
        '$(BUILD_DIR)' '$(SOURCE_DIR)'
    '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)'
    '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)' install
endef
