PKG := libdwarf
$(PKG)_WEBSITE  := https://www.prevanders.net/
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := 2.3.3
$(PKG)_CHECKSUM := bde13d1c49be6f2467326a6e0b3919247471455d16eefc3c6be26c7d4baca36a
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
