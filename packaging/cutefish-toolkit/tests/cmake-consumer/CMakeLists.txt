cmake_minimum_required(VERSION 3.22)
project(cutefish_toolkit_consumer LANGUAGES CXX)

find_package(CutefishToolkit CONFIG REQUIRED)
find_package(PkgConfig REQUIRED)
pkg_check_modules(HarfBuzz REQUIRED IMPORTED_TARGET harfbuzz)

add_executable(cutefish-toolkit-consumer main.cpp)
target_compile_features(cutefish-toolkit-consumer PRIVATE cxx_std_20)
target_link_libraries(cutefish-toolkit-consumer PRIVATE
    Cutefish::Toolkit
    Cutefish::ToolkitBase
    PkgConfig::HarfBuzz
)
