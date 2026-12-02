# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := gd
$(PKG)_WEBSITE  := https://libgd.github.io/
$(PKG)_DESCR    := GD  (without support for xpm)
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 2.3.3
$(PKG)_CHECKSUM := 3fe822ece20796060af63b7c60acb151e5844204d289da0ce08f8fdf131e5a61
$(PKG)_SUBDIR   := libgd-$($(PKG)_VERSION)
$(PKG)_FILE     := libgd-$($(PKG)_VERSION).tar.xz
$(PKG)_URL      := https://github.com/libgd/libgd/releases/download/gd-$($(PKG)_VERSION)/$($(PKG)_FILE)
$(PKG)_DEPS     := cc fontconfig freetype jpeg libpng libwebp pthreads tiff

$(PKG)_GH_CONF := libgd/libgd/releases,gd-

define $(PKG)_BUILD
    $(if $(BUILD_STATIC), $(SED) -i 's|Cflags: -I$${includedir}|Cflags: -I$${includedir} -DNONDLL -DBGDWIN32|' '$(1)/config/gdlib.pc.in')
    cd '$(1)' && ./configure \
        $(MXE_CONFIGURE_OPTS) \
        --with-freetype='$(PREFIX)/$(TARGET)' \
        --without-x \
        CFLAGS=$(if $(BUILD_STATIC),'-DNONDLL -DBGDWIN32')
    $(MAKE) -C '$(1)' -j '$(JOBS)' install bin_PROGRAMS= sbin_PROGRAMS= noinst_PROGRAMS=

    '$(TARGET)-gcc' \
        -W -Wall -Werror -ansi -pedantic \
        '$(TEST_FILE)' -o '$(PREFIX)/$(TARGET)/bin/test-gd.exe' \
        `'$(TARGET)-pkg-config' gdlib --cflags --libs $(if $(BUILD_STATIC),--static)`
endef
