@echo off
rem Build this project. Usage: build.bat [debug|dev|release|help]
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
if not exist "bin" mkdir "bin"
echo Building __EXE__ [%MODE%: %FLAGS%]
odin build src %COLLECTIONS% -out:bin\__EXE__.exe %FLAGS%
exit /b %ERRORLEVEL%

:help
call :usage
exit /b 0

:usage
echo Usage: build.bat [mode]
echo.
echo Modes:
echo   debug     (default) -debug -o:none
echo             No optimisation, full debug info. Fastest compile; use with a debugger.
echo   dev       -debug -o:minimal
echo             Light optimisation, still debuggable. Runs faster than debug and
echo             compiles much faster than release. Good day-to-day choice.
echo   release   -o:speed
echo             Full optimisation, no debug info. Slowest compile, fastest program.
echo   help      Show this help.
echo.
echo Output: bin\__EXE__.exe
exit /b 0
