# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := hdf-eos2
$(PKG)_WEBSITE  := https://hdfeos.org/software/library.php
$(PKG)_DESCR    := HDF-EOS2
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 3.0
$(PKG)_CHECKSUM := 3a5564b4d69b541139ff7dfdad948696cf31d9d1a6ea8af290c91a4c0ee37188
$(PKG)_SUBDIR   := hdf-eos2-$($(PKG)_VERSION)
$(PKG)_FILE     := hdf-eos2-$($(PKG)_VERSION)-src.tar.gz
$(PKG)_URL      := https://git.earthdata.nasa.gov/projects/DAS/repos/hdfeos/raw/$($(PKG)_FILE)?at=refs%2Fheads%2FHDFEOS2_$($(PKG)_VERSION)
$(PKG)_DEPS     := cc hdf4

define $(PKG)_UPDATE
    git ls-remote --heads 'https://git.earthdata.nasa.gov/scm/das/hdfeos.git' | \
    $(SED) -n 's,.*refs/heads/HDFEOS2_\([0-9.]*\)$$,\1,p' | \
    $(SORT) -V | \
    tail -1
endef

define $(PKG)_BUILD
    # gctp is also present in hdf-eos5 and some headers are also
    # duplicated, so install to sub-directories
    cd '$(SOURCE_DIR)' && chmod -R ugo+w .
    cd '$(SOURCE_DIR)' && autoreconf -fi
    cd '$(BUILD_DIR)' && '$(SOURCE_DIR)/configure' \
        $(MXE_CONFIGURE_OPTS) \
        --includedir='$(PREFIX)/$(TARGET)/include/$(PKG)' \
        --libdir='$(PREFIX)/$(TARGET)/lib/$(PKG)' \
        --enable-install-include \
        --with-szlib=no \
        ac_cv_func_malloc_0_nonnull=yes \
        ac_cv_func_realloc_0_nonnull=yes \
        CFLAGS="-std=gnu17 -O2" \
        LIBS="-lws2_32 -lwsock32"

    $(MAKE) -C '$(BUILD_DIR)' -j '$(JOBS)'
    $(MAKE) -C '$(BUILD_DIR)' -j 1 install

    '$(TARGET)-gcc' \
        -std=c99 -W -Wall -Werror -pedantic \
        '$(TEST_FILE)' -o '$(PREFIX)/$(TARGET)/bin/test-$(PKG).exe' \
        -I'$(PREFIX)/$(TARGET)/include/$(PKG)' \
        -L'$(PREFIX)/$(TARGET)/lib/$(PKG)' \
        -lhdfeos -lGctp `'$(TARGET)-pkg-config' mfhdf --cflags --libs`
endef

$(PKG)_BUILD_SHARED =
