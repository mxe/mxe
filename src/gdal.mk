# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := gdal
$(PKG)_WEBSITE  := https://www.gdal.org/
$(PKG)_DESCR    := GDAL
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 3.13.3
$(PKG)_CHECKSUM := a3348c2102dd91962290007d7c293b467bb1b0cd89f086f24bb97b9b653a9804
$(PKG)_GH_CONF  := OSGeo/gdal/releases,v,,,,.tar.xz
$(PKG)_DEPS     := cc armadillo curl expat geos giflib gta hdf4 hdf5 \
                   jpeg json-c libgeotiff libpng libxml2 \
                   netcdf openjpeg postgresql proj spatialite sqlite tiff zlib \
                   freetype

define $(PKG)_BUILD
    # Explicitly enable packages known to work to avoid CMake auto-detection
    # enabling a package that might not work
    cd '$(BUILD_DIR)' && $(TARGET)-cmake '$(SOURCE_DIR)' \
        -DCMAKE_CXX_FLAGS='-Wno-deprecated-copy -Wno-class-memaccess -fpermissive $(if $(BUILD_STATIC),-DOPJ_STATIC -DCURL_STATICLIB,)' \
        -DCMAKE_C_FLAGS='-Wno-format' \
        -DCMAKE_DISABLE_FIND_PACKAGE_Python=ON \
        -DCMAKE_DISABLE_FIND_PACKAGE_SWIG=ON \
        -DBUILD_PYTHON_BINDINGS=OFF \
        -DGDAL_USE_EXTERNAL_LIBS:BOOL=OFF \
        -DGDAL_USE_ARMADILLO:BOOL=ON \
        -DGDAL_USE_CURL:BOOL=ON \
        -DGDAL_USE_EXPAT:BOOL=ON \
        -DGDAL_USE_FREEXL:BOOL=ON \
        -DGDAL_USE_GEOS:BOOL=ON \
        -DGDAL_USE_GIF:BOOL=ON \
        -DGDAL_USE_GTA:BOOL=ON \
        -DGDAL_USE_GEOTIFF:BOOL=ON \
        -DGDAL_USE_HDF4:BOOL=ON \
        -DGDAL_USE_HDF5:BOOL=ON \
        -DGDAL_USE_ICONV:BOOL=ON \
        -DGDAL_USE_JPEG:BOOL=ON \
        -DGDAL_USE_JSONC:BOOL=ON \
        -DGDAL_USE_LIBLZMA:BOOL=ON \
        -DGDAL_USE_LIBXML2:BOOL=ON \
        -DGDAL_USE_MYSQL:BOOL=OFF \
        -DGDAL_USE_NETCDF:BOOL=ON \
        -DGDAL_USE_ODBC:BOOL=ON \
        -DGDAL_USE_OPENJPEG:BOOL=ON \
        -DGDAL_USE_OPENSSL:BOOL=ON \
        -DGDAL_USE_PCRE2:BOOL=ON \
        -DGDAL_USE_PNG:BOOL=ON \
        -DGDAL_USE_POPPLER:BOOL=OFF \
        -DGDAL_USE_POSTGRESQL:BOOL=ON \
        -DGDAL_USE_SPATIALITE:BOOL=ON \
        -DGDAL_USE_SQLITE3:BOOL=ON \
        -DGDAL_USE_TIFF:BOOL=ON \
        -DGDAL_USE_WEBP:BOOL=$(CMAKE_SHARED_BOOL) \
        -DGDAL_USE_ZLIB:BOOL=ON \
        -DGDAL_USE_ZSTD:BOOL=ON \
        -DBUILD_SHARED_LIBS:BOOL=$(if $(BUILD_SHARED),ON,OFF) \
        -DHDF5_USE_STATIC_LIBRARIES:BOOL=$(if $(BUILD_SHARED),OFF,ON) \
        -DBLA_STATIC=$(if $(BUILD_SHARED),OFF,ON) \
        -DBLA_VENDOR="OpenBLAS" \
        -DLAPACK_LIBRARIES="`'$(TARGET)-pkg-config' lapack --cflags --libs` -lgfortran -lquadmath"

    # Known not to work or disabled in previous versions
    # -DGDAL_USE_THREADS:BOOL=ON \
    # -DGDAL_USE_OPENEXR:BOOL=ON \

    $(MAKE) VERBOSE=1 -C '$(BUILD_DIR)' -j '$(JOBS)'
    $(MAKE) VERBOSE=1 -C '$(BUILD_DIR)' -j '$(JOBS)' install/strip

    ln -sf '$(PREFIX)/$(TARGET)/bin/gdal-config' '$(PREFIX)/bin/$(TARGET)-gdal-config'
endef
