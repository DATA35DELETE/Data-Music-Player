cmake_minimum_required(VERSION 3.16)

project(dataMusicPlayer VERSION 0.1 LANGUAGES CXX)

set(CMAKE_AUTOUIC ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(QT_COMPONENTS Widgets Core Network Multimedia Concurrent Svg DBus)
set(PLATFORM_SOURCES "")
set(PLATFORM_LIBS "")

if(CMAKE_SYSTEM_NAME STREQUAL "Linux")
    list(APPEND PLATFORM_SOURCES mprisplayer.h mprisplayer.cpp)
endif()

find_package(QT NAMES Qt6 Qt5 REQUIRED COMPONENTS ${QT_COMPONENTS})
find_package(Qt${QT_VERSION_MAJOR} REQUIRED COMPONENTS ${QT_COMPONENTS})

if(CMAKE_SYSTEM_NAME STREQUAL "Linux")
    list(APPEND PLATFORM_LIBS Qt${QT_VERSION_MAJOR}::DBus)
endif()

find_package(taglib QUIET)
if(taglib_FOUND AND TARGET TagLib::tag)
    list(APPEND PLATFORM_LIBS TagLib::tag)
else()
    message(WARNING "TagLib bulunamadı; TagLib desteği devre dışı bırakıldı.")
endif()

set(PROJECT_SOURCES
        main.cpp
        mainwindow.cpp
        mainwindow.h
        mainwindow.ui
        datathemeconfigurer.cpp
        datathemeconfigurer.h
        musiccard.h musiccard.cpp musiccard.ui
        musicremove.h musicremove.cpp musicremove.ui
        playlistadd.h playlistadd.cpp playlistadd.ui
        about.h about.cpp about.ui
        assets.qrc
        ${PLATFORM_SOURCES}
)

if(WIN32 AND EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/uygulama_ico.rc")
    list(APPEND PROJECT_SOURCES "${CMAKE_CURRENT_SOURCE_DIR}/uygulama_ico.rc")
endif()

if(EXISTS "${CMAKE_CURRENT_SOURCE_DIR}/3rdparty/QHotkey/CMakeLists.txt")
    add_subdirectory(3rdparty/QHotkey)
    if(TARGET QHotkey::QHotkey)
        list(APPEND PLATFORM_LIBS QHotkey::QHotkey)
    endif()
endif()

if(${QT_VERSION_MAJOR} GREATER_EQUAL 6)
    qt_add_executable(dataMusicPlayer
        MANUAL_FINALIZATION
        ${PROJECT_SOURCES}
    )
else()
    if(ANDROID)
        add_library(dataMusicPlayer SHARED
            ${PROJECT_SOURCES}
        )
    else()
        add_executable(dataMusicPlayer
            ${PROJECT_SOURCES}
        )
    endif()
endif()

target_link_libraries(dataMusicPlayer PRIVATE
    Qt${QT_VERSION_MAJOR}::Widgets
    Qt${QT_VERSION_MAJOR}::Network
    Qt${QT_VERSION_MAJOR}::Core
    Qt${QT_VERSION_MAJOR}::Multimedia
    Qt${QT_VERSION_MAJOR}::Concurrent
    Qt${QT_VERSION_MAJOR}::Svg
    Qt${QT_VERSION_MAJOR}::DBus
    ${PLATFORM_LIBS}
)

if(CMAKE_SYSTEM_NAME STREQUAL "Linux")
    target_compile_definitions(dataMusicPlayer PRIVATE HAS_MPRIS=1)
endif()

if(taglib_FOUND AND TARGET TagLib::tag)
    target_compile_definitions(dataMusicPlayer PRIVATE HAS_TAGLIB=1)
endif()

if(${QT_VERSION} VERSION_LESS 6.1.0)
    set(BUNDLE_ID_OPTION MACOSX_BUNDLE_GUI_IDENTIFIER database.company.musicplayer)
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