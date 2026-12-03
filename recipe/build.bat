COPY "%RECIPE_DIR%\FindSuiteSparse.cmake" cmake

set EXTRA_CMAKE_ARGS=""
if NOT "%cuda_compiler_version%"=="None" (
    set EXTRA_CMAKE_ARGS="-DCMAKE_CUDA_ARCHITECTURES=all"
    set CUDA_ENABLED=ON
    rem CUDA >=12.9 CCCL requires MSVC conforming preprocessor (fatal error C1189 otherwise)
    rem Append to compiler flag env vars so CMake picks them up via CXXFLAGS/CUDAFLAGS,
    rem and also belt-and-braces via CL / NVCC_PREPEND_FLAGS which cl.exe / nvcc.exe
    rem read directly, independent of CMake flag plumbing.
    set "CXXFLAGS=%CXXFLAGS% /Zc:preprocessor"
    set "CFLAGS=%CFLAGS% /Zc:preprocessor"
    set "CUDAFLAGS=%CUDAFLAGS% -Xcompiler=/Zc:preprocessor"
    set "CL=/Zc:preprocessor %CL%"
    set "NVCC_PREPEND_FLAGS=-Xcompiler=/Zc:preprocessor %NVCC_PREPEND_FLAGS%"
) else (
    set CUDA_ENABLED=OFF
)

if "%dep_license_family%"=="gpl" (
    set "EXTRA_CMAKE_ARGS=%EXTRA_CMAKE_ARGS% -DSUITESPARSE=ON"
) else (
    set "EXTRA_CMAKE_ARGS=%EXTRA_CMAKE_ARGS% -DSUITESPARSE=OfF"
)

cmake %CMAKE_ARGS% -G Ninja -LAH ^
    -DCMAKE_BUILD_TYPE=Release ^
    -DUSE_CUDA=%CUDA_ENABLED% ^
    -DBLA_VENDOR=Generic ^
    -DBUILD_SHARED_LIBS=ON ^
    -DBUILD_EXAMPLES=OFF ^
    -DBUILD_TESTING=OFF ^
    %EXTRA_CMAKE_ARGS% ^
    -DCMAKE_CUDA_STANDARD=17 ^
    -B build_ .
if errorlevel 1 exit 1

cmake --build build_ --config Release --target install
if errorlevel 1 exit 1
