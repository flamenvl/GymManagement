
cmake_minimum_required(VERSION 3.20)

project(GymManagementBackend VERSION 1.0.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

include(FetchContent)

# HTTP library
FetchContent_Declare(
    httplib
    GIT_REPOSITORY https://github.com/yhirose/cpp-httplib.git
    GIT_TAG v0.18.3
)

# JSON library
FetchContent_Declare(
    nlohmann_json
    GIT_REPOSITORY https://github.com/nlohmann/json.git
    GIT_TAG v3.11.3
)

FetchContent_MakeAvailable(httplib nlohmann_json)

# Backend executable
add_executable(gms_backend
    src/main.cpp
)

target_compile_features(gms_backend PRIVATE cxx_std_17)

target_include_directories(gms_backend PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/include
)

target_link_libraries(gms_backend PRIVATE
    httplib::httplib
    nlohmann_json::nlohmann_json
)

target_compile_definitions(gms_backend PRIVATE
    GMS_DATA_DIR="${CMAKE_CURRENT_SOURCE_DIR}/data"
)

if(WIN32)
    target_link_libraries(gms_backend PRIVATE
        ws2_32
        bcrypt
    )
endif()
