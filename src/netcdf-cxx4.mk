# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := netcdf-cxx4
$(PKG)_WEBSITE  := https://www.unidata.ucar.edu/software/netcdf/
$(PKG)_DESCR    := NetCDF-CXX4
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 4.3.2
$(PKG)_CHECKSUM := f7afc1a69b5d82b3892a2d4cf2823767657a5e51a8c1170bf14b0fc6648cf2b8
$(PKG)_GH_CONF  := Unidata/netcdf-cxx4/tags,v
$(PKG)_DEPS     := cc netcdf

define $(PKG)_BUILD
    # build and install the library
    cd '$(BUILD_DIR)' && $(TARGET)-cmake '$(SOURCE_DIR)' \
        -DBUILD_SHARED_LIBS=$(CMAKE_SHARED_BOOL) \
        -DHDF5_USE_STATIC_LIBRARIES=$(CMAKE_STATIC_BOOL) \
        -DNC_IS_PARALLEL=OFF \
        -DNC_HAS_DEF_VAR_FILTER=OFF \
        -DENABLE_DOXYGEN=OFF \
        -DNCXX_ENABLE_TESTS=OFF

    $(MAKE) -C '$(BUILD_DIR)' -j '$(JOBS)'
    $(MAKE) -C '$(BUILD_DIR)' -j 1 install

    # compile test, pkg-config support incomplete
    '$(TARGET)-g++' \
        -W -Wall -Werror -std=c++14 -pedantic \
        '$(SOURCE_DIR)/examples/simple_xy_rd.cpp' -o '$(PREFIX)/$(TARGET)/bin/test-$(PKG).exe' \
        -l$(PKG) `'$(TARGET)-pkg-config' netcdf libjpeg libcurl --cflags --libs`
endef
