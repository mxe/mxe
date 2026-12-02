# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := ocaml-lablgtk2
$(PKG)_WEBSITE  := https://github.com/garrigue/lablgtk
$(PKG)_DESCR    := lablgtk2
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 2.18.14
$(PKG)_CHECKSUM := b3b746d4aa8a2bf7d63b1eca9f5319aac0c1888c5c54cf0581f8d895fd78c277
$(PKG)_SUBDIR   := lablgtk-$($(PKG)_VERSION)
$(PKG)_FILE     := lablgtk-$($(PKG)_VERSION).tar.gz
$(PKG)_URL      := https://github.com/garrigue/lablgtk/archive/refs/tags/$($(PKG)_VERSION).tar.gz
$(PKG)_DEPS     := cc gtk2 gtkglarea gtksourceview libglade ocaml-camlp-streams ocaml-findlib ocaml-lablgl

$(PKG)_GH_CONF := garrigue/lablgtk/tags,,,^3

define $(PKG)_BUILD
    cd '$(1)' && PATH='$(PREFIX)/$(TARGET)/bin/ocaml-native:$(PATH)' ./configure \
        --host='$(TARGET)' \
        --build='$(BUILD)' \
        --prefix='$(PREFIX)/$(TARGET)' \
        --disable-gtktest \
        CC='$(TARGET)-gcc' \
        PKG_CONFIG='$(PREFIX)/bin/$(TARGET)-pkg-config' \
        CAMLC='$(TARGET)-ocamlc' \
        CAMLOPT='$(TARGET)-ocamlopt' \
        OCAMLCDOTOPT='$(TARGET)-ocamlc' \
        OCAMLOPTDOTOPT='$(TARGET)-ocamlopt' \
        OCAMLFIND='$(TARGET)-ocamlfind' \
        OCAMLDEP='$(TARGET)-ocamldep' \
        OCAMLMKLIB='$(TARGET)-ocamlmklib' \
        OCAMLMKTOP='$(TARGET)-ocamlmktop'
    $(SED) -i 's,CAMLWIN32=no,CAMLWIN32=yes,' '$(1)/config.make'
    $(SED) -i 's,EXE=,EXE=.exe,' '$(1)/config.make'
    $(SED) -i 's,XS=.so,XS=.dll,' '$(1)/config.make'
    $(SED) -i 's,FINDLIBDIR=,FINDLIBDIR=$(PREFIX)/$(TARGET)/lib/ocaml,' '$(1)/config.make'
    $(SED) -i 's,-Wl\,-luuid,-luuid,g; /LIBS/s,-pthread,-lpthread,g' '$(1)/config.make'
    $(SED) -i 's,\$$(LINKER) \$$(STREAMSLINK) -o \$$@ \$$<,$(PREFIX)/$(TARGET)/bin/ocaml-native/ocamlc \$$(STREAMSLINK) -o \$$@ \$$<,' '$(1)/src/Makefile'
    PATH='$(PREFIX)/$(TARGET)/bin/ocaml-native:$(PATH)' \
    $(MAKE) -C '$(1)/src' -j 1 build.ml lablgtkopt
    rm -rf '$(PREFIX)/$(TARGET)/lib/ocaml/lablgtk2'
    cd '$(1)/src' && '$(TARGET)-ocamlfind' install lablgtk2 ../META \
        `find . -maxdepth 1 -name '*.cmxa' -o -name '*.cma' -o -name '*.cmxs' -o -name '*.a' -o -name '*.o' -o -name '*.cmi' -o -name '*.cmx' -o -name '*.mli' -o -name '*.h'`

    # test
    cp '$(TEST_FILE)' '$(1)/test-$(PKG).ml'
    '$(TARGET)-ocamlfind' opt -linkpkg \
        -package lablgtk2.gl \
        -o '$(PREFIX)/$(TARGET)/bin/test-$(PKG).exe' \
        '$(1)/test-$(PKG).ml'
endef

$(PKG)_BUILD_i686-w64-mingw32 =
