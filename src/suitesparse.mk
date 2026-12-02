# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := suitesparse
$(PKG)_WEBSITE  := https://github.com/DrTimothyAldenDavis/SuiteSparse
$(PKG)_DESCR    := SuiteSparse
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 7.14.1
$(PKG)_CHECKSUM := 81e560e1f74546df139edb765b3f5bc865866da23062312ffe8fd821063c8397
$(PKG)_GH_CONF  := DrTimothyAldenDavis/SuiteSparse/tags,v
$(PKG)_SUBDIR   := SuiteSparse-$($(PKG)_VERSION)
$(PKG)_FILE     := SuiteSparse-$($(PKG)_VERSION).tar.gz
$(PKG)_URL      := https://github.com/DrTimothyAldenDavis/SuiteSparse/archive/refs/tags/v$($(PKG)_VERSION).tar.gz
$(PKG)_DEPS     := cc openblas

define $(PKG)_BUILD
    cd '$(BUILD_DIR)' && $(TARGET)-cmake '$(SOURCE_DIR)' \
        -DBUILD_SHARED_LIBS=$(CMAKE_SHARED_BOOL) \
        -DBUILD_STATIC_LIBS=$(if $(BUILD_SHARED),OFF,ON) \
        -DSUITESPARSE_ENABLE_PROJECTS="suitesparse_config;amd;btf;camd;ccolamd;colamd;cholmod;cxsparse;ldl;klu;umfpack;paru;rbio;spqr" \
        -DSUITESPARSE_USE_CUDA=OFF \
        -DSUITESPARSE_USE_FORTRAN=OFF \
        -DBLA_VENDOR=OpenBLAS \
        -DBLAS_LIBRARIES='$(PREFIX)/$(TARGET)/lib/libopenblas$(if $(BUILD_SHARED),.dll.a,.a)' \
        -DBLAS_INCLUDE_DIRS='$(PREFIX)/$(TARGET)/include/openblas' \
        -DLAPACK_LIBRARIES='$(PREFIX)/$(TARGET)/lib/libopenblas$(if $(BUILD_SHARED),.dll.a,.a)' \
        -DLAPACK_INCLUDE_DIRS='$(PREFIX)/$(TARGET)/include/openblas' \
        -DBUILD_TESTING=OFF
    $(MAKE) -C '$(BUILD_DIR)' -j '$(JOBS)'
    $(MAKE) -C '$(BUILD_DIR)' -j 1 install

    # compatibility copy for suitesparseconfig.pc
    cp '$(PREFIX)/$(TARGET)/lib/pkgconfig/SuiteSparse_config.pc' \
       '$(PREFIX)/$(TARGET)/lib/pkgconfig/suitesparseconfig.pc' || true

    # compile test
    '$(TARGET)-g++' \
        -W -Wall \
        '$(SOURCE_DIR)/SPQR/Demo/qrdemo.cpp' \
        -o '$(PREFIX)/$(TARGET)/bin/test-$(PKG).exe' \
        `'$(TARGET)-pkg-config' SPQR CHOLMOD openblas --cflags --libs` \
        -fopenmp

    # batch file to run test program
    cp '$(SOURCE_DIR)/SPQR/Matrix/a2.mtx' '$(PREFIX)/$(TARGET)/bin/test-$(PKG)-matrix.txt'
    (printf 'test-$(PKG).exe < test-$(PKG)-matrix.txt\r\n'; \
    ) > '$(PREFIX)/$(TARGET)/bin/test-$(PKG).bat'
endef
