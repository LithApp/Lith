
add_executable(ProtocolTest ProtocolTest.cpp)
add_test(ProtocolTest ProtocolTest)
target_link_libraries(ProtocolTest PRIVATE Qt6::Gui Qt6::Qml Qt6::Test LithCore)
target_include_directories(ProtocolTest PRIVATE ${CMAKE_CURRENT_BINARY_DIR})

add_executable(ColorTest ColorTest.cpp)
add_test(ColorTest ColorTest)
target_link_libraries(ColorTest PRIVATE Qt6::Gui Qt6::Qml Qt6::Test LithCore)
target_include_directories(ColorTest PRIVATE ${CMAKE_CURRENT_BINARY_DIR})

add_executable(FormattedStringTest FormattedStringTest.cpp)
add_test(FormattedStringTest FormattedStringTest)
target_link_libraries(FormattedStringTest PRIVATE Qt6::Gui Qt6::Qml Qt6::Test LithCore)
target_include_directories(FormattedStringTest PRIVATE ${CMAKE_CURRENT_BINARY_DIR})

if(NOT CMAKE_CROSSCOMPILING AND NOT CMAKE_SYSTEM_NAME STREQUAL Emscripten)
    add_executable(SettingsMigrationTest SettingsMigrationTest.cpp)
    add_test(NAME SettingsMigrationTest COMMAND SettingsMigrationTest)
    set_tests_properties(SettingsMigrationTest PROPERTIES TIMEOUT 90)
    target_link_libraries(SettingsMigrationTest PRIVATE Qt6::Gui Qt6::Qml Qt6::Test LithCore QCoro6::Coro)
    target_include_directories(SettingsMigrationTest PRIVATE ${CMAKE_CURRENT_BINARY_DIR})

    add_executable(ThemePaletteTest ThemePaletteTest.cpp)
    add_test(NAME ThemePaletteTest COMMAND ThemePaletteTest)
    set_tests_properties(ThemePaletteTest PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
    target_link_libraries(ThemePaletteTest PRIVATE Qt6::Widgets Qt6::Quick Qt6::QuickControls2 Qt6::Test LithCore QCoro6::Coro)
    target_include_directories(ThemePaletteTest PRIVATE ${CMAKE_CURRENT_BINARY_DIR})
    target_compile_definitions(ThemePaletteTest PRIVATE
        LITH_TEST_SOURCE_DIR="${CMAKE_SOURCE_DIR}"
        LITH_TEST_BUILD_DIR="${CMAKE_BINARY_DIR}"
    )
    add_dependencies(ThemePaletteTest LithCoreplugin LithStyleplugin LithUIplugin)
endif()
