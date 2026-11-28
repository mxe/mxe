# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := sdl2_net
$(PKG)_WEBSITE  := https://www.libsdl.org/
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 2.4.0
$(PKG)_CHECKSUM := 0d26aa8c945644b39e1b3cd21b692ed1332eba2bdc623a383bfbc4b2be6e76d3
$(PKG)_GH_CONF  := libsdl-org/SDL_net/releases,release-
$(PKG)_DEPS     := cc sdl2

define $(PKG)_UPDATE
    git ls-remote --tags 'https://github.com/libsdl-org/SDL_net.git' | \
    $(SED) -n 's#.*refs/tags/release-\(2\.[0-9.]*\)$$#\1#p' | \
    $(SORT) -V | \
    tail -1
endef

define $(PKG)_BUILD
    cd '$(1)' && ./configure \
        $(MXE_CONFIGURE_OPTS) \
        --with-sdl-prefix='$(PREFIX)/$(TARGET)' \
        --disable-sdltest \
        --disable-gui
    $(MAKE) -C '$(1)' -j '$(JOBS)' install bin_PROGRAMS= sbin_PROGRAMS= noinst_PROGRAMS=

    '$(TARGET)-gcc' \
        -W -Wall -Werror -std=c99 -pedantic \
        '$(TEST_FILE)' -o '$(PREFIX)/$(TARGET)/bin/test-sdl2_net.exe' \
        `'$(TARGET)-pkg-config' SDL2_net --cflags --libs`
endef

