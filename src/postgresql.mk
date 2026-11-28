# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := postgresql
$(PKG)_WEBSITE  := https://www.postgresql.org/
$(PKG)_DESCR    := PostgreSQL
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 18.7
$(PKG)_CHECKSUM := 441dfae4280cae3e0425e5f876f80559fb0731c140f1aae22b3e5a54d0411bfd
$(PKG)_SUBDIR   := postgresql-$($(PKG)_VERSION)
$(PKG)_FILE     := postgresql-$($(PKG)_VERSION).tar.bz2
$(PKG)_URL      := https://ftp.postgresql.org/pub/source/v$($(PKG)_VERSION)/$($(PKG)_FILE)
$(PKG)_DEPS     := cc openssl pthreads zlib pkgconf

define $(PKG)_UPDATE
    $(WGET) -q -O- 'https://git.postgresql.org/gitweb?p=postgresql.git;a=tags' | \
    grep 'refs/tags/REL_18[0-9_]*"' | \
    $(SED) 's,.*refs/tags/REL_\(.*\)".*,\1,g;' | \
    $(SED) 's,_,.,g' | \
    $(SORT) -V | \
    tail -1
endef

define $(PKG)_BUILD
    # Since we build only client library, use bogus tzdata to satisfy configure.
    cd '$(BUILD_DIR)' && '$(SOURCE_DIR)/configure' \
        $(MXE_CONFIGURE_OPTS) \
        --disable-rpath \
        --without-icu \
        --without-readline \
        --with-ssl=openssl \
        --with-system-tzdata=/dev/null \
        LIBS="-lsecur32 `'$(TARGET)-pkg-config' openssl pthreads --libs`"

    MXE_BUILD_SHARED=$(BUILD_SHARED) $(MAKE) MAKELEVEL=0 -C '$(BUILD_DIR)/src/interfaces/libpq' -j '$(JOBS)' install
    MXE_BUILD_SHARED=$(BUILD_SHARED) $(MAKE) MAKELEVEL=0 -C '$(BUILD_DIR)/src/port'             -j '$(JOBS)' install
    MXE_BUILD_SHARED=$(BUILD_SHARED) $(MAKE) MAKELEVEL=0 -C '$(BUILD_DIR)/src/common'           -j '$(JOBS)' install
    MXE_BUILD_SHARED=$(BUILD_SHARED) $(MAKE) MAKELEVEL=0 -C '$(BUILD_DIR)/src/bin/psql'         -j '$(JOBS)' install
    $(INSTALL) -m644 '$(BUILD_DIR)/src/include/pg_config.h'        '$(PREFIX)/$(TARGET)/include/'
    $(INSTALL) -m644 '$(BUILD_DIR)/src/include/pg_config_os.h'     '$(PREFIX)/$(TARGET)/include/'
    $(INSTALL) -m644 '$(SOURCE_DIR)/src/include/pg_config_manual.h' '$(PREFIX)/$(TARGET)/include/'
    $(INSTALL) -m644 '$(SOURCE_DIR)/src/include/postgres_ext.h'    '$(PREFIX)/$(TARGET)/include/'
    $(INSTALL) -d    '$(PREFIX)/$(TARGET)/include/libpq'
    $(INSTALL) -m644 '$(SOURCE_DIR)'/src/include/libpq/*           '$(PREFIX)/$(TARGET)/include/libpq/'

    # Build a native pg_config.
    mkdir -p '$(BUILD_DIR).native'
    cd '$(BUILD_DIR).native' && '$(SOURCE_DIR)/configure' \
        --prefix='$(PREFIX)/$(TARGET)' \
        --disable-shared \
        --disable-rpath \
        --without-icu \
        --without-readline \
        --without-zlib \
        --with-system-tzdata=/dev/null
    $(MAKE) MAKELEVEL=0 -C '$(BUILD_DIR).native/src/port'          -j 1
    $(MAKE) MAKELEVEL=0 -C '$(BUILD_DIR).native/src/bin/pg_config' -j 1 install
    ln -sf '$(PREFIX)/$(TARGET)/bin/pg_config' '$(PREFIX)/bin/$(TARGET)-pg_config'
endef
