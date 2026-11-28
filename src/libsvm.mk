# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := libsvm
$(PKG)_WEBSITE  := https://www.csie.ntu.edu.tw/~cjlin/libsvm
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 3.37
$(PKG)_CHECKSUM := 1fa553edc776be3d62fab4607b96ffa505093ea6e3e759a4c7f96294ff75e29a
$(PKG)_SUBDIR   := $(PKG)-$($(PKG)_VERSION)
$(PKG)_FILE     := $(PKG)-$($(PKG)_VERSION).tar.gz
$(PKG)_URL      := https://www.csie.ntu.edu.tw/~cjlin/$(PKG)/$($(PKG)_FILE)
$(PKG)_DEPS     := cc

define $(PKG)_UPDATE
    $(WGET) -q -O- 'https://www.csie.ntu.edu.tw/~cjlin/libsvm/' | \
    $(SED) -n 's,.*Version \([0-9]\+\.[0-9.]\+\) released.*,\1,p' | \
    head -1
endef

define $(PKG)_BUILD
    mkdir '$(1).build'
    cd '$(1).build' && '$(TARGET)-cmake' '$(1)' \
        -DCMAKE_POLICY_VERSION_MINIMUM=3.5

    $(MAKE) -C '$(1).build' install

endef
