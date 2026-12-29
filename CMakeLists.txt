cmake_minimum_required(VERSION 3.16)

project(dataMusicPlayer VERSION 0.1 LANGUAGES CXX)

set(CMAKE_AUTOUIC ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(taglib QUIET)
if(NOT taglib_FOUND)
    find_package(PkgConfig QUIET)
    if(PkgConfig_FOUND)
        pkg_check_modules(PKG_TAGLIB IMPORTED_TARGET taglib)
    endif()
endif()

find_package(QT NAMES Qt6 Qt5 REQUIRED COMPONENTS Widgets Core Network Multimedia Concurrent Svg DBus)
find_package(Qt${QT_VERSION_MAJOR} REQUIRED COMPONENTS Widgets Core Network Multimedia Concurrent Svg DBus)

set(PROJECT_SOURCES
        main.cpp
        mainwindow.cpp
        mainwindow.h
        mainwindow.ui
)

if(WIN32)
    set(APP_ICON_RESOURCE "${CMAKE_CURRENT_SOURCE_DIR}/uygulama_ico.rc")
endif()

add_subdirectory(3rdparty/QHotkey)
add_subdirectory(3rdparty/json)

if(${QT_VERSION_MAJOR} GREATER_EQUAL 6)
    qt_add_executable(dataMusicPlayer
        MANUAL_FINALIZATION
        ${PROJECT_SOURCES}
        assets.qrc
        musiccard.h musiccard.cpp musiccard.ui
        mprisplayer.h mprisplayer.cpp
        musicremove.h musicremove.cpp musicremove.ui
        playlistadd.h playlistadd.cpp playlistadd.ui
        datathemeconfigurer.cpp
        datathemeconfigurer.h
        musicmetadataextractor.cpp musicmetadataextractor.h
        about.h about.cpp about.ui
        ${APP_ICON_RESOURCE}
    )

    target_include_directories(dataMusicPlayer PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}/3rdparty/json/single_include"
    )
# Define target properties for Android with Qt 6 as:
#    set_property(TARGET dataMusicPlayer APPEND PROPERTY QT_ANDROID_PACKAGE_SOURCE_DIR
#                 ${CMAKE_CURRENT_SOURCE_DIR}/android)
# For more information, see https://doc.qt.io/qt-6/qt-add-executable.html#target-creation
else()
    if(ANDROID)
        add_library(dataMusicPlayer SHARED
            ${PROJECT_SOURCES}
        )
# Define properties for Android with Qt 5 after find_package() calls as:
#    set_property(TARGET dataMusicPlayer APPEND PROPERTY QT_ANDROID_PACKAGE_SOURCE_DIR
#                 ${CMAKE_CURRENT_SOURCE_DIR}/android)
    else()
        add_executable(dataMusicPlayer
            ${PROJECT_SOURCES}
        )
    endif()
endif()

set(TAGLIB_TARGET "")
if(TARGET TagLib::tag)
    set(TAGLIB_TARGET TagLib::tag)
elseif(TARGET PkgConfig::PKG_TAGLIB)
    set(TAGLIB_TARGET PkgConfig::PKG_TAGLIB)
else()
    message(FATAL_ERROR "TagLib bulunamadı (ne CMake paketi ne de pkg-config üzerinden).")
endif()

target_link_libraries(dataMusicPlayer PRIVATE
    Qt${QT_VERSION_MAJOR}::Widgets
    Qt${QT_VERSION_MAJOR}::Network
    Qt${QT_VERSION_MAJOR}::Core
    Qt${QT_VERSION_MAJOR}::Multimedia
    Qt${QT_VERSION_MAJOR}::Concurrent
    Qt${QT_VERSION_MAJOR}::Svg
    Qt${QT_VERSION_MAJOR}::DBus
    QHotkey::QHotkey
    nlohmann_json::nlohmann_json
    ${TAGLIB_TARGET}
)

if(NOT WIN32)
    target_link_libraries(dataMusicPlayer PRIVATE
        Qt${QT_VERSION_MAJOR}::DBus
    )
endif()

# Qt for iOS sets MACOSX_BUNDLE_GUI_IDENTIFIER automatically since Qt 6.1.
# If you are developing for iOS or macOS you should consider setting an
# explicit, fixed bundle identifier manually though.
if(${QT_VERSION} VERSION_LESS 6.1.0)
  set(BUNDLE_ID_OPTION MACOSX_BUNDLE_GUI_IDENTIFIER com.example.dataMusicPlayer)
endif()
set_target_properties(dataMusicPlayer PROPERTIES
    ${BUNDLE_ID_OPTION}
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

include(GNUInstallDirs)
install(TARGETS dataMusicPlayer
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)

if(QT_VERSION_MAJOR EQUAL 6)
    qt_finalize_executable(dataMusicPlayer)
endif()
