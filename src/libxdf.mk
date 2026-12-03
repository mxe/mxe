# This file is part of MXE.
# See index.html for further information.

PKG             := libxdf
$(PKG)_WEBSITE  :=
$(PKG)_DESCR    := libxdf
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 1.0.4
$(PKG)_CHECKSUM := 7c51376085d93b736d50a85a1e437f25596a924547b9755e34723c74e21b83e3
$(PKG)_SUBDIR   := libxdf-$($(PKG)_VERSION)
$(PKG)_FILE     := libxdf-$($(PKG)_VERSION).tar.gz
$(PKG)_URL      := https://github.com/xdf-modules/libxdf/archive/v$($(PKG)_VERSION).tar.gz
$(PKG)_DEPS     := cc

define $(PKG)_UPDATE
#    wget -q -O- 'http://biosig.sourceforge.net/download.html' | \
#    $(SED) -n 's_.*>libbiosig, version \([0-9]\.[0-9]\.[0-9]\).*tar.gz_\1_ip' | \
    head -1
endef

define $(PKG)_BUILD
	mkdir '$(1)/native_build'
	cd '$(1)/native_build' && $(TARGET)-cmake \
		-DCMAKE_BUILD_TYPE="Release" \
		-DSHARED_LIBS=$(if $(BUILD_STATIC),OFF,ON) \
		'$(1)'

	$(MAKE) -C '$(1)/native_build'

	$(INSTALL) '$(1)/xdf.h'    			'$(PREFIX)/$(TARGET)/include/'
	$(INSTALL) '$(1)'/native_build/libxdf.$(if $(BUILD_STATIC),"a","dll.a") '$(PREFIX)/$(TARGET)/lib/'
	-$(INSTALL) '$(1)'/native_build/libxdf.dll	'$(PREFIX)/$(TARGET)/bin/'
endef
