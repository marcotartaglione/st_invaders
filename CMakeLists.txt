cmake_minimum_required(VERSION 3.10)
project(ST_INVADERS C)

include_directories(kernel arch drivers lib .)
file(GLOB_RECURSE SOURCES "invaders/*.c" "arch/*.c" "drivers/*.c" "lib/*.c")
file(GLOB_RECURSE HEADERS "invaders/*.h" "arch/*.h" "drivers/*.h" "lib/*.h")
add_executable(ST_INVADERS ${SOURCES} ${HEADERS})