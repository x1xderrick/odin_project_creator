@ECHO OFF

SETLOCAL ENABLEEXTENSIONS

IF NOT EXIST build MKDIR build

SET exe_name=opc.exe
SET compiler_flags=-strict-style -vet-tabs
SET debug_build=-debug
SET release_build=-o:speed

IF "%1"=="clean" (
    CALL :clean
    EXIT /B %ERRORLEVEL%
) ELSE IF "%1"=="release" (
    SET defines=-define:RELEASE=true
    SET build_mode=%release_build%
) ELSE (
    SET defines=-define:RELEASE=false
    SET build_mode=%debug_build%
)

echo Build mode: %build_mode%
odin build src -out:build\%exe_name% %compiler_flags% %build_mode% %defines%

REM Force execution to quit at the end of the "main" logic
EXIT /B %ERRORLEVEL%

REM Function to delete files from build directory
:clean

IF EXIST build RMDIR /S /Q build
IF EXIST dist RMDIR /S /Q dist

EXIT /B 0
