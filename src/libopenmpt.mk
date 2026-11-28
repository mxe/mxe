# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := libopenmpt
$(PKG)_WEBSITE  := https://lib.openmpt.org
$(PKG)_DESCR    := libopenmpt
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 0.8.10
$(PKG)_SUBDIR   := libopenmpt-$($(PKG)_VERSION)+release.autotools
$(PKG)_FILE     := libopenmpt-$($(PKG)_VERSION)+release.autotools.tar.gz
$(PKG)_URL      := https://lib.openmpt.org/files/libopenmpt/src/$($(PKG)_FILE)
$(PKG)_CHECKSUM := 976d259288c40cd285771f77d09eff3d02514511d5677ecfcfb53be5013317e2
$(PKG)_DEPS     := cc zlib mpg123 ogg vorbis flac libsndfile portaudio

define $(PKG)_UPDATE
    $(WGET) -q -O- 'https://lib.openmpt.org/files/libopenmpt/src/' | \
    $(SED) -n 's,.*libopenmpt-\([0-9][^>+]*\)+release\.autotools\.tar\.gz.*,\1,p' | \
    $(SORT) -V | \
    tail -1
endef

define $(PKG)_BUILD
    cd '$(BUILD_DIR)' && '$(SOURCE_DIR)/configure' \
        $(MXE_CONFIGURE_OPTS) \
        --disable-examples \
        --disable-openmpt123 \
        --with-zlib \
        --with-mpg123 \
        --with-ogg \
        --with-vorbis \
        --with-flac \
        --with-sndfile \
        --with-portaudio \
        --without-sdl \
        --without-sdl2
    $(MAKE) -C '$(BUILD_DIR)' -j '$(JOBS)'
    $(MAKE) -C '$(BUILD_DIR)' -j 1 install
endef
define $(PKG)_TEST
    $(TARGET)-gcc \
        -Werror -Wextra -Wall -pedantic \
        '$(TEST_FILE)' -o '$(PREFIX)/$(TARGET)/bin/test-libopenmpt.exe' \
        `$(TARGET)-pkg-config libopenmpt --cflags --libs`
endef