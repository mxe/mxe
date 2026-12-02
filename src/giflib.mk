# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := giflib
$(PKG)_WEBSITE  := https://sourceforge.net/projects/libungif/
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 6.1.3
$(PKG)_CHECKSUM := b65b66b99f0424b93525f987386f22fc5efb9da2bfc92ad4a532249aaffbab0e
$(PKG)_SUBDIR   := giflib-$($(PKG)_VERSION)
$(PKG)_FILE     := giflib-$($(PKG)_VERSION).tar.gz
$(PKG)_URL      := https://$(SOURCEFORGE_MIRROR)/project/giflib/giflib-$(word 1,$(subst ., ,$($(PKG)_VERSION))).x/$($(PKG)_FILE)
$(PKG)_DEPS     := cc

define $(PKG)_UPDATE
    $(WGET) -q -O- 'https://sourceforge.net/projects/giflib/rss?path=/' | \
    $(SED) -n 's,.*giflib-\([0-9][^>]*\)\.tar\..*,\1,p' | \
    head -1
endef

define $(PKG)_BUILD
    $(if $(BUILD_STATIC),
        $(MAKE) -C '$(SOURCE_DIR)' -j '$(JOBS)' static-lib \
            CC='$(TARGET)-gcc' \
            AR='$(TARGET)-ar' \
            CFLAGS='-O2 -std=gnu99 -Wall' \
            CPPFLAGS='-D_OPEN_BINARY'
        $(MAKE) -C '$(SOURCE_DIR)' -j 1 install-include install-static-lib \
            PREFIX='$(PREFIX)/$(TARGET)',
        $(MAKE) -C '$(SOURCE_DIR)' -j '$(JOBS)' libgif-7.dll \
            CC='$(TARGET)-gcc' \
            CFLAGS='-O2 -std=gnu99 -Wall' \
            CPPFLAGS='-D_OPEN_BINARY' \
            LIBGIFSO='libgif-7.dll' \
            LIBGIFSOMAJOR='libgif-7.dll' \
            LDFLAGS='-Wl,--out-implib,libgif.dll.a'
        $(MAKE) -C '$(SOURCE_DIR)' -j 1 install-include \
            PREFIX='$(PREFIX)/$(TARGET)'
        $(INSTALL) -d '$(PREFIX)/$(TARGET)/bin' '$(PREFIX)/$(TARGET)/lib'
        $(INSTALL) -m 755 '$(SOURCE_DIR)/libgif-7.dll' '$(PREFIX)/$(TARGET)/bin/'
        $(INSTALL) -m 644 '$(SOURCE_DIR)/libgif.dll.a' '$(PREFIX)/$(TARGET)/lib/'
    )

    echo '#include <gif_lib.h>' > '$(BUILD_DIR)/test-$(PKG).c'
    echo 'int main(void) { ColorMapObject *c = GifMakeMapObject(2, NULL); GifFreeMapObject(c); return 0; }' >> '$(BUILD_DIR)/test-$(PKG).c'
    '$(TARGET)-gcc' \
        -W -Wall -Werror \
        '$(BUILD_DIR)/test-$(PKG).c' -o '$(PREFIX)/$(TARGET)/bin/test-$(PKG).exe' \
        -lgif
endef
