# This file is part of MXE. See LICENSE.md for licensing information.

PKG               := vtk
$(PKG)_IGNORE     :=
$(PKG)_VERSION    := 9.7.2
$(PKG)_CHECKSUM   := fecef55df5caec6298ce190024060a90ce3bb515033c0f18968b9ab5c12bf796
$(PKG)_SUBDIR     := VTK-$($(PKG)_VERSION)
$(PKG)_FILE       := $($(PKG)_SUBDIR).tar.gz
$(PKG)_URL        := https://www.vtk.org/files/release/$(call SHORT_PKG_VERSION,$(PKG))/$($(PKG)_FILE)
$(PKG)_QT_VERSION := 5
$(PKG)_DEPS       := cc expat freetype hdf5 jpeg jsoncpp libpng libxml2 lz4 qtbase qttools tiff zlib $(BUILD)~$(PKG)

$(PKG)_TARGETS       := $(BUILD) $(MXE_TARGETS)
$(PKG)_DEPS_$(BUILD) := cmake

define $(PKG)_UPDATE
    git ls-remote --tags 'https://gitlab.kitware.com/vtk/vtk.git' | \
    $(SED) -n 's,.*refs/tags/v\([0-9.]*\)$$,\1,p' | \
    $(SORT) -V | \
    tail -1
endef

define $(PKG)_BUILD_$(BUILD)
    # first we need a native build to create the compile tools
    rm -rf '$(PREFIX)/$(BUILD)/vtkCompileTools'
    $(INSTALL) -d '$(PREFIX)/$(BUILD)/vtkCompileTools'
    cd '$(PREFIX)/$(BUILD)/vtkCompileTools' && '$(PREFIX)/$(BUILD)/bin/cmake' '$(SOURCE_DIR)' \
        -DVTK_BUILD_COMPILE_TOOLS_ONLY=ON \
        -DVTK_BUILD_TESTING=OFF \
        -DCMAKE_BUILD_TYPE="Release"
    $(MAKE) -C '$(PREFIX)/$(BUILD)/vtkCompileTools' -j '$(JOBS)'
endef

define $(PKG)_BUILD
    # Override VTK's FindFreetype.cmake with MXE's so static builds link freetype2.pc transitive libs
    cp -f '$(PREFIX)/share/cmake/modules/FindFreetype.cmake' '$(SOURCE_DIR)/CMake/FindFreetype.cmake'

    # cross compilation
    cd '$(BUILD_DIR)' && '$(TARGET)-cmake' '$(SOURCE_DIR)' \
        -DVTKCompileTools_DIR='$(PREFIX)/$(BUILD)/vtkCompileTools' \
        -DBUILD_SHARED_LIBS=$(CMAKE_SHARED_BOOL) \
        -DVTK_GROUP_ENABLE_Qt=YES \
        -DVTK_GROUP_ENABLE_Imaging=YES \
        -DVTK_GROUP_ENABLE_Views=YES \
        -DVTK_QT_VERSION=$($(PKG)_QT_VERSION) \
        -DVTK_USE_EXTERNAL=OFF \
        -DVTK_MODULE_USE_EXTERNAL_VTK_expat=ON \
        -DVTK_MODULE_USE_EXTERNAL_VTK_freetype=ON \
        -DVTK_MODULE_USE_EXTERNAL_VTK_hdf5=ON \
        -DVTK_MODULE_USE_EXTERNAL_VTK_jpeg=ON \
        -DVTK_MODULE_USE_EXTERNAL_VTK_jsoncpp=ON \
        -DVTK_MODULE_USE_EXTERNAL_VTK_libxml2=ON \
        -DVTK_MODULE_USE_EXTERNAL_VTK_lz4=ON \
        -DVTK_MODULE_USE_EXTERNAL_VTK_png=ON \
        -DVTK_MODULE_USE_EXTERNAL_VTK_tiff=ON \
        -DVTK_MODULE_USE_EXTERNAL_VTK_zlib=ON \
        -DVTK_FORBID_DOWNLOADS=ON \
        -DVTK_BUILD_EXAMPLES=OFF \
        -DVTK_BUILD_TESTING=OFF \
        -DVTK_REQUIRE_LARGE_FILE_SUPPORT_EXITCODE=0 \
        -DHDF5_DIR='$(PREFIX)/$(TARGET)/lib/cmake' \
        -DHDF5_USE_STATIC_LIBRARIES=$(CMAKE_STATIC_BOOL) \
        -DHDF5_ENABLE_PARALLEL=OFF \
        -DCMAKE_CXX_FLAGS='-Wno-template-body' \
        $(PKG_CONFIGURE_OPTS)
    $(MAKE) -C '$(BUILD_DIR)' -j '$(JOBS)' VERBOSE=1
    $(MAKE) -C '$(BUILD_DIR)' -j 1 install VERBOSE=1

    # now build the GUI -> Qt -> SimpleView Example
    mkdir '$(BUILD_DIR).test'
    cd '$(BUILD_DIR).test' && '$(TARGET)-cmake' \
        -DCMAKE_POLICY_VERSION_MINIMUM=3.5 \
        -DHDF5_DIR='$(PREFIX)/$(TARGET)/lib/cmake' \
        -DHDF5_USE_STATIC_LIBRARIES=$(CMAKE_STATIC_BOOL) \
        -DHDF5_ENABLE_PARALLEL=OFF \
        '$(SOURCE_DIR)/Examples/GUI/Qt/SimpleView'
    $(MAKE) -C '$(BUILD_DIR).test' -j '$(JOBS)' VERBOSE=1
    $(INSTALL) '$(BUILD_DIR).test/SimpleView.exe' '$(PREFIX)/$(TARGET)/bin/test-$(PKG).exe'
endef
