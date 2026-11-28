# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := hdf-eos5
$(PKG)_WEBSITE  := https://hdfeos.org/software/library.php
$(PKG)_DESCR    := HDF-EOS5
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 2.0
$(PKG)_CHECKSUM := d7c34770f0fe09fe5d255d73fd61aadd38278f423b925d1a5800e86aff17c82f
$(PKG)_SUBDIR   := hdf-eos5-$($(PKG)_VERSION)
$(PKG)_FILE     := hdf-eos5-$($(PKG)_VERSION)-src.tar.gz
$(PKG)_URL      := https://git.earthdata.nasa.gov/projects/DAS/repos/hdfeos5/raw/$($(PKG)_FILE)?at=refs%2Fheads%2FHDFEOS5_$($(PKG)_VERSION)
$(PKG)_DEPS     := cc hdf5

define $(PKG)_UPDATE
    git ls-remote --heads 'https://git.earthdata.nasa.gov/scm/das/hdfeos5.git' | \
    $(SED) -n 's,.*refs/heads/HDFEOS5_\([0-9.]*\)$$,\1,p' | \
    $(SORT) -V | \
    tail -1
endef

define $(PKG)_BUILD
    # gctp is also present in hdf-eos2 and some headers are also
    # duplicated, so install to sub-directories
    cd '$(SOURCE_DIR)' && chmod -R ugo+w .
    cd '$(SOURCE_DIR)' && autoreconf -fi
    cd '$(BUILD_DIR)' && '$(SOURCE_DIR)/configure' \
        $(MXE_CONFIGURE_OPTS) \
        --includedir='$(PREFIX)/$(TARGET)/include/$(PKG)' \
        --libdir='$(PREFIX)/$(TARGET)/lib/$(PKG)' \
        --enable-install-include \
        --with-szlib=no \
        CFLAGS="-std=gnu17 -O2" \
        LIBS="-lws2_32 -lwsock32"

    $(MAKE) -C '$(BUILD_DIR)' -j '$(JOBS)'
    $(MAKE) -C '$(BUILD_DIR)' -j 1 install

    '$(TARGET)-gcc' \
        -std=c99 -W -Wall -pedantic \
        '$(TEST_FILE)' -o '$(PREFIX)/$(TARGET)/bin/test-$(PKG).exe' \
        -I'$(PREFIX)/$(TARGET)/include/$(PKG)' \
        -L'$(PREFIX)/$(TARGET)/lib/$(PKG)' \
        -lhe5_hdfeos -lGctp `'$(TARGET)-pkg-config' hdf5_hl --cflags --libs`
endef

$(PKG)_BUILD_SHARED =
