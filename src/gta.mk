# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := gta
$(PKG)_WEBSITE  := https://marlam.de/gta/
$(PKG)_DESCR    := GTA
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 1.2.1
$(PKG)_CHECKSUM := d445667e145f755f0bc34ac89b63a6bfdce1eea943f87ee7a3f23dc0dcede8b1
$(PKG)_SUBDIR   := libgta-$($(PKG)_VERSION)
$(PKG)_FILE     := libgta-$($(PKG)_VERSION).tar.xz
$(PKG)_URL      := https://marlam.de/gta/releases/$($(PKG)_FILE)
$(PKG)_DEPS     := cc

define $(PKG)_UPDATE
    $(WGET) -q -O- 'https://marlam.de/gta/download/' | \
    $(SED) -n 's,.*libgta-\([0-9.]*\)\.tar\..*,\1,p' | \
    $(SORT) -V | \
    tail -1
endef

define $(PKG)_BUILD
    cd '$(BUILD_DIR)' && $(TARGET)-cmake '$(SOURCE_DIR)' \
        -DGTA_BUILD_STATIC_LIB=$(CMAKE_STATIC_BOOL) \
        -DGTA_BUILD_SHARED_LIB=$(CMAKE_SHARED_BOOL) \
        -DGTA_BUILD_DOCUMENTATION=OFF
    $(MAKE) -C '$(BUILD_DIR)' -j '$(JOBS)'
    $(MAKE) -C '$(BUILD_DIR)' -j 1 install

    '$(TARGET)-gcc' \
        -W -Wall -Werror -ansi -pedantic \
        '$(TEST_FILE)' -o '$(PREFIX)/$(TARGET)/bin/test-gta.exe' \
        `'$(TARGET)-pkg-config' gta --cflags --libs`
endef
