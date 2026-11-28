# This file is part of MXE. See LICENSE.md for licensing information.

PKG             := cegui
$(PKG)_WEBSITE  := http://cegui.org.uk/
$(PKG)_DESCR    := Crazy Eddie’s GUI System (CEGUI)
$(PKG)_IGNORE   :=
$(PKG)_VERSION  := feafe93
$(PKG)_CHECKSUM := 5c41999b763df1adcbcfa00d7c3df10515f7191e19b231792638164149c71ca1
$(PKG)_GH_CONF  := cegui/cegui/branches/master
$(PKG)_DEPS     := cc expat freeglut freeimage freetype fribidi glew \
                   glfw3 glm libxml2 minizip pcre xerces

# Use pkg-config to set FREEIMAGE_LIB and GLEW_STATIC to prevent "_imp__" errors
# freeimage and xerces don't have shared builds - disable with $(CMAKE_STATIC_BOOL)
# boost and sdl2 aren't detected
define $(PKG)_BUILD
    cd '$(BUILD_DIR)' && '$(TARGET)-cmake' \
        -DCEGUI_BUILD_DYNAMIC_CONFIGURATION=$(CMAKE_SHARED_BOOL) \
        -DCEGUI_BUILD_SHARED_CONFIGURATION=$(CMAKE_SHARED_BOOL) \
        -DCEGUI_BUILD_STATIC_CONFIGURATION=$(CMAKE_STATIC_BOOL) \
        -DCEGUI_BUILD_STATIC_FACTORY_MODULE=$(CMAKE_STATIC_BOOL) \
        -DCEGUI_INSTALL_PKGCONFIG=ON \
        -DCEGUI_BUILD_SAMPLES=OFF \
        -DCEGUI_BUILD_TESTS=OFF \
        -DCEGUI_BUILD_APPLICATION_TEMPLATES=OFF \
        -DCEGUI_BUILD_LUA_MODULE=OFF \
        -DCEGUI_BUILD_PYTHON_MODULES=OFF \
        -DCEGUI_BUILD_XMLPARSER_XERCES=$(CMAKE_STATIC_BOOL) \
        -DCEGUI_BUILD_XMLPARSER_LIBXML2=ON \
        -DCEGUI_BUILD_XMLPARSER_EXPAT=ON \
        -DCEGUI_BUILD_XMLPARSER_PUGIXML=OFF \
        -DCEGUI_BUILD_XMLPARSER_TINYXML2=OFF \
        -DCEGUI_BUILD_IMAGECODEC_FREEIMAGE=$(CMAKE_STATIC_BOOL) \
        -DCEGUI_BUILD_IMAGECODEC_PVR=OFF \
        -DCEGUI_BUILD_IMAGECODEC_SDL2=OFF \
        -DCEGUI_BUILD_IMAGECODEC_SILLY=OFF \
        -DCEGUI_BUILD_IMAGECODEC_STB=ON \
        -DCEGUI_BUILD_IMAGECODEC_TGA=ON \
        -DCEGUI_BUILD_RENDERER_DIRECT3D11=OFF \
        -DCEGUI_BUILD_RENDERER_DIRECTFB=OFF \
        -DCEGUI_BUILD_RENDERER_IRRLICHT=OFF \
        -DCEGUI_BUILD_RENDERER_NULL=ON \
        -DCEGUI_BUILD_RENDERER_OGRE=OFF \
        -DCEGUI_BUILD_RENDERER_OPENGL=ON \
        -DCEGUI_BUILD_RENDERER_OPENGL3=ON \
        -DCEGUI_BUILD_RENDERER_OPENGLES=OFF \
        -DCEGUI_USE_RAQM=OFF \
        -DFREETYPE_INCLUDE_DIR='$(PREFIX)/$(TARGET)/include/freetype2' \
        -DCMAKE_CXX_FLAGS="`$(TARGET)-pkg-config --cflags glew freeimage`" \
        '$(SOURCE_DIR)'

    $(MAKE) -C '$(BUILD_DIR)' -j '$(JOBS)' VERBOSE=1
    $(MAKE) -C '$(BUILD_DIR)' -j 1 install VERBOSE=1

    # reconfigure pc files
    # https://bitbucket.org/cegui/cegui/issues/1135/pkg-config-files-not-installed-when-using#comment-29605718
    $(SED) -i 's/Requires:\(.*\)/Requires: \1 gl glew glut/' '$(PREFIX)/$(TARGET)/lib/pkgconfig/CEGUI-9999-OPENGL.pc'
    $(if $(BUILD_STATIC),\
        $(SED) -i 's#\(-lCEGUI.*-9999\>\)#\1_Static#g' '$(PREFIX)/$(TARGET)/lib/pkgconfig/CEGUI-9999'*.pc && \
        $(SED) -i 's#-lCEGUIBase-9999_Static#-Wl$(comma)--start-group -lCEGUIBase-9999_Static -lCEGUIFreeImageImageCodec_Static -lCEGUIXercesParser_Static -lCEGUICoreWindowRendererSet_Static -Wl$(comma)--end-group#' '$(PREFIX)/$(TARGET)/lib/pkgconfig/CEGUI-9999.pc' && \
        (echo 'Requires.private: freeimage freetype2 libpcre xerces-c';\
         echo 'Cflags.private: -DCEGUI_STATIC';\
        ) >> '$(PREFIX)/$(TARGET)/lib/pkgconfig/CEGUI-9999.pc')

    '$(TARGET)-g++' \
        -W -Wall -std=c++14 -pedantic \
        '$(TEST_FILE)' -o '$(PREFIX)/$(TARGET)/bin/test-cegui.exe' \
        `$(TARGET)-pkg-config --cflags --libs CEGUI-9999-OPENGL`
endef
