qt_add_executable(LithStyleTest
    MANUAL_FINALIZATION
    main.cpp
)

set_target_properties(LithStyleTest PROPERTIES
    QT_QMLCACHEGEN_ARGUMENTS "--only-bytecode"
    QT_QML_IMPORT_PATH "${CMAKE_BINARY_DIR}/modules"
    QT_QML_ROOT_PATH "${CMAKE_SOURCE_DIR}"
)

qt_add_qml_module(LithStyleTest
    URI StyleTest
    QML_FILES
        main.qml
        Gallery.qml
)

target_link_libraries(LithStyleTest PRIVATE
    LithAssets
    LithCore
    LithStyle
    LithUI
    QCoro6::Coro
    Qt::Gui
    Qt::Qml
    Qt::Quick
    Qt::QuickControls2
    Qt::QuickLayouts
    Qt::QuickDialogs2
    Qt::QuickTemplates2
    Qt::Widgets
)

target_include_directories(LithStyleTest PRIVATE
    ${qtkeychain_SOURCE_DIR}
    ${qtkeychain_BINARY_DIR}
    ${qcoro_SOURCE_DIR}
    ${qcoro_SOURCE_DIR}/qcoro/core
    ${qcoro_BINARY_DIR}/qcoro/core
)

target_compile_definitions(LithStyleTest PRIVATE
    $<$<OR:$<CONFIG:Debug>,$<CONFIG:RelWithDebInfo>>:QT_QML_DEBUG>
    LITH_SOURCE_DIR="${CMAKE_SOURCE_DIR}"
)

qt_finalize_target(LithStyleTest)
