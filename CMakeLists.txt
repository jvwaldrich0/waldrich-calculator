# SPDX-License-Identifier: GPL-3.0-or-later
cmake_minimum_required(VERSION 3.24)
project(waldrich-calculator VERSION 0.1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(APP_ID lu.waldrich.Calculator)

find_package(Qt6 6.8 REQUIRED COMPONENTS Gui Quick LinguistTools Test)
find_package(KF6Config REQUIRED)
find_package(KF6WindowSystem REQUIRED)
find_package(PkgConfig REQUIRED)
pkg_check_modules(QALCULATE REQUIRED IMPORTED_TARGET libqalculate>=5.0)
qt_standard_project_setup(REQUIRES 6.8 I18N_TRANSLATED_LANGUAGES pt es)
include(GNUInstallDirs)

add_compile_definitions(QT_NO_CAST_FROM_ASCII QT_NO_KEYWORDS APP_ID="${APP_ID}" APP_VERSION="${PROJECT_VERSION}")
add_compile_options(-Wall -Wextra)

set(CORE src/calc.h src/calc.cpp src/engine.h src/engine.cpp src/desktop.h src/desktop.cpp src/programmer.h src/programmer.cpp src/text.h src/text.cpp src/units.h src/units.cpp)
qt_add_executable(waldrich-calculator src/main.cpp)
set_source_files_properties(qml/Theme.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
qt_add_qml_module(waldrich-calculator
    URI WaldrichCalculator
    SOURCES ${CORE} src/frame.h src/frame.cpp
    QML_FILES qml/Main.qml qml/Theme.qml qml/Glyph.qml qml/GlyphButton.qml qml/Key.qml qml/Pad.qml qml/Field.qml qml/WindowButtons.qml
        qml/ModeSwitch.qml qml/Chips.qml qml/BasicPad.qml qml/ScientificPad.qml qml/ProgrammerPad.qml qml/Display.qml qml/Converter.qml
        qml/UnitRow.qml qml/Picker.qml qml/History.qml
)
target_include_directories(waldrich-calculator PRIVATE src)
target_link_libraries(waldrich-calculator PRIVATE Qt6::Quick KF6::ConfigCore KF6::WindowSystem PkgConfig::QALCULATE)
qt_add_resources(waldrich-calculator "names" PREFIX "/" BASE i18n FILES i18n/names.txt)
qt_add_resources(waldrich-calculator "icon" PREFIX "/" BASE data FILES data/icon.svg)
qt_add_translations(waldrich-calculator TS_FILES i18n/waldrich-calculator_pt.ts i18n/waldrich-calculator_es.ts RESOURCE_PREFIX /i18n)

# The name of the app in the language of whoever opens the menu.
file(STRINGS i18n/names.txt lines ENCODING UTF-8)
list(TRANSFORM lines REPLACE "^([^=]+)=(.*)$" "Name[\\1]=\\2")
list(JOIN lines "\n" NAMES)
configure_file(data/waldrich-calculator.desktop.in ${APP_ID}.desktop @ONLY)
install(TARGETS waldrich-calculator)
install(FILES ${CMAKE_BINARY_DIR}/${APP_ID}.desktop DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
install(FILES data/icon.svg DESTINATION ${CMAKE_INSTALL_DATADIR}/icons/hicolor/scalable/apps RENAME ${APP_ID}.svg)

enable_testing()
qt_add_executable(tst_calc tests/tst_calc.cpp ${CORE})
target_include_directories(tst_calc PRIVATE src)
target_link_libraries(tst_calc PRIVATE Qt6::Test Qt6::Gui Qt6::Qml KF6::ConfigCore PkgConfig::QALCULATE)
add_test(NAME calc COMMAND dbus-run-session -- $<TARGET_FILE:tst_calc>) # on a bus of its own, away from the desktop
set_tests_properties(calc PROPERTIES ENVIRONMENT "QT_QPA_PLATFORM=offscreen")
