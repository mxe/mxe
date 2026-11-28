# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := nlohmann-json
$(PKG)_WEBSITE  := https://json.nlohmann.me/
$(PKG)_DESCR    := JSON for Modern C++
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 3.12.0
$(PKG)_CHECKSUM := 4b92eb0c06d10683f7447ce9406cb97cd4b453be18d7279320f7b2f025c10187
$(PKG)_FILE     := v$($(PKG)_VERSION).tar.gz
$(PKG)_GH_CONF  := nlohmann/json/tags,v
$(PKG)_DEPS     := cc

define $(PKG)_BUILD
    # build and install the library
    cd '$(BUILD_DIR)' && $(TARGET)-cmake '$(SOURCE_DIR)' \
        -DBUILD_TESTING=OFF \
		-DJSON_32bitTest=OFF \
		-DJSON_BuildTests=OFF \
		-DJSON_Install=ON
    $(MAKE) -C '$(BUILD_DIR)' -j '$(JOBS)'
    $(MAKE) -C '$(BUILD_DIR)' -j 1 install VERBOSE=1

    # create pkg-config file
    $(INSTALL) -d '$(PREFIX)/$(TARGET)/lib/pkgconfig'
    (echo 'Name: $(PKG)'; \
     echo 'Version: $($(PKG)_VERSION)'; \
     echo 'Description: $($(PKG)_DESCR)'; \
    ) > '$(PREFIX)/$(TARGET)/lib/pkgconfig/$(PKG).pc'

    # compile test
    '$(TARGET)-g++' \
        -W -Wall -Werror \
        '$(TEST_FILE)' -o '$(PREFIX)/$(TARGET)/bin/test-$(PKG).exe' \
        `'$(TARGET)-pkg-config' $(PKG) --cflags --libs`
endef
