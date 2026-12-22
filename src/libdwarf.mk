PKG := libdwarf
$(PKG)_WEBSITE  := https://www.prevanders.net/
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 2.3.4
$(PKG)_CHECKSUM := 099e338ee44e4e34817c8ecce5a88c591dc03a60abeb86f9180f0b89357821a8
$(PKG)_SUBDIR   := libdwarf-$($(PKG)_VERSION)
$(PKG)_FILE     := libdwarf-$($(PKG)_VERSION).tar.xz
$(PKG)_URL      := https://www.prevanders.net/$($(PKG)_FILE)
$(PKG)_DEPS     := cc meson-wrapper zlib zstd
$(PKG)_GH_CONF  := davea42/libdwarf-code/tags,v

define $(PKG)_BUILD
    '$(MXE_MESON_WRAPPER)' $(MXE_MESON_OPTS) \
        -Dwerror=false \
        '$(BUILD_DIR)' '$(SOURCE_DIR)'
    '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)'
    '$(MXE_NINJA)' -C '$(BUILD_DIR)' -j '$(JOBS)' install
endef
