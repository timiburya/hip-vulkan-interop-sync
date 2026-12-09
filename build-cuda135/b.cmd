@echo off
set "CUDA_PATH=C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v13.5"
set "PATH=%CUDA_PATH%\bin;%PATH%"
if not defined HIP_PATH set "HIP_PATH=C:\Program Files\AMD\ROCm\7.2"
call "%ProgramFiles(x86)%\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat" >nul || exit /b 1
cd /d C:\work\IJS-ReaktorSimulation\hip-vulkan-interop-sync
for %%f in (repro_opaque repro_d3d12_fence) do (
  nvcc -x cu -Xcompiler /Zc:preprocessor -gencode arch=compute_120,code=sm_120 -Wno-deprecated-gpu-targets -D__HIP_PLATFORM_NVIDIA__ -I"%HIP_PATH%\include" -I"%VULKAN_SDK%\Include" -Isrc src\%%f.hip -o build-cuda135\%%f.exe -L"%VULKAN_SDK%\Lib" -lcuda -lvulkan-1 -ld3d12 -ldxgi 2>&1 | findstr /v "C4005 see.previous" || rem
)
echo DONE
