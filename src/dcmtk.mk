# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := dcmtk
$(PKG)_WEBSITE  := https://dicom.offis.de/dcmtk.php.en
$(PKG)_DESCR    := DCMTK
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 3.7.1
$(PKG)_CHECKSUM := 38ac8fceebe201921f6c101493e9611ba12fb5c597db7311df26e95d6d6bf39a
$(PKG)_GH_CONF  := DCMTK/dcmtk/tags,DCMTK-
$(PKG)_SUBDIR   := $(PKG)-DCMTK-$($(PKG)_VERSION)
$(PKG)_FILE     := $(PKG)-$($(PKG)_VERSION).tar.gz
$(PKG)_URL      := https://github.com/DCMTK/dcmtk/archive/refs/tags/DCMTK-$($(PKG)_VERSION).tar.gz
$(PKG)_URL_2    := https://dicom.offis.de/download/$(PKG)/$(PKG)$(subst .,,$($(PKG)_VERSION))/$($(PKG)_FILE)
$(PKG)_DEPS     := cc libpng libxml2 openssl tiff zlib

$(PKG)_PATCHES  := $(realpath $(TOP_DIR)/src/$(PKG)-1-fixes.patch)

define $(PKG)_BUILD
    cd '$(BUILD_DIR)' && $(TARGET)-cmake '$(1)' \
        -DBUILD_APPS=OFF \
        -DBUILD_SHARED_LIBS=$(CMAKE_SHARED_BOOL) \
        -DDCMTK_NO_TRY_RUN=TRUE \
        -DDCMTK_ICONV_FLAGS_ANALYZED=TRUE \
        -DDCMTK_FIXED_ICONV_CONVERSION_FLAGS="AbortTranscodingOnIllegalSequence" \
        -DDCMTK_STDLIBC_ICONV_HAS_DEFAULT_ENCODING=FALSE \
        -DDCMTK_WITH_TIFF=ON \
        -DDCMTK_WITH_PNG=ON \
        -DDCMTK_WITH_XML=ON \
        -DDCMTK_WITH_ZLIB=ON \
        -DDCMTK_WITH_OPENSSL=OFF
    $(MAKE) -C '$(BUILD_DIR)' -j '$(JOBS)'
    $(MAKE) -C '$(BUILD_DIR)' -j 1 install
endef
