# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := ocaml-lablgl
$(PKG)_WEBSITE  := https://github.com/garrigue/lablgl
$(PKG)_DESCR    := lablgl
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 1.07
$(PKG)_CHECKSUM := 845477ed8d5aeaad63907a9edfc1d8f8d62b932c6e37a32502926ee402a6271f
$(PKG)_GH_CONF  := garrigue/lablgl/tags,v
$(PKG)_DEPS     := cc gtkglarea ocaml-findlib

define $(PKG)_BUILD
    (echo 'CAMLC = $(TARGET)-ocamlc'; \
     echo 'CAMLOPT = $(TARGET)-ocamlopt'; \
     echo 'BINDIR = $(PREFIX)/$(TARGET)/bin'; \
     echo 'GLINCLUDES = -DHAS_GLEXT_H -DGL_GLEXT_PROTOTYPES -DGLU_VERSION_1_3 -I$(PREFIX)/$(TARGET)/include'; \
     echo 'GLLIBS = -lglu32 -lopengl32'; \
     echo 'RANLIB = $(TARGET)-ranlib'; \
     echo 'TOOLCHAIN = unix'; \
     echo 'XB ='; \
     echo 'XE ='; \
     echo 'XS ='; \
     echo 'MKLIB = $(TARGET)-ar rcs '; \
     echo 'MKDLL = $(TARGET)-ocamlmklib -ocamlc $(TARGET)-ocamlc -ocamlopt $(TARGET)-ocamlopt -o '; \
     echo 'LIBDIR = $(PREFIX)/$(TARGET)/lib/ocaml'; \
     echo 'DLLDIR = $(PREFIX)/$(TARGET)/lib/ocaml/stublibs'; \
     echo 'INSTALLDIR = $(PREFIX)/$(TARGET)/lib/ocaml/lablGL'; \
     echo 'OCAMLDLL ='; \
     echo 'LIBRARIAN = $(TARGET)-ocamlmklib -ocamlc $(TARGET)-ocamlc -ocamlopt $(TARGET)-ocamlopt'; \
     echo 'VAR2DEF = $(1)/src/var2def'; \
     echo 'VAR2SWITCH = $(1)/src/var2switch') \
     > '$(1)/Makefile.config'
    '$(PREFIX)/$(TARGET)/bin/ocaml-native/ocamlc' -w -3 '$(1)/src/var2def.ml' -o '$(1)/src/var2def'
    '$(PREFIX)/$(TARGET)/bin/ocaml-native/ocamlc' -w -3 '$(1)/src/var2switch.ml' -o '$(1)/src/var2switch'
    $(SED) -i 's,\$$(OCAMLFIND) \$$(COMPILER) .*,,' '$(1)/src/Makefile'
    $(SED) -i 's,\$$(OCAMLFIND) \$$(LINKER) .*,true,' '$(1)/src/Makefile'
    PATH='$(PREFIX)/$(TARGET)/bin/ocaml-native:$(PATH)' \
    $(MAKE) -C '$(1)' -j 1 lib libopt install
    (echo 'version="$($(PKG)_VERSION)"'; \
     echo 'directory="+lablGL"'; \
     echo 'archive(byte) = "lablgl.cma"'; \
     echo 'archive(native) = "lablgl.cmxa"') \
     > '$(PREFIX)/$(TARGET)/lib/ocaml/lablGL/META'
endef

$(PKG)_BUILD_i686-w64-mingw32 =
