@echo off
setlocal EnableExtensions EnableDelayedExpansion

:: ============================================================
:: Description   : Guess the secret number from 1 to 100 in as few tries as you can.
:: Usage         : Run directly and type your guesses.
:: Requirements  : Windows CMD
:: Notes         : Press Enter on an empty line to give up.
::                 A perfect player never needs more than 7 guesses.
:: ============================================================

set /a "SECRET=!RANDOM! %% 100 + 1"
set "TRIES=0"

echo.
echo   I'm thinking of a number from 1 to 100.
echo   Press Enter on an empty line to give up.
echo.

:ask
set "GUESS="
set /p "GUESS=Your guess: "
if not defined GUESS goto :give_up

:: Digits only, 1 to 3 of them; pad to 3 so 1xxx-1000 never looks octal.
set "BAD="
for /f "delims=0123456789" %%A in ("!GUESS!") do set "BAD=1"
if not "!GUESS:~3!"=="" set "BAD=1"
if defined BAD (
    echo   Type a whole number from 1 to 100.
    goto :ask
)
set "PAD=000!GUESS!"
set /a "N=1!PAD:~-3! - 1000"
if !N! LSS 1 (
    echo   Type a whole number from 1 to 100.
    goto :ask
)
if !N! GTR 100 (
    echo   Type a whole number from 1 to 100.
    goto :ask
)

set /a "TRIES+=1"
if !N! LSS !SECRET! (
    echo   Higher^^!
    goto :ask
)
if !N! GTR !SECRET! (
    echo   Lower^^!
    goto :ask
)

echo.
if !TRIES!==1 (
    echo   *** First try^^! Are you reading my mind? ***
) else if !TRIES! LEQ 7 (
    echo   *** Got it in !TRIES! tries. Nicely played^^! ***
) else (
    echo   *** Got it in !TRIES! tries. ***
)
echo.
pause
exit /b 0

:give_up
echo.
echo   You gave up after !TRIES! guess(es). The number was !SECRET!.
echo.
pause
exit /b 0
