# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := ocaml-flexdll
$(PKG)_WEBSITE  := https://github.com/ocaml/flexdll
$(PKG)_DESCR    := flexdll
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 0.44
$(PKG)_CHECKSUM := b7c6a92286f1f3065324d51083dcb16eec436a4e6e3b8df7cf836b6d7a8b9491
$(PKG)_SUBDIR   := flexdll-$($(PKG)_VERSION)
$(PKG)_FILE     := flexdll-$($(PKG)_VERSION).tar.gz
$(PKG)_URL      := https://github.com/ocaml/flexdll/archive/refs/tags/$($(PKG)_VERSION).tar.gz
$(PKG)_DEPS     := cc ocaml-native

$(PKG)_GH_CONF := ocaml/flexdll/tags

define $(PKG)_BUILD
    PATH='$(PREFIX)/$(TARGET)/bin/ocaml-native:$(PATH)' \
    $(MAKE) -C '$(1)' -j '$(JOBS)' \
        CHAINS=mingw64 \
        MSVC_DETECT=0 \
        RES= \
        LINKFLAGS= \
        MINGW64_PREFIX='$(TARGET)-' \
        OCAMLOPT='$(PREFIX)/$(TARGET)/bin/ocaml-native/ocamlopt' \
        all
    mkdir -p '$(PREFIX)/$(TARGET)/lib/ocaml/flexdll'
    cd '$(1)' && mv flexlink.exe flexlink
    cd '$(1)' && $(INSTALL) -m 0755 flexdll.h '$(PREFIX)/$(TARGET)/include'
    cd '$(1)' && $(INSTALL) -m 0755 flexlink flexdll_mingw64.o \
        flexdll_initer_mingw64.o \
        '$(PREFIX)/$(TARGET)/lib/ocaml/flexdll'
    # create flexdll scripts
    (echo '#!/bin/sh'; \
     echo 'FLEXDIR="$(PREFIX)/$(TARGET)/lib/ocaml/flexdll" exec '$(PREFIX)/$(TARGET)/lib/ocaml/flexdll/flexlink' -I $(PREFIX)/$(TARGET)/lib -chain mingw64 -nocygpath "$$@"') \
            > '$(PREFIX)/bin/$(TARGET)-flexlink'
    chmod 0755 '$(PREFIX)/bin/$(TARGET)-flexlink'
    mkdir -p '$(PREFIX)/$(TARGET)/bin'
    ln -sf '$(PREFIX)/bin/$(TARGET)-flexlink' '$(PREFIX)/$(TARGET)/bin/flexlink'

    echo "testing flexlink..."
    $(MAKE) -C '$(1)/test' -j '$(JOBS)' dump.exe plug1.dll plug2.dll CC=$(TARGET)-gcc O=o FLEXLINK=$(TARGET)-flexlink
    #works if wine is installed :
    #cd '$(1)/test' && ./dump.exe plug1.dll plug2.dll
endef

$(PKG)_BUILD_i686-w64-mingw32 =
