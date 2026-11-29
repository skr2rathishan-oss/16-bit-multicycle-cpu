@echo off
rem Run every self-checking testbench with Icarus Verilog.
rem Usage: run_tests.bat (iverilog and vvp must be on PATH).
setlocal EnableExtensions
pushd "%~dp0src" || exit /b 1
if not exist "..\sim" mkdir "..\sim"
set "FAIL=0"

call :run alu
call :run program_counter
call :run instruction_memory
call :run data_memory
call :run register_file
call :run control_unit
call :run debug_display
call :run seven_seg_controller
call :run cpu
call :run cpu_full
call :run cpu_not
call :run cpu_jump
call :run processor_top
call :run fpga_top

popd
echo.
if not "%FAIL%"=="0" (
    echo ===== %FAIL% TESTBENCH FAILURE[S] =====
    exit /b 1
)
echo ===== ALL 14 TESTBENCHES PASSED =====
exit /b 0

:run
set "NAME=%~1"
echo ---------- tb_%NAME% ----------
iverilog -g2012 -s tb_%NAME% -o "..\sim\%NAME%.vvp" *.v "..\tb\tb_%NAME%.v"
if errorlevel 1 (
    set /a FAIL+=1 >nul
    goto :eof
)
vvp "..\sim\%NAME%.vvp" > "..\sim\%NAME%.log" 2>&1
if errorlevel 1 (
    type "..\sim\%NAME%.log"
    set /a FAIL+=1 >nul
    goto :eof
)
type "..\sim\%NAME%.log"
findstr /c:"ALL " "..\sim\%NAME%.log" >nul
if errorlevel 1 set /a FAIL+=1 >nul
goto :eof
