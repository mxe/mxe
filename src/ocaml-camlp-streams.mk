# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := ocaml-camlp-streams
$(PKG)_WEBSITE  := https://github.com/ocaml/camlp-streams
$(PKG)_DESCR    := Stream and Genlex compatibility library for OCaml 5
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 5.0.1
$(PKG)_CHECKSUM := ad71f62406e9bb4e7fb5d4593ede2af6c68f8b0d96f25574446e142c3eb0d9a4
$(PKG)_SUBDIR   := camlp-streams-$($(PKG)_VERSION)
$(PKG)_FILE     := camlp-streams-$($(PKG)_VERSION).tar.gz
$(PKG)_URL      := https://github.com/ocaml/camlp-streams/archive/refs/tags/v$($(PKG)_VERSION).tar.gz
$(PKG)_DEPS     := cc ocaml-findlib

$(PKG)_GH_CONF  := ocaml/camlp-streams/tags,v

define $(PKG)_BUILD
    cd '$(1)/src' && \
        '$(TARGET)-ocamlc' -c stream.mli && \
        '$(TARGET)-ocamlc' -c stream.ml && \
        '$(TARGET)-ocamlc' -c genlex.mli && \
        '$(TARGET)-ocamlc' -c genlex.ml && \
        '$(TARGET)-ocamlc' -a -o camlp_streams.cma stream.cmo genlex.cmo && \
        '$(TARGET)-ocamlopt' -c stream.ml && \
        '$(TARGET)-ocamlopt' -c genlex.ml && \
        '$(TARGET)-ocamlopt' -a -o camlp_streams.cmxa stream.cmx genlex.cmx && \
        (echo 'version="$($(PKG)_VERSION)"'; \
         echo 'description="The Stream and Genlex libraries for use with Camlp4 and Camlp5"'; \
         echo 'archive(byte) = "camlp_streams.cma"'; \
         echo 'archive(native) = "camlp_streams.cmxa"') > META
    '$(TARGET)-ocamlfind' remove camlp-streams || true
    cd '$(1)/src' && '$(TARGET)-ocamlfind' install camlp-streams META \
        camlp_streams.cma camlp_streams.cmxa camlp_streams.a \
        stream.mli stream.cmi stream.cmx \
        genlex.mli genlex.cmi genlex.cmx
endef

$(PKG)_BUILD_i686-w64-mingw32 =
