@echo off
rem Apply the patch to your own copy of Uber Driver 4.0 and compile it against the
rem ScriptHookVDotNet3 shipped with GTAVXR.
rem
rem Usage:  build.cmd "<folder with the original uberdriver.cs>" ["<ScriptHookVDotNet3.dll>"]
setlocal
set "SRC=%~1"
if "%SRC%"=="" (
  echo Usage: build.cmd ^"folder with uberdriver.cs^" [ScriptHookVDotNet3.dll]
  exit /b 1
)
set "SHVDN=%~2"
if "%SHVDN%"=="" set "SHVDN=C:\Games\GTAVXR\GTAVXR Suite\runtime\gtavxr-1-0-5\scripthost\ScriptHookVDotNet3.dll"
set "CSC=%ProgramFiles(x86)%\Microsoft Visual Studio\2022\BuildTools\MSBuild\Current\Bin\Roslyn\csc.exe"
if not exist "%CSC%" set "CSC=%ProgramFiles%\Microsoft Visual Studio\2022\Community\MSBuild\Current\Bin\Roslyn\csc.exe"
if not exist "%CSC%" (
  echo csc.exe not found: install Visual Studio 2022 or the Build Tools with the .NET desktop workload.
  exit /b 1
)
set "FW=C:\Windows\Microsoft.NET\Framework64\v4.0.30319"

pushd "%~dp0"
if not exist build mkdir build
copy /y "%SRC%\uberdriver.cs" build\uberdriver.cs >nul || exit /b 1
copy /y "%SRC%\uberdriver.ini" build\uberdriver.ini >nul
git apply --whitespace=nowarn --directory=build patch\uberdriver-gtavxr.patch || (
  echo Could not apply the patch. Make sure it is an unmodified Uber Driver 4.0 Legacy uberdriver.cs.
  popd & exit /b 1
)
"%CSC%" /nologo /target:library /out:build\uberdriver.dll /r:"%SHVDN%" ^
  /r:"%FW%\mscorlib.dll" /r:"%FW%\System.dll" /r:"%FW%\System.Core.dll" ^
  /r:"%FW%\System.Drawing.dll" /r:"%FW%\System.Windows.Forms.dll" ^
  build\uberdriver.cs || (popd & exit /b 1)
echo BUILD_OK: build\uberdriver.dll   (package it as scripts\uberdriver.dll + scripts\uberdriver.ini)
popd
