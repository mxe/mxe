# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := hdf4
$(PKG)_WEBSITE  := https://www.hdfgroup.org/hdf4/
$(PKG)_DESCR    := HDF4
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 4.4.0
$(PKG)_CHECKSUM := ba0a299eb66a959d0499c0497d6c2e37e2149d7fc05d7bf4ba60eeba3b95ac33
$(PKG)_GH_CONF  := HDFGroup/hdf4/tags,hdf,,alpha\|beta\|rc\|hdf-
$(PKG)_DEPS     := cc jpeg zlib

define $(PKG)_BUILD
    cd '$(BUILD_DIR)' && $(TARGET)-cmake '$(SOURCE_DIR)' \
        -DBUILD_SHARED_LIBS=$(CMAKE_SHARED_BOOL) \
        -DBUILD_STATIC_LIBS=$(CMAKE_STATIC_BOOL) \
        -DHDF4_ONLY_SHARED_LIBS=$(CMAKE_SHARED_BOOL) \
        -DBUILD_TESTING=OFF \
        -DHDF4_BUILD_EXAMPLES=OFF \
        -DHDF4_BUILD_FORTRAN=OFF \
        -DHDF4_BUILD_JAVA=OFF \
        -DHDF4_BUILD_TOOLS=OFF \
        -DHDF4_USE_ZLIB_STATIC=$(CMAKE_STATIC_BOOL) \
        -DHDF4_INSTALL_DATA_DIR='share/hdf4' \
        -DHDF4_INSTALL_CMAKE_DIR='lib/cmake'

    $(MAKE) -C '$(BUILD_DIR)' -j '$(JOBS)'
    $(MAKE) -C '$(BUILD_DIR)' -j 1 install

    $(if $(BUILD_SHARED),rm -f '$(PREFIX)/$(TARGET)/lib/libdf.dll' && ln -sf 'libhdf.dll.a' '$(PREFIX)/$(TARGET)/lib/libdf.dll.a')

    # create pkg-config file
    $(INSTALL) -d '$(PREFIX)/$(TARGET)/lib/pkgconfig'
    (echo 'Name: $(PKG)'; \
     echo 'Version: $($(PKG)_VERSION)'; \
     echo 'Description: $($(PKG)_DESCR)'; \
     echo 'Requires.private: libjpeg zlib'; \
     echo 'Libs: -lhdf'; \
     $(if $(BUILD_SHARED),echo 'Cflags: -DH4_BUILT_AS_DYNAMIC_LIB';) \
    ) > '$(PREFIX)/$(TARGET)/lib/pkgconfig/df.pc'
    (echo 'Name: $(PKG)'; \
     echo 'Version: $($(PKG)_VERSION)'; \
     echo 'Description: $($(PKG)_DESCR)'; \
     echo 'Requires.private: df'; \
     echo 'Libs: -lmfhdf'; \
     echo 'Libs.private: -lws2_32'; \
     $(if $(BUILD_SHARED),echo 'Cflags: -DH4_BUILT_AS_DYNAMIC_LIB';) \
    ) > '$(PREFIX)/$(TARGET)/lib/pkgconfig/mfhdf.pc'

    '$(TARGET)-gcc' \
        -W -Wall -Werror \
        '$(SOURCE_DIR)/HDF4Examples/C/SD/h4ex_SD_create_sds.c' -o '$(PREFIX)/$(TARGET)/bin/test-$(PKG).exe' \
        `'$(TARGET)-pkg-config' mfhdf --cflags --libs`
endef
