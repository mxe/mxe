# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := libtorrent-rasterbar
$(PKG)_WEBSITE  := https://www.libtorrent.org/
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 2.0.15
$(PKG)_CHECKSUM := 5e2e79129823b7ea48721164c32b5aaf83d3fd733b5502100f6705b29f27bb02
$(PKG)_SUBDIR   := libtorrent-rasterbar-$($(PKG)_VERSION)
$(PKG)_FILE     := libtorrent-rasterbar-$($(PKG)_VERSION).tar.gz
$(PKG)_URL      := https://github.com/arvidn/libtorrent/releases/download/v$($(PKG)_VERSION)/$($(PKG)_FILE)
$(PKG)_GH_CONF  := arvidn/libtorrent/releases,v
$(PKG)_DEPS     := cc boost openssl

define $(PKG)_BUILD
    '$(TARGET)-cmake' -S '$(SOURCE_DIR)' -B '$(BUILD_DIR)' \
        -DBUILD_SHARED_LIBS=$(CMAKE_SHARED_BOOL) \
        -Dstatic_runtime=OFF \
        -Dbuild_tests=OFF \
        -Dbuild_examples=OFF \
        -Dbuild_tools=OFF \
        -Dencryption=ON
    '$(TARGET)-cmake' --build '$(BUILD_DIR)' --parallel '$(JOBS)'
    '$(TARGET)-cmake' --install '$(BUILD_DIR)'
endef
