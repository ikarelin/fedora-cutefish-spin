cmake_minimum_required(VERSION 3.16)
project(cutefish_framework_consumer LANGUAGES CXX)

find_package(CutefishClients REQUIRED COMPONENTS appearance)
find_package(CutefishFiles REQUIRED)
find_package(CutefishPdf REQUIRED)

add_executable(cutefish-framework-consumer main.cpp)
target_compile_features(cutefish-framework-consumer PRIVATE cxx_std_20)
target_link_libraries(cutefish-framework-consumer PRIVATE
    Cutefish::AppearanceClient
    Cutefish::Files
    Cutefish::FilesThumbnails
    Cutefish::Pdf
)
