cmake_minimum_required(VERSION 3.20)
project(blackos-shell VERSION 2.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)

find_package(Qt6 REQUIRED COMPONENTS Gui Qml Quick DBus)

add_executable(blackos-shell main.cpp system.cpp system.h notifications.cpp notifications.h)
target_link_libraries(blackos-shell PRIVATE Qt6::Gui Qt6::Qml Qt6::Quick Qt6::DBus)

install(TARGETS blackos-shell DESTINATION bin)
install(DIRECTORY qml/ DESTINATION share/blackos-shell/qml)
install(FILES org.blackos.shell.desktop DESTINATION share/applications)
install(FILES blackos.desktop DESTINATION share/wayland-sessions)
install(PROGRAMS blackos-session DESTINATION bin)
