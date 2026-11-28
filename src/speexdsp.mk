# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := speexdsp
$(PKG)_WEBSITE  := https://speex.org/
$(PKG)_DESCR    := SpeexDSP
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 1.2.1
$(PKG)_CHECKSUM := 8c777343e4a6399569c72abc38a95b24db56882c83dbdb6c6424a5f4aeb54d3d
$(PKG)_SUBDIR   := speexdsp-$($(PKG)_VERSION)
$(PKG)_FILE     := speexdsp-$($(PKG)_VERSION).tar.gz
$(PKG)_URL      := https://downloads.xiph.org/releases/speex/$($(PKG)_FILE)
$(PKG)_DEPS     := cc

define $(PKG)_UPDATE
    git ls-remote --tags 'https://gitlab.xiph.org/xiph/speexdsp.git' | \
    $(SED) -n 's,.*refs/tags/SpeexDSP-\([0-9][^^{]*\)$$,\1,p' | \
    $(SORT) -V | \
    tail -1
endef

define $(PKG)_BUILD
    cd '$(BUILD_DIR)' && '$(SOURCE_DIR)/configure' \
        $(MXE_CONFIGURE_OPTS)
    $(MAKE) -C '$(BUILD_DIR)' -j '$(JOBS)' bin_PROGRAMS= sbin_PROGRAMS= noinst_PROGRAMS= man_MANS= doc_DATA=
    $(MAKE) -C '$(BUILD_DIR)' -j 1 install bin_PROGRAMS= sbin_PROGRAMS= noinst_PROGRAMS= man_MANS= doc_DATA=
endef
