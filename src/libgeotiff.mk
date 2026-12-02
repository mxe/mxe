# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := libgeotiff
$(PKG)_WEBSITE  := https://trac.osgeo.org/geotiff/
$(PKG)_DESCR    := GeoTiff
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 1.7.4
$(PKG)_CHECKSUM := c598d04fdf2ba25c4352844dafa81dde3f7fd968daa7ad131228cd91e9d3dc47
$(PKG)_GH_CONF  := OSGeo/libgeotiff/releases
$(PKG)_DEPS     := cc jpeg proj tiff zlib

# Note: towgs84 is set to disabled for binary compatibility to < 1.4.2
# Enabling towgs84 *may* require some work.
define $(PKG)_BUILD
    cd '$(SOURCE_DIR)' && autoreconf -fi
    cd '$(BUILD_DIR)' && '$(SOURCE_DIR)/configure' \
        $(MXE_CONFIGURE_OPTS) \
        --with-jpeg \
        --with-zlib \
        --with-libtiff='$(PREFIX)/$(TARGET)' \
        --with-proj \
        --disable-towgs84 \
        LIBS="`'$(TARGET)-pkg-config' --libs libtiff-4 proj` -ljpeg -lz"
    $(MAKE) -C '$(BUILD_DIR)' -j '$(JOBS)' \
        LDFLAGS=-no-undefined \
        EXEEXT=.remove-me
    $(MAKE) -C '$(BUILD_DIR)' -j 1 install \
        EXEEXT=.remove-me \
        MAKE='$(MAKE)'
    rm -fv '$(PREFIX)/$(TARGET)'/bin/*.remove-me

    echo '#include <stddef.h>' > '$(BUILD_DIR)/test-$(PKG).c'
    echo '#include <geotiffio.h>' >> '$(BUILD_DIR)/test-$(PKG).c'
    echo 'int main(void) { GTIF *g = GTIFNewSimpleTags(NULL); if (g) GTIFFree(g); return 0; }' >> '$(BUILD_DIR)/test-$(PKG).c'
    '$(TARGET)-gcc' \
        -std=c99 -W -Wall -Werror \
        '$(BUILD_DIR)/test-$(PKG).c' -o '$(PREFIX)/$(TARGET)/bin/test-$(PKG).exe' \
        `'$(TARGET)-pkg-config' libgeotiff --cflags --libs`
endef
