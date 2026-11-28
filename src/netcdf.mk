# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := netcdf
$(PKG)_WEBSITE  := https://www.unidata.ucar.edu/software/netcdf/
$(PKG)_DESCR    := NetCDF
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 4.10.1
$(PKG)_CHECKSUM := 33c27231c478c3b35da7c7758fbdd02da1fe407abcb16ddfe195f69d164f930d
$(PKG)_GH_CONF  := Unidata/netcdf-c/tags,v
$(PKG)_DEPS     := cc curl hdf4 hdf5 jpeg libxml2 zlib

define $(PKG)_BUILD
    # build and install the library
    cd '$(BUILD_DIR)' && $(TARGET)-cmake '$(SOURCE_DIR)' \
        -DBUILD_SHARED_LIBS=$(CMAKE_SHARED_BOOL) \
        -DNETCDF_FIND_SHARED_LIBS=$(CMAKE_SHARED_BOOL) \
        -DHDF5_USE_STATIC_LIBRARIES=$(CMAKE_STATIC_BOOL) \
        -DNETCDF_ENABLE_DOXYGEN=OFF \
        -DNETCDF_ENABLE_EXAMPLES=OFF \
        -DNETCDF_ENABLE_TESTS=OFF \
        -DNETCDF_BUILD_UTILITIES=OFF \
        -DNETCDF_ENABLE_HDF4=ON \
        -DNETCDF_ENABLE_HDF4_FILE_TESTS=OFF \
        -DNETCDF_ENABLE_HDF5=ON \
        -DNETCDF_ENABLE_LIBXML2=ON \
        -DNETCDF_ENABLE_PLUGINS=$(CMAKE_SHARED_BOOL) \
        -DNETCDF_ENABLE_FILTER_SZIP=OFF \
        -DNETCDF_ENABLE_FILTER_BZ2=OFF \
        -DNETCDF_ENABLE_FILTER_BLOSC=OFF \
        -DNETCDF_ENABLE_FILTER_ZSTD=OFF \
        -DHDF5_VERSION=$(hdf5_VERSION) \
        -DCMAKE_C_FLAGS="$(if $(BUILD_STATIC),-DCURL_STATICLIB -DLIBXML_STATIC)"

    $(MAKE) -C '$(BUILD_DIR)' -j '$(JOBS)'
    $(MAKE) -C '$(BUILD_DIR)' -j 1 install

    # fix hdf5 libraries
    $(SED) -i -e 's!-lhdf5_hl-\(static\|shared\)!-lhdf5_hl!g' \
        '$(PREFIX)/$(TARGET)/bin/nc-config'
    $(SED) -i -e 's!-lhdf5-\(static\|shared\)!-lhdf5!g' \
        '$(PREFIX)/$(TARGET)/bin/nc-config'

    # compile test, pkg-config support incomplete
    '$(TARGET)-gcc' \
        -W -Wall -Werror -ansi -pedantic \
        '$(SOURCE_DIR)/examples/C/simple.c' -o '$(PREFIX)/$(TARGET)/bin/test-$(PKG).exe' \
        `'$(TARGET)-pkg-config' $(PKG) libjpeg libcurl --cflags --libs`

endef
