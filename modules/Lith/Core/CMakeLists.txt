set(LITH_CORE_SOURCES
    clipboardproxy.cpp clipboardproxy.h
    cmakedefs.h.in
    common.h
    datamodel.cpp
    datamodel.h
    lith.cpp
    lith.h
    logger.cpp
    logger.h
    notificationhandler.h
    notificationhandler.cpp
    lithplatform.cpp
    lithplatform.h
    protocol.cpp
    protocol.h
    qmlobjectlist.cpp
    qmlobjectlist.h
    replayproxy.cpp
    replayproxy.h
    search.cpp
    search.h
    settings.cpp
    settings.h
    ftpclient.cpp
    ftpclient.h
    uploader.cpp
    uploader.h
    colortheme.cpp
    colortheme.h
    colorutils.cpp
    colorutils.h
    formatstringsplitter.cpp
    formatstringsplitter.h
    formattedstring.cpp
    formattedstring.h
    messagelistfilter.cpp
    messagelistfilter.h
    nicklistfilter.cpp
    nicklistfilter.h
    reflection.cpp
    reflection.h
    sockethelper.cpp
    sockethelper.h
    weechat.cpp
    weechat.h
    windowhelper.cpp
    windowhelper.h
)

configure_file(cmakedefs.h.in ${CMAKE_CURRENT_BINARY_DIR}/defs/cmakedefs.h)

if (CMAKE_SYSTEM_NAME STREQUAL "iOS")
    enable_language(OBJCXX)
    set(LITH_CORE_SOURCES
        ${LITH_CORE_SOURCES}
        iosclipboard.h iosclipboard.mm
        iosnotifications.h iosnotifications.mm
        iosimagepicker.mm
    )
    set_source_files_properties(iosimagepicker.mm PROPERTIES COMPILE_OPTIONS "-fobjc-arc")
endif()

qt_add_qml_module(LithCore
    URI Lith.Core
    VERSION 1.0
    DISCARD_QML_CONTENTS
    SOURCES ${LITH_CORE_SOURCES}
    QML_FILES
)

set_target_properties(LithCore PROPERTIES
    QT_QMLCACHEGEN_ARGUMENTS "--only-bytecode"
)

generate_export_header(LithCore)

target_link_libraries(LithCore PRIVATE
    LithAssets
    QCoro6::Coro
    QCoro6::Core
    Qt::Gui
    Qt::Multimedia
    Qt::Network
    Qt::Qml
    Qt::Quick
    Qt::WebSockets
    Qt::Widgets
    Qt::Xml
)
if (CMAKE_SYSTEM_NAME STREQUAL "iOS")
    set_target_properties(LithCore PROPERTIES OBJCXX_STANDARD 20 OBJCXX_STANDARD_REQUIRED ON)
    target_link_libraries(LithCore PRIVATE "-framework PhotosUI" "-framework UIKit")
endif()
if (LITH_DEPENDENCY_ENABLE_KEYCHAIN)
    target_link_libraries(LithCore PRIVATE
        qt6keychain
    )
endif()

target_include_directories(LithCore PRIVATE
    ${qtkeychain_SOURCE_DIR}
    ${qtkeychain_BINARY_DIR}
    ${qcoro_SOURCE_DIR}
    ${qcoro_SOURCE_DIR}/qcoro/core
    ${qcoro_BINARY_DIR}/qcoro/core
)

if (CMAKE_SYSTEM_NAME STREQUAL "Linux")
    target_link_libraries(LithCore PRIVATE
        Qt::DBus
    )
endif()

target_include_directories(LithCore PUBLIC
    ${CMAKE_CURRENT_SOURCE_DIR}
    ${CMAKE_CURRENT_BINARY_DIR}
)

set_target_properties(LithCore PROPERTIES
    MACOSX_PACKAGE_LOCATION Contents
)

install(TARGETS LithCore
    LIBRARY DESTINATION ${LITH_INSTALL_LIBDIR}
)
install(TARGETS LithCoreplugin
    LIBRARY DESTINATION ${LITH_INSTALL_MODULEDIR}/Lith/Core/
)
install(FILES
    ${CMAKE_CURRENT_BINARY_DIR}/qmldir
    ${CMAKE_CURRENT_BINARY_DIR}/LithCore.qmltypes
    DESTINATION ${LITH_INSTALL_MODULEDIR}/Lith/Core/
)

if(LITH_BUILD_TESTS)
    add_subdirectory(test)
endif()
