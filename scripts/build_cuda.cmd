@echo off
rem Build the HIP repros for NVIDIA/CUDA: nvcc + HIP's nvidia_detail headers (HIP SDK), no ROCm compiler.
rem Needs: CUDA toolkit (nvcc on PATH), HIP_PATH (headers only), VULKAN_SDK, VS 2017-2022 (CUDA 12.9 rejects VS 18).
setlocal
set "ROOT=%~dp0.."
if not defined VS2022ROOT set "VS2022ROOT=%ProgramFiles(x86)%\Microsoft Visual Studio\2022\BuildTools"
call "%VS2022ROOT%\VC\Auxiliary\Build\vcvars64.bat" >nul || exit /b 1
mkdir "%ROOT%\build-cuda" 2>nul
rem /Zc:preprocessor: HIP's hipLaunchKernelGGL variadic macro needs the conforming MSVC preprocessor.
for %%f in (repro_opaque repro_d3d12_fence) do (
  nvcc -x cu -Xcompiler /Zc:preprocessor -Wno-deprecated-gpu-targets -D__HIP_PLATFORM_NVIDIA__ ^
    -I"%HIP_PATH%\include" -I"%VULKAN_SDK%\Include" -I"%ROOT%\src" "%ROOT%\src\%%f.hip" ^
    -o "%ROOT%\build-cuda\%%f.exe" -L"%VULKAN_SDK%\Lib" -lcuda -lvulkan-1 -ld3d12 -ldxgi || exit /b 1
)
echo CUDA BUILD OK
