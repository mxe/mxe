# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := ocaml-core
$(PKG)_WEBSITE  := https://ocaml.org/
$(PKG)_DESCR    := ocaml
$(PKG)_IGNORE    = $(ocaml-native_IGNORE)
$(PKG)_VERSION   = $(ocaml-native_VERSION)
$(PKG)_CHECKSUM  = $(ocaml-native_CHECKSUM)
$(PKG)_SUBDIR    = $(ocaml-native_SUBDIR)
$(PKG)_FILE      = $(ocaml-native_FILE)
$(PKG)_URL       = $(ocaml-native_URL)
$(PKG)_URL_2     = $(ocaml-native_URL_2)
$(PKG)_DEPS     := cc ocaml-flexdll ocaml-native
$(PKG)_PATCHES  :=

define $(PKG)_UPDATE
    echo $(ocaml-native_VERSION)
endef

define $(PKG)_BUILD
    $(if $(BUILD_SHARED),$(SED) -i 's|-l:libpthread\.a|-lpthread|g' '$(1)/configure')
    cd '$(1)' && \
        PATH='$(PREFIX)/$(TARGET)/bin/ocaml-native:$(PREFIX)/$(TARGET)/bin:$(PREFIX)/bin:$(PATH)' \
        ./configure \
            --build='$(BUILD)' \
            --target='$(TARGET)' \
            --prefix='$(PREFIX)/$(TARGET)' \
            --bindir='$(PREFIX)/$(TARGET)/bin/ocaml-cross' \
            --libdir='$(PREFIX)/$(TARGET)/lib/ocaml' \
            --enable-systhreads \
            flexlink='$(PREFIX)/$(TARGET)/bin/flexlink'

    PATH='$(PREFIX)/$(TARGET)/bin/ocaml-native:$(PREFIX)/$(TARGET)/bin:$(PREFIX)/bin:$(PATH)' \
    $(MAKE) -C '$(1)' -j '$(JOBS)' crossopt

    PATH='$(PREFIX)/$(TARGET)/bin/ocaml-native:$(PREFIX)/$(TARGET)/bin:$(PREFIX)/bin:$(PATH)' \
    $(MAKE) -C '$(1)' -j 1 installcross

    for f in ocaml ocamlc ocamlc.opt ocamlopt ocamlopt.opt ocamlcp ocamlmklib ocamlmktop ocamldep ocamldep.opt ocamlprof ocamllex ocamllex.opt ocamlyacc; do \
        tool=''; \
        for cand in "$$f.opt.exe" "$$f.exe" "$$f.opt" "$$f"; do \
            if [ ! -L '$(PREFIX)/$(TARGET)/bin/ocaml-cross/'"$$cand" ] && [ -x '$(PREFIX)/$(TARGET)/bin/ocaml-cross/'"$$cand" ]; then \
                tool="$$cand"; \
                break; \
            fi; \
        done; \
        if [ -n "$$tool" ]; then \
            if [ "$$tool" != "$$f" ]; then \
                ln -sf "$$tool" '$(PREFIX)/$(TARGET)/bin/ocaml-cross/'"$$f"; \
            fi; \
            (echo '#!/bin/sh'; \
             echo 'export PATH="$(PREFIX)/$(TARGET)/bin/ocaml-cross:$(PREFIX)/$(TARGET)/bin/ocaml-native:$(PREFIX)/$(TARGET)/bin:$(PREFIX)/bin:$$PATH"'; \
             echo 'exec "$(PREFIX)/$(TARGET)/bin/ocaml-cross/'"$$tool"'" "$$@"') \
                > '$(PREFIX)/bin/$(TARGET)-'"$$f"; \
            chmod 0755 '$(PREFIX)/bin/$(TARGET)-'"$$f"; \
            ln -sf '$(PREFIX)/bin/$(TARGET)-'"$$f" '$(PREFIX)/$(TARGET)/bin/'"$$f"; \
        fi; \
    done

    mkdir -p '$(PREFIX)/$(TARGET)/lib/ocaml/stublibs'
    (echo '$(PREFIX)/$(TARGET)/lib/ocaml/stublibs'; \
     echo '$(PREFIX)/$(TARGET)/lib/ocaml') > '$(PREFIX)/$(TARGET)/lib/ocaml/ld.conf'

    # test cross ocamlopt
    '$(TARGET)-ocamlopt' -version
    cp '$(TEST_FILE)' '$(1)/test.ml'
    cd '$(1)' && '$(TARGET)-ocamlopt' -o test.exe test.ml
endef

$(PKG)_BUILD_i686-w64-mingw32 =
