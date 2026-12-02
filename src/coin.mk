# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := coin
$(PKG)_WEBSITE  := https://github.com/coin3d/coin
$(PKG)_DESCR    := Coin3D
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 4.0.10
$(PKG)_CHECKSUM := c2317640bfa8eed50eeda7bc4d876d03e0fc17c2306a76b5fd73e8c33fa678e0
$(PKG)_GH_CONF  := coin3d/coin/tags,v
$(PKG)_DEPS     := cc

define $(PKG)_BUILD
    cd '$(BUILD_DIR)' && '$(TARGET)-cmake' '$(1)' \
        -DCOIN_BUILD_SHARED_LIBS=$(CMAKE_SHARED_BOOL) \
        -DCOIN_BUILD_TESTS=OFF \
        -DCOIN_BUILD_DOCUMENTATION=OFF \
        -DCOIN_BUILD_EXAMPLES=OFF
    $(MAKE) -C '$(BUILD_DIR)' -j '$(JOBS)'
    $(MAKE) -C '$(BUILD_DIR)' -j 1 install

    $(if $(BUILD_STATIC),\
        (echo 'Libs.private: -lopengl32 -lgdi32 -lwinmm';\
         echo 'Cflags.private: -DCOIN_NOT_DLL';\
        ) >> '$(PREFIX)/$(TARGET)/lib/pkgconfig/Coin.pc')

    '$(TARGET)-g++' \
        -W -Wall -pedantic \
        '$(TEST_FILE)' -o '$(PREFIX)/$(TARGET)/bin/test-coin.exe' \
        -D$(if $(BUILD_STATIC),COIN_NOT_DLL,COIN_DLL) \
        `'$(TARGET)-pkg-config' Coin --cflags --libs`
endef
