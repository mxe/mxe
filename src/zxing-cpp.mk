# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := zxing-cpp
$(PKG)_WEBSITE  := https://github.com/zxing-cpp/zxing-cpp
$(PKG)_DESCR    := ZXing-C++, a barcode and QR code reading and writing library
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 2.3.0
$(PKG)_CHECKSUM := 64e4139103fdbc57752698ee15b5f0b0f7af9a0331ecbdc492047e0772c417ba
$(PKG)_GH_CONF  := zxing-cpp/zxing-cpp/tags,v
$(PKG)_DEPS     := cc

define $(PKG)_BUILD
    cd '$(BUILD_DIR)' && $(TARGET)-cmake '$(SOURCE_DIR)' \
        -DCMAKE_CXX_STANDARD=17 \
        -DZXING_READERS=ON \
        -DZXING_WRITERS=OLD \
        -DZXING_EXAMPLES=OFF \
        -DZXING_BLACKBOX_TESTS=OFF \
        -DZXING_UNIT_TESTS=OFF \
        -DZXING_C_API=OFF \
        -DZXING_PYTHON_MODULE=OFF \
        -DZXING_DEPENDENCIES=LOCAL
    $(MAKE) -C '$(BUILD_DIR)' -j '$(JOBS)'
    $(MAKE) -C '$(BUILD_DIR)' -j 1 install

    # compile test
    '$(TARGET)-g++' \
        -W -Wall -Werror -std=c++17 \
        '$(TEST_FILE)' -o '$(PREFIX)/$(TARGET)/bin/test-$(PKG).exe' \
        `'$(TARGET)-pkg-config' zxing --cflags --libs`
endef
