# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := ocaml-camlimages
$(PKG)_WEBSITE  := https://gitlab.com/camlspotter/camlimages
$(PKG)_DESCR    := camlimages
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 5.0.5
$(PKG)_CHECKSUM := c98280a23a28e1be145b7a5e47b6474b85be69c8e75dbc2b9ef0e85233c05d62
$(PKG)_SUBDIR   := camlimages-$($(PKG)_VERSION)
$(PKG)_FILE     := camlimages-$($(PKG)_VERSION).tar.gz
$(PKG)_URL      := https://gitlab.com/camlspotter/camlimages/-/archive/$($(PKG)_VERSION)/$($(PKG)_FILE)
$(PKG)_DEPS     := cc freetype giflib jpeg libpng ocaml-findlib ocaml-lablgtk2 tiff

define $(PKG)_UPDATE
    git ls-remote --tags 'https://gitlab.com/camlspotter/camlimages.git' | \
    $(SED) -n 's,.*refs/tags/v\?\([0-9]\+\.[0-9.]\+\)$$,\1,p' | \
    $(SORT) -V | \
    tail -1
endef

define $(PKG)_BUILD
    # Generate config/config.h and core/camlimages.ml without dune/cppo
    printf '%s\n' \
        '#define HAS_GIF 1' \
        '#define BOOL_GIF "true"' \
        '#define HAS_PNG 1' \
        '#define BOOL_PNG "true"' \
        '#define HAS_JPEG 1' \
        '#define BOOL_JPEG "true"' \
        '#define HAS_TIFF 1' \
        '#define BOOL_TIFF "true"' \
        '#define HAS_FREETYPE 1' \
        '#define BOOL_FREETYPE "true"' \
        '#define BOOL_GHOSTSCRIPT "false"' \
        '#define BOOL_XPM "false"' \
        '#define BOOL_EXIF "false"' \
        '#define HAS_LABLGTK2 1' \
        > '$(1)/config/config.h'

    printf '%s\n' \
        'let version = "$($(PKG)_VERSION)"' \
        'let lib_gif = true' \
        'let lib_png = true' \
        'let lib_jpeg = true' \
        'let lib_tiff = true' \
        'let lib_freetype = true' \
        'let lib_ps = false' \
        'let lib_xpm = false' \
        'let lib_exif = false' \
        'let path_rgb_txt = None' \
        'let path_gs = None' \
        'let lib_ppm = true' \
        'let lib_bmp = true' \
        'let lib_xvthumb = true' \
        'let word_size = Sys.word_size / 8' \
        > '$(1)/core/camlimages.ml'
    rm -f '$(1)/core/camlimages.cppo.ml'

    # Build sub-libraries without dune (core, format C-bindings, lablgtk2)
    set -e; \
    CC_FLAGS='-std=gnu17 -O2 -I$(1)/config -I$(1)/include -I$(PREFIX)/$(TARGET)/lib/ocaml -Wno-error=implicit-function-declaration -Wno-error=incompatible-pointer-types -Wno-error=int-conversion -Wno-error=return-mismatch'; \
    build_subdir() { \
        dir="$$1"; \
        inc="$$2"; \
        pc="$$3"; \
        extra_libs="$$4"; \
        cd "$(1)/$$dir"; \
        dep_cflags=""; \
        dep_libs="$$extra_libs"; \
        if [ -n "$$pc" ]; then \
            dep_cflags="`'$(PREFIX)/bin/$(TARGET)-pkg-config' --cflags $$pc`"; \
            dep_libs="`'$(PREFIX)/bin/$(TARGET)-pkg-config' --libs $$pc | $(SED) 's,-pthread,-lpthread,g; s,-Wl\,[^ ]*,,g'` $$dep_libs"; \
        fi; \
        c_objs=""; \
        for cf in `ls *.c 2>/dev/null || true`; do \
            obj="$${cf%.c}.o"; \
            '$(TARGET)-gcc' $$CC_FLAGS $$dep_cflags -c "$$cf" -o "$$obj"; \
            c_objs="$$c_objs $$obj"; \
        done; \
        mlis=`ls *.mli 2>/dev/null || true`; \
        mls=`'$(TARGET)-ocamldep' -sort *.ml`; \
        cmis=""; cmos=""; cmxs=""; \
        for ml in $$mls; do \
            base="$${ml%.ml}"; \
            cmos="$$cmos $$base.cmo"; \
            cmxs="$$cmxs $$base.cmx"; \
        done; \
        for mli in $$mlis; do \
            base="$${mli%.mli}"; \
            cmis="$$cmis $$base.cmi"; \
        done; \
        '$(TARGET)-ocamldep' $$inc $$mlis $$mls > .depend; \
        printf '%s\n' \
            "CAMLC = $(TARGET)-ocamlc -w -3 -w -37 $$inc" \
            "CAMLOPT = $(TARGET)-ocamlopt -w -3 -w -37 $$inc" \
            "all: $$cmis $$cmos $$cmxs" \
            "%.cmi: %.mli" \
            "	\$$(CAMLC) -c \$$<" \
            "%.cmo: %.ml" \
            "	\$$(CAMLC) -c \$$<" \
            "%.cmx: %.ml" \
            "	\$$(CAMLOPT) -c \$$<" \
            "-include .depend" \
            > mxe.mk; \
        $(MAKE) -f mxe.mk -j 1 all; \
        lib="camlimages_$$dir"; \
        if [ -n "$$c_objs" ]; then \
            '$(TARGET)-ocamlmklib' -o "$$lib" -oc "$$lib" -linkall $$c_objs $$dep_libs; \
            '$(TARGET)-ocamlmklib' -o "$$lib" -oc "$$lib" -linkall $$cmos $$dep_libs; \
            '$(TARGET)-ocamlmklib' -o "$$lib" -oc "$$lib" -linkall $$cmxs $$dep_libs; \
        else \
            '$(TARGET)-ocamlc' -a -linkall -o "$$lib.cma" $$cmos; \
            '$(TARGET)-ocamlopt' -a -linkall -o "$$lib.cmxa" $$cmxs; \
        fi; \
    }; \
    build_subdir core "" "" ""; \
    build_subdir gif "-I $(1)/core" "" "-lgif"; \
    build_subdir jpeg "-I $(1)/core" "libjpeg" ""; \
    build_subdir png "-I $(1)/core" "libpng" ""; \
    build_subdir tiff "-I $(1)/core" "libtiff-4" ""; \
    build_subdir freetype "-I $(1)/core" "freetype2" ""; \
    build_subdir lablgtk2 "-I $(1)/core -I $(PREFIX)/$(TARGET)/lib/ocaml/lablgtk2" "" ""

    # Prepare META and install via ocamlfind
    $(SED) \
        -e 's,@PACKAGE_VERSION@,$($(PKG)_VERSION),g' \
        -e 's,^requires = "camlimages.core",requires = "camlimages.core\, camlimages.all_formats\, camlimages.freetype\, camlimages.lablgtk2",' \
        -e '/package "all_formats"/,/)/s,requires = "camlimages.core\, unix",requires = "camlimages.gif\, camlimages.jpeg\, camlimages.png\, camlimages.tiff",' \
        -e '/^  archive(.*camlimages_all_formats/d' \
        -e 's, camlimages.graphics\,,,g' \
        '$(1)/src/META.in' > '$(1)/META'

    rm -rf '$(PREFIX)/$(TARGET)/lib/ocaml/camlimages'
    '$(TARGET)-ocamlfind' install camlimages '$(1)/META' \
        `find '$(1)/core' '$(1)/gif' '$(1)/jpeg' '$(1)/png' '$(1)/tiff' '$(1)/freetype' '$(1)/lablgtk2' -maxdepth 1 \
            \( -name '*.cma' -o -name '*.cmxa' -o -name '*.a' -o -name '*.cmi' -o -name '*.cmx' -o -name '*.mli' \)`

    # test
    cp '$(TEST_FILE)' '$(1)/test-$(PKG).ml'
    '$(TARGET)-ocamlfind' opt -linkpkg \
        -package camlimages \
        -o '$(PREFIX)/$(TARGET)/bin/test-$(PKG).exe' \
        '$(1)/test-$(PKG).ml'
endef

$(PKG)_BUILD_i686-w64-mingw32 =
