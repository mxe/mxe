# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := ocaml-xml-light
$(PKG)_WEBSITE  := https://github.com/ncannasse/xml-light
$(PKG)_DESCR    := xml-light
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 2.5
$(PKG)_CHECKSUM := 69b225564f610492c7c414edcab456967210278a519405a62f43f70469535d7f
$(PKG)_SUBDIR   := xml-light-$($(PKG)_VERSION)
$(PKG)_FILE     := xml-light-$($(PKG)_VERSION).tar.gz
$(PKG)_URL      := https://github.com/ncannasse/xml-light/archive/refs/tags/$($(PKG)_VERSION).tar.gz
$(PKG)_DEPS     := cc ocaml-findlib

$(PKG)_GH_CONF := ncannasse/xml-light/tags

define $(PKG)_BUILD
    cd '$(1)/src' && \
        '$(PREFIX)/$(TARGET)/bin/ocaml-native/ocamlyacc' xml_parser.mly && \
        '$(PREFIX)/$(TARGET)/bin/ocaml-native/ocamllex' xml_lexer.mll && \
        mlis=`ls *.mli` && \
        mls=`'$(TARGET)-ocamldep' -sort *.ml` && \
        cmis="" && cmos="" && cmxs="" && \
        for mli in $$mlis; do cmis="$$cmis $${mli%.mli}.cmi"; done && \
        for ml in $$mls; do cmos="$$cmos $${ml%.ml}.cmo"; cmxs="$$cmxs $${ml%.ml}.cmx"; done && \
        '$(TARGET)-ocamldep' $$mlis $$mls > .depend && \
        printf '%s\n' \
            "CAMLC = $(TARGET)-ocamlc -w -A" \
            "CAMLOPT = $(TARGET)-ocamlopt -w -A" \
            "all: $$cmis $$cmos $$cmxs" \
            "%.cmi: %.mli" \
            "	\$$(CAMLC) -c \$$<" \
            "%.cmo: %.ml" \
            "	\$$(CAMLC) -c \$$<" \
            "%.cmx: %.ml" \
            "	\$$(CAMLOPT) -c \$$<" \
            "-include .depend" \
            > mxe.mk && \
        $(MAKE) -f mxe.mk -j 1 all && \
        '$(TARGET)-ocamlc' -a -o xml-light.cma $$cmos && \
        '$(TARGET)-ocamlopt' -a -o xml-light.cmxa $$cmxs && \
        '$(TARGET)-ocamlopt' -shared -linkall -o xml-light.cmxs xml-light.cmxa
    printf '%s\n' \
        'version="$($(PKG)_VERSION)"' \
        'archive(byte)="xml-light.cma"' \
        'archive(native)="xml-light.cmxa"' \
        'archive(native,plugin)="xml-light.cmxs"' \
        > '$(1)/src/META'
    $(TARGET)-ocamlfind remove xml-light || true
    cd '$(1)/src' && '$(TARGET)-ocamlfind' install xml-light META \
        `find . -maxdepth 1 \( -name '*.cma' -o -name '*.cmxa' -o -name '*.cmxs' -o -name '*.a' -o -name '*.cmi' -o -name '*.cmx' -o -name '*.mli' \)`

    # test
    '$(TARGET)-ocamlfind' opt -linkpkg \
        -package xml-light \
        -o '$(PREFIX)/$(TARGET)/bin/test-$(PKG).exe' \
        '$(1)/tests/test.ml'
endef

$(PKG)_BUILD_i686-w64-mingw32 =
