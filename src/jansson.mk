# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := jansson
$(PKG)_WEBSITE  := https://digip.org/jansson/
$(PKG)_DESCR    := Jansson
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 2.15.1
$(PKG)_CHECKSUM := f9aa4b3ec8496fee69db94f06f3d76fd4a26b012ee9bf1e917078c2cd2841881
$(PKG)_SUBDIR   := $(PKG)-$($(PKG)_VERSION)
$(PKG)_FILE     := $(PKG)-$($(PKG)_VERSION).tar.bz2
$(PKG)_URL      := https://github.com/akheron/jansson/releases/download/v$($(PKG)_VERSION)/$($(PKG)_FILE)
$(PKG)_URL_2    := https://digip.org/$(PKG)/releases/$($(PKG)_FILE)
$(PKG)_DEPS     := cc

$(PKG)_GH_CONF := akheron/jansson/tags,v

define $(PKG)_BUILD
    cd '$(1)' && ./configure \
        $(MXE_CONFIGURE_OPTS)
    $(MAKE) -C '$(1)' -j '$(JOBS)'
    $(MAKE) -C '$(1)' -j 1 install
endef
