# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := ocaml-findlib
$(PKG)_WEBSITE  := http://download.camlcity.org/
$(PKG)_DESCR    := findlib
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 1.9.8
$(PKG)_CHECKSUM := 662c910f774e9fee3a19c4e057f380581ab2fc4ee52da4761304ac9c31b8869d
$(PKG)_SUBDIR   := findlib-$($(PKG)_VERSION)
$(PKG)_FILE     := findlib-$($(PKG)_VERSION).tar.gz
$(PKG)_URL      := http://download.camlcity.org/download/$($(PKG)_FILE)
$(PKG)_DEPS     := cc ocaml-core

define $(PKG)_UPDATE
    $(WGET) -q -O- 'http://download.camlcity.org/download' | \
    $(SED) -n 's,.*findlib-\([0-9][^>]*\)\.tar.*,\1,ip' | \
    $(SORT) | \
    tail -1
endef

define $(PKG)_BUILD
    cd '$(1)' && \
        PATH='$(PREFIX)/$(TARGET)/bin/ocaml-native:$(PREFIX)/$(TARGET)/lib/ocaml/flexdll:$(PREFIX)/bin:$(PATH)' \
        ./configure \
            -config '$(PREFIX)/$(TARGET)/etc/findlib.conf' \
            -bindir '$(PREFIX)/$(TARGET)/bin' \
            -sitelib '$(PREFIX)/$(TARGET)/lib/ocaml' \
            -mandir '$(PREFIX)/$(TARGET)/share/man' \
            -with-toolbox \
            -no-topfind

    # no-topfind because it wants to be installed in /usr/bin, and creates blocking
    # error
    $(MAKE) -C '$(1)' -j '$(JOBS)' PATH='$(PREFIX)/$(TARGET)/bin/ocaml-native:$(PREFIX)/$(TARGET)/lib/ocaml/flexdll:$(PREFIX)/bin:$(PATH)' all
    $(MAKE) -C '$(1)' -j '$(JOBS)' PATH='$(PREFIX)/$(TARGET)/bin/ocaml-native:$(PREFIX)/$(TARGET)/lib/ocaml/flexdll:$(PREFIX)/bin:$(PATH)' opt

    # Install findlib
    $(MAKE) -C '$(1)' -j 1 install
    cp -f '$(PREFIX)/$(TARGET)/bin/ocamlfind' '$(PREFIX)/bin/$(TARGET)-ocamlfind'
    # Override etc/findlib.conf with our own version
    (echo 'stdlib="$(PREFIX)/$(TARGET)/lib/ocaml"'; \
     echo 'ldconf="$(PREFIX)/$(TARGET)/lib/ocaml/ld.conf"'; \
     echo 'destdir="$(PREFIX)/$(TARGET)/lib/ocaml"'; \
     echo 'path="$(PREFIX)/$(TARGET)/lib/ocaml"'; \
     echo 'ocamlc="$(TARGET)-ocamlc"'; \
     echo 'ocamlopt="$(TARGET)-ocamlopt"'; \
     echo 'ocamldep="$(TARGET)-ocamldep"') \
     > '$(PREFIX)/$(TARGET)/etc/findlib.conf'

    # test
    cp '$(TEST_FILE)' '$(1)/test-$(PKG).ml'
    '$(TARGET)-ocamlfind' opt \
        -o '$(PREFIX)/$(TARGET)/bin/test-$(PKG).exe' \
        '$(1)/test-$(PKG).ml'
endef

$(PKG)_BUILD_i686-w64-mingw32 =
