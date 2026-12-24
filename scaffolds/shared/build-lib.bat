@echo off
rem Test this library. Usage: build.bat [debug|dev|release|help]
rem Adds -collection:deps=deps automatically when a deps/ dir exists.
setlocal
set "MODE=%~1"
if "%MODE%"=="" set "MODE=debug"
if /i "%MODE%"=="help" goto :help
if /i "%MODE%"=="-h" goto :help
if /i "%MODE%"=="--help" goto :help
if "%MODE%"=="/?" goto :help

set "FLAGS="
if /i "%MODE%"=="debug" set "FLAGS=-debug -o:none"
if /i "%MODE%"=="dev" set "FLAGS=-debug -o:minimal"
if /i "%MODE%"=="release" set "FLAGS=-o:speed"
if not defined FLAGS (
	echo build: unknown mode '%MODE%' 1>&2
	echo.
	call :usage
	exit /b 1
)

set "COLLECTIONS="
if exist "deps" set "COLLECTIONS=-collection:deps=deps"
echo Testing __PROJECT__ [%MODE%: %FLAGS%]
odin test src %COLLECTIONS% %FLAGS%
exit /b %ERRORLEVEL%

:help
call :usage
exit /b 0

:usage
echo Usage: build.bat [mode]
echo Builds and runs the library's tests (odin test src) in the chosen mode.
echo.
echo Modes:
echo   debug     (default) -debug -o:none
echo             No optimisation, full debug info. Fastest compile; use with a debugger.
echo   dev       -debug -o:minimal
echo             Light optimisation, still debuggable. Runs faster than debug and
echo             compiles much faster than release. Good day-to-day choice.
echo   release   -o:speed
echo             Full optimisation, no debug info. Checks the code under release
echo             optimisation (catches optimiser-sensitive bugs).
echo   help      Show this help.
exit /b 0
