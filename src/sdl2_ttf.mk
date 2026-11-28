# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := sdl2_ttf
$(PKG)_WEBSITE  := https://www.libsdl.org/
$(PKG)_DESCR    := SDL2_ttf
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 2.24.0
$(PKG)_CHECKSUM := 2c45241a56203a59d66ec6b4eae9457e5675fc609376566a257391fd29d341a2
$(PKG)_GH_CONF  := libsdl-org/SDL_ttf/releases,release-
$(PKG)_DEPS     := cc freetype harfbuzz sdl2

define $(PKG)_UPDATE
    git ls-remote --tags 'https://github.com/libsdl-org/SDL_ttf.git' | \
    $(SED) -n 's#.*refs/tags/release-\(2\.[0-9.]*\)$$#\1#p' | \
    $(SORT) -V | \
    tail -1
endef

define $(PKG)_BUILD
    echo 'Requires.private: harfbuzz freetype2' >> '$(1)/SDL2_ttf.pc.in'
    cd '$(1)' && ./configure \
        $(MXE_CONFIGURE_OPTS) \
        --with-sdl-prefix='$(PREFIX)/$(TARGET)' \
        --disable-sdltest \
        --with-freetype-prefix='$(PREFIX)/$(TARGET)' \
        --disable-freetype-builtin \
        --disable-harfbuzz-builtin
    $(MAKE) -C '$(1)' -j '$(JOBS)' install bin_PROGRAMS= sbin_PROGRAMS= noinst_PROGRAMS=
endef

