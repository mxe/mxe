# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := directx-headers
$(PKG)_WEBSITE  := https://github.com/microsoft/DirectX-Headers
$(PKG)_DESCR    := Official DirectX headers from Microsoft
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 1.620.2
$(PKG)_CHECKSUM := 2b916ef1be5db35313f56d60499274fed39db37b54a1f0befa8aa49041c14855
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
