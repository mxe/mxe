# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := openexr
$(PKG)_WEBSITE  := https://www.openexr.com/
$(PKG)_DESCR    := OpenEXR
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 2.5.10
$(PKG)_CHECKSUM := c081fd982a1ba960f0faf41f152ffa035e1fbb071283ce10424116874fc8ce48
$(PKG)_SUBDIR   := openexr-$($(PKG)_VERSION)
$(PKG)_FILE     := openexr-$($(PKG)_VERSION).tar.gz
$(PKG)_URL      := https://github.com/AcademySoftwareFoundation/openexr/archive/v$($(PKG)_VERSION).tar.gz
$(PKG)_DEPS     := cc pthreads zlib

define $(PKG)_UPDATE
    git ls-remote --tags 'https://github.com/AcademySoftwareFoundation/openexr.git' | \
    $(SED) -n 's#.*refs/tags/v\(2\.[0-9.]*\)$$#\1#p' | \
    $(SORT) -V | \
    tail -1
endef

define $(PKG)_BUILD
    '$(TARGET)-cmake' -S '$(SOURCE_DIR)' -B '$(BUILD_DIR)' \
        -DBUILD_TESTING=OFF \
        -DPYILMBASE_ENABLE=OFF \
        -DINSTALL_OPENEXR_DOCS=OFF \
        -DINSTALL_OPENEXR_EXAMPLES=OFF \
        -DOPENEXR_BUILD_BOTH_STATIC_SHARED=OFF \
        -DOPENEXR_INSTALL_PKG_CONFIG=ON \
        -DILMBASE_INSTALL_PKG_CONFIG=ON \
        -DBUILD_SHARED_LIBS=$(CMAKE_SHARED_BOOL)
    '$(TARGET)-cmake' --build '$(BUILD_DIR)' -j '$(JOBS)'
    '$(TARGET)-cmake' --install '$(BUILD_DIR)'

    '$(TARGET)-g++' \
        -Wall -Wextra -std=c++11 \
        '$(TEST_FILE)' -o '$(PREFIX)/$(TARGET)/bin/test-openexr.exe' \
        `'$(TARGET)-pkg-config' OpenEXR --cflags --libs`
endef
