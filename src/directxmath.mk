# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := directxmath
$(PKG)_WEBSITE  := https://github.com/microsoft/DirectXMath
$(PKG)_DESCR    := DirectXMath SIMD C++ math library
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := jun2026
$(PKG)_CHECKSUM := cb46002679b16a25fd11d0a2a13f6a7c7bf9c51bf04258fb5485e5b839da8474
$(PKG)_SUBDIR   := DirectXMath-$($(PKG)_VERSION)
$(PKG)_FILE     := $(PKG)-$($(PKG)_VERSION).tar.gz
$(PKG)_URL      := https://github.com/microsoft/DirectXMath/archive/refs/tags/$($(PKG)_VERSION).tar.gz
$(PKG)_DEPS     := cc

define $(PKG)_UPDATE
    $(WGET) -q -O- 'https://github.com/microsoft/DirectXMath/releases/latest' | \
    $(SED) -n 's,.*/microsoft/DirectXMath/releases/tag/\([^"/]*\)".*,\1,p' | \
    head -1
endef

define $(PKG)_BUILD
    cd '$(BUILD_DIR)' && '$(TARGET)-cmake' '$(SOURCE_DIR)' \
        -DBUILD_TESTING=OFF
    $(MAKE) -C '$(BUILD_DIR)' -j '$(JOBS)'
    $(MAKE) -C '$(BUILD_DIR)' -j 1 install
endef
