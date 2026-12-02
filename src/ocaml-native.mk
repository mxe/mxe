# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := ocaml-native
$(PKG)_WEBSITE  := https://ocaml.org/
$(PKG)_DESCR    := ocaml
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 5.5.2
$(PKG)_CHECKSUM := bb3ffef5e4fce4f04915b9f254f570663311e1f227fd669aa87a5ef7de9a1523
$(PKG)_SUBDIR   := ocaml-$($(PKG)_VERSION)
$(PKG)_FILE     := ocaml-$($(PKG)_VERSION).tar.gz
$(PKG)_URL      := https://github.com/ocaml/ocaml/archive/refs/tags/$($(PKG)_VERSION).tar.gz
$(PKG)_DEPS     := cc

$(PKG)_GH_CONF := ocaml/ocaml/tags,,,[a-z]

define $(PKG)_BUILD
    cd '$(1)' && ./configure \
        --prefix='$(PREFIX)/$(TARGET)' \
        --bindir='$(PREFIX)/$(TARGET)/bin/ocaml-native' \
        --libdir='$(PREFIX)/$(TARGET)/lib/ocaml-native' \
        --disable-shared
    $(MAKE) -C '$(1)' -j '$(JOBS)' world.opt
    $(MAKE) -C '$(1)' -j 1 install
    # Rename/copy binaries to target-binary
    for f in ocamldoc ocamllex ocamlyacc ocamldep ocamlprof; do \
        [ -f '$(PREFIX)/$(TARGET)/bin/ocaml-native/'"$$f" ] && \
        cp -f '$(PREFIX)/$(TARGET)/bin/ocaml-native/'"$$f" '$(PREFIX)/bin/$(TARGET)-'"$$f"; \
    done
    # test will be done once cross ocamlopt is built in package ocaml-core
endef

$(PKG)_BUILD_i686-w64-mingw32 =
