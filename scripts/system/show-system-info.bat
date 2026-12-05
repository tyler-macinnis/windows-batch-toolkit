@echo off
setlocal EnableExtensions

:: ============================================================
:: Description   : Displays detailed Windows system information.
:: Usage         : Run directly to display system details.
:: Requirements  : Windows CMD
:: Notes         : Read-only informational script.
:: ============================================================

echo ==================================================
echo System Information
echo ==================================================
echo.

echo --- Identity ---
echo Computer Name  : %COMPUTERNAME%
echo User Name      : %USERNAME%
echo User Domain    : %USERDOMAIN%
echo.

echo --- Operating System and Hardware ---
systeminfo | findstr /B /C:"OS Name" /C:"OS Version" /C:"OS Build Type" /C:"Registered Owner" /C:"System Boot Time" /C:"System Manufacturer" /C:"System Model" /C:"System Type" /C:"Total Physical Memory" /C:"Available Physical Memory"
for /F "tokens=2*" %%A in ('reg query "HKLM\HARDWARE\DESCRIPTION\System\CentralProcessor\0" /v ProcessorNameString 2^>nul') do echo CPU:                       %%B
echo.

echo --- Environment ---
echo TEMP           : %TEMP%
echo SystemRoot     : %SystemRoot%
echo Processor Arch : %PROCESSOR_ARCHITECTURE%
echo Number of CPUs : %NUMBER_OF_PROCESSORS%
echo.

pause
exit /b 0
