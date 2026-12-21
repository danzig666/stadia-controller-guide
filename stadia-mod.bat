@echo off
setlocal EnableExtensions
chcp 65001 >nul
title Stadia Controller Mod Wizard

rem ===========================================================================
rem  Stadia Controller -> Xbox controller (v4.5.1 firmware, stock deadzones)
rem  Interactive wizard for Windows cmd.exe. Double-click this file.
rem  Runs the same steps as README.md and checks the controller state in between.
rem ===========================================================================

cd /d "%~dp0"
set "REPO=%~dp0"
if "%REPO:~-1%"=="\" set "REPO=%REPO:~0,-1%"
set "BUILD=%REPO%\build"
set "PY=%BUILD%\venv\Scripts\python.exe"
set "FW=%BUILD%\v2.3-xbox-v4.5-mod.bin"
set "CHECK=%REPO%\check.py"
set "STADIA_DIR=%BUILD%\StadiaFlashTool\_internal\stadiatool"
set "BURN_URL=https://github.com/danzig666/stadia-controller-guide/releases/download/v1.2.0/StadiaBurn.exe"
set "BURN_SHA=c423e32acbbc6cba946264d2aa667d854974a58b8973cfa758df9bae114b68d4"
set "BURN_EXE="
set "STATE="

cls
echo ============================================================================
echo   Stadia Controller to Xbox controller wizard   -   v4.5.1, stock deadzones
echo ============================================================================
echo.
echo   This wizard walks through the whole process in this one window and checks
echo   the controller after every step:
echo.
echo    1. Prerequisites
echo    2. Prepare files        - firmware, flasher, PyUSB, StadiaBurn.exe
echo    3. Put the controller into SDP mode        - checked with StadiaBurn
echo    4. Unlock the eFuse     - only if the controller is still locked
echo    5. Load the temporary flashloader          - checked with check.py
echo    6. Flash the v4.5.1 firmware               - stock deadzones
echo    7. Test, pair over Bluetooth, extra buttons
echo.
echo   You only touch the controller. Ctrl+C aborts at any time.
echo   Nothing is written to the controller before step 4.
echo.
pause

rem ------------------------------------------------------------------- step 1
call :section "1/7  Prerequisites"
where python >nul 2>nul
if errorlevel 1 (
  echo   [!] Python is not on PATH.
  echo       Install 64-bit Python 3.11 from https://www.python.org/downloads/windows/
  echo       and tick "Add python.exe to PATH", then run this file again.
  echo.
  pause
  exit /b 1
)
for /f "delims=" %%v in ('python --version 2^>^&1') do echo   Python: %%v
if not exist "%REPO%\firmware\v2.3-xbox-v4.5-mod.bin" (
  echo   [!] firmware\v2.3-xbox-v4.5-mod.bin is missing. Clone the repository again.
  echo.
  pause
  exit /b 1
)
if not exist "%CHECK%" (
  echo   [!] check.py is missing. Clone the repository again.
  echo.
  pause
  exit /b 1
)
echo   OK: Python and the repository files are there.
echo.
rem ------------------------------------------------------------------- step 2
call :section "2/7  Prepare files  -  firmware, flasher, PyUSB, StadiaBurn.exe"
if exist "%PY%" (
  echo   An existing build folder was found: %BUILD%
  choice /c YN /n /m "   Reuse it?  [Y]es / [N]o, delete and rebuild: "
  if errorlevel 2 (
    echo   Removing old build folder ...
    rmdir /s /q "%BUILD%"
  )
)
if not exist "%PY%" (
  echo   Running prepare.ps1 - it verifies the firmware hashes, downloads
  echo   StadiaFlashTool.zip, extracts it and installs PyUSB into build\venv ...
  echo.
  powershell -NoProfile -ExecutionPolicy Bypass -File "%REPO%\prepare.ps1"
  if errorlevel 1 (
    echo.
    echo   [!] prepare.ps1 failed. Read the messages above and run this file again.
    echo.
    pause
    exit /b 1
  )
)
echo.
if exist "%REPO%\tools\StadiaBurn.exe" set "BURN_EXE=%REPO%\tools\StadiaBurn.exe"
if not defined BURN_EXE if exist "%REPO%\StadiaBurn.exe" set "BURN_EXE=%REPO%\StadiaBurn.exe"
if not defined BURN_EXE if exist "%BUILD%\StadiaBurn.exe" set "BURN_EXE=%BUILD%\StadiaBurn.exe"
if not defined BURN_EXE (
  echo   Downloading StadiaBurn.exe  -  the eFuse unlock tool ...
  curl -L --fail --silent --show-error -o "%BUILD%\StadiaBurn.exe" "%BURN_URL%" >nul 2>nul
  if not exist "%BUILD%\StadiaBurn.exe" powershell -NoProfile -Command "try { Invoke-WebRequest -UseBasicParsing -Uri '%BURN_URL%' -OutFile '%BUILD%\StadiaBurn.exe' } catch { exit 1 }"
  if not exist "%BUILD%\StadiaBurn.exe" (
    echo   [!] Could not download StadiaBurn.exe. Get it manually from
    echo       %BURN_URL%
    echo       put it in the repository folder and run this file again.
    echo.
    pause
    exit /b 1
  )
  set "BURN_EXE=%BUILD%\StadiaBurn.exe"
)
call :verify_hash "%BURN_EXE%" "%BURN_SHA%" "StadiaBurn.exe"
if errorlevel 1 (
  echo   [!] StadiaBurn.exe failed the SHA-256 check. Delete it and run again.
  echo.
  pause
  exit /b 1
)
echo   OK: StadiaBurn.exe verified  -  %BURN_EXE%
echo   OK: StadiaFlashTool + PyUSB ready in %BUILD%
echo.

rem ------------------------------------------------------------------- step 3
:L_SDP
call :section "3/7  Put the controller into SDP mode"
echo   Do this on the controller now:
echo.
echo     1. Unplug the USB cable. Hold the center Stadia button about 4 seconds to
echo        power the controller off.
echo     2. Hold Options  -  the narrow three-dot button on the upper left  -  and
echo        plug the USB cable into the PC. Wait for the Windows USB sound, then
echo        release Options.  Windows sees the Google bootloader 18D1:946B.
echo     3. Press  Options + Assistant + A + Y  together once, then release.
echo        Wait for the USB reconnect sound. The LED ring stays off. That is SDP mode.
echo.
echo   Keep the cable connected from now on.
echo.
set "ANSWER="
set /p "ANSWER=   Press Enter when the controller is in SDP mode, or type Q to quit: "
if /i "%ANSWER%"=="Q" goto :L_END
:L_SDP_CHECK
call :burn_check
if not defined STATE (
  echo   [!] StadiaBurn did not report a state. See the messages above.
  echo.
  pause
  goto :L_SDP
)
echo.
if defined NOTE echo   StadiaBurn: %NOTE%
echo.
if /i "%STATE%"=="sdp_fr" (
  echo   Controller is in SDP mode and ALREADY FUSED  -  FR Blank RT Family.
  echo   Skipping the eFuse unlock.
  echo.
  goto :L_FR_OK
)
if /i "%STATE%"=="sdp_sp" (
  echo   Controller is in SDP mode and NOT fused yet  -  SP Blank RT Family.
  echo.
  goto :L_UNLOCK
)
if /i "%STATE%"=="sdp_hid" (
  echo   Controller is in SDP mode, but the Windows driver is still HIDClass.
  echo   StadiaBurn needs WinUSB for 1FC9:0135 before it can read the product name.
  echo.
  choice /c YN /n /m "   Install the WinUSB driver now? It opens one UAC prompt. [Y]es / [N]o: "
  if errorlevel 2 goto :L_SDP
  echo.
  echo   Installing the WinUSB driver  -  accept the UAC prompt ...
  powershell -NoProfile -Command "Start-Process -FilePath '%BURN_EXE%' -ArgumentList '--install-driver' -Verb RunAs -Wait"
  echo.
  echo   Driver installed. Now unplug the controller, plug it in again while holding
  echo   Options, then press Options + Assistant + A + Y once more.
  echo.
  pause
  goto :L_SDP
)
if /i "%STATE%"=="oem" (
  echo   Controller is in NORMAL mode, not SDP mode. Repeat the steps above.
  echo.
  pause
  goto :L_SDP
)
echo   No controller in SDP mode was found. Check the cable and repeat the steps above.
echo.
pause
goto :L_SDP

rem ------------------------------------------------------------------- step 4
:L_UNLOCK
call :section "4/7  Unlock the eFuse  -  permanent, one-time burn"
echo   The controller is locked  -  SP Blank RT Family  -  and must be unlocked once.
echo   StadiaBurn sends one exploit report to the BootROM; the chip burns the
echo   FIELD_RETURN eFuse itself and resets.
echo.
echo   WARNING: the eFuse burn is PERMANENT and cannot be undone.
echo            Afterwards the stock firmware still boots normally and the controller
echo            works as before  -  it just stops rejecting unsigned firmware.
echo.
set "ANSWER="
set /p "ANSWER=   Type REOPEN in capitals to burn the eFuse, or anything else to go back: "
if /i not "%ANSWER%"=="REOPEN" goto :L_SDP
echo.
echo   Burning the eFuse  -  do NOT unplug the controller and do NOT cut power ...
start "" /wait "%BURN_EXE%" --burn --yes
set /a TRIES=0

:L_UNLOCK_POLL
set /a TRIES+=1
timeout /t 2 /nobreak >nul
call :burn_check
if /i "%STATE%"=="sdp_fr" goto :L_UNLOCK_OK
if %TRIES% LSS 15 goto :L_UNLOCK_POLL
echo.
echo   [!] The controller did not re-enumerate as FR within 30 seconds.
echo       Last state: %STATE%
echo       Check the cable and the SDP steps, then run this file again.
echo.
pause
exit /b 1

:L_UNLOCK_OK
echo.
echo   DONE: eFuse burned. The controller is now FR Blank RT Family.
echo.
choice /c YN /n /m "   Clean Windows' cached device name now? It opens one UAC prompt. [Y]es / [N]o: "
if errorlevel 2 goto :L_FR_OK
echo.
echo   Cleaning the cached device name  -  accept the UAC prompt ...
powershell -NoProfile -Command "Start-Process -FilePath '%BURN_EXE%' -ArgumentList '--clean-cache' -Verb RunAs -Wait"
echo   Cached device name cleaned.
echo.
rem ------------------------------------------------------------------- step 5
:L_FR_OK
call :section "5/7  Load the temporary flashloader"
cd /d "%STADIA_DIR%"
set "PATH=%STADIA_DIR%;%PATH%"
echo   Checking with check.py  -  the controller must be in SDP mode and FR fused ...
echo.
"%PY%" -I "%CHECK%" sdp
if errorlevel 1 (
  echo.
  echo   [!] check.py did not pass. The controller must be in SDP mode and FR fused.
  echo       If StadiaBurn showed SP Blank RT Family, the eFuse unlock is still missing.
  echo.
  pause
  goto :L_SDP
)
echo.
echo   Loading the flashloader into RAM. This does not write the firmware yet ...
echo.
set "STADIA_HID_STRIP_ID=0"
"%PY%" stadiatool.py flashloader
if errorlevel 1 (
  echo.
  echo   [!] The flashloader could not be loaded. Reconnect in SDP mode and try again.
  echo.
  pause
  goto :L_SDP
)
echo.
echo   Flashloader loaded  -  look for  SDP load result: 0x88888888  above.
echo   Windows now sees a new USB device: 15A2:0073. It usually starts on the wrong
echo   driver  -  Windows' own HID driver  -  and needs WinUSB, installed with Zadig:
echo.
echo     1. Download and run Zadig as administrator:  https://zadig.akeo.ie/
echo     2. Options  -  List All Devices
echo     3. Select 15A2:0073   -  it may be called USB COMPOSITE DEVICE
echo     4. Target driver: WinUSB, then click Replace Driver
echo.
echo   Do NOT unplug the controller  -  the flashloader lives in RAM and would be lost.
echo.
pause

:L_LOADER_CHECK
echo.
echo   Checking the flashloader with check.py ...
echo.
"%PY%" -I "%CHECK%" loader
if not errorlevel 1 goto :L_FLASH
echo.
echo   [!] The flashloader 15A2:0073 is not reachable yet.
echo       - Not listed in Device Manager at all: the controller was unplugged.
echo       - Listed, but with the wrong driver: replace its driver with WinUSB in Zadig.
echo.
choice /c RSQ /n /m "   [R]etry check  /  [S] go back to SDP mode and reload the flashloader  /  [Q]uit: "
if errorlevel 3 goto :L_END
if errorlevel 2 goto :L_SDP
goto :L_LOADER_CHECK

rem ------------------------------------------------------------------- step 6
:L_FLASH
call :section "6/7  Write the v4.5.1 firmware  -  stock deadzones"
echo   Firmware : %FW%
echo   Deadzones: stock  -  stick 12.5 percent, trigger 10 percent
echo.
echo   WARNING: this erases and rewrites the application firmware.
echo            Do not unplug, do not close this window, do not sleep the PC.
echo.
pause
"%PY%" -I "%CHECK%" loader
if errorlevel 1 goto :L_LOADER_CHECK
set "STADIA_HID_STRIP_ID=1"
"%PY%" stadiatool.py flash_firmware "%FW%"
if errorlevel 1 (
  echo.
  echo   [!] The firmware write reported an error. Keep the controller connected,
  echo       save the output above and read Troubleshooting in README.md, then retry.
  echo.
  pause
  exit /b 1
)
echo.
echo   Firmware written. Waiting for the controller to reboot as an Xbox pad ...
set /a TRIES=0

:L_FLASH_POLL
timeout /t 2 /nobreak >nul
call :xbox_found
if defined FOUND goto :L_TEST
set /a TRIES+=1
if %TRIES% LSS 15 goto :L_FLASH_POLL
echo   [!] No Xbox controller appeared within 30 seconds.
echo       Unplug and replug the controller, then test with joy.cpl.
echo.
rem ------------------------------------------------------------------- step 7
:L_TEST
call :section "7/7  Test, pair over Bluetooth, extra buttons"
if defined FOUND echo   Windows sees the controller:  %FOUND%
if not defined FOUND echo   Windows did not report an Xbox device yet  -  check joy.cpl.
echo.
echo   Wired test:  run  joy.cpl  -  select Xbox 360 Controller for Windows,
echo   Properties  -  Test, then move both sticks, press the buttons and squeeze
echo   the triggers.
echo.
echo   Bluetooth:  unplug USB, turn the controller on, hold Stadia + Y until the ring
echo   pulses orange, then pair "Xbox Wireless Controller" in Windows settings.
echo.
echo   Extra buttons on the v4.5.1 firmware:
echo     - Tap Assistant:           cycle the 4 LED modes
echo     - Hold Assistant:          sniper mode  -  half right-stick sensitivity
echo     - Capture:                 Xbox Share over Bluetooth
echo     - Capture + Assistant:     show the live battery colour for 2.5 seconds
echo.
echo   The prebuilt firmware keeps the stock deadzones.
echo.
echo ============================================================================
echo   All done. You can close this window now.
echo ============================================================================
echo.
pause
goto :L_END

rem ===========================================================================
rem  Subroutines
rem ===========================================================================

:section
echo.
echo ============================================================================
echo   %~1
echo ============================================================================
echo.
exit /b

:verify_hash
setlocal EnableDelayedExpansion
set "HASH="
for /f "usebackq delims=" %%h in (`powershell -NoProfile -Command "(Get-FileHash -LiteralPath '%~1' -Algorithm SHA256).Hash" 2^>nul`) do set "HASH=%%h"
if /i "!HASH!"=="%~2" (endlocal & exit /b 0)
echo   [!] SHA-256 mismatch for %~nx1
echo       expected %~2
echo       got      !HASH!
endlocal
exit /b 1

:burn_check
set "STATE="
set "NOTE="
if exist "%TEMP%\stadia_burn_cli.txt" del /q "%TEMP%\stadia_burn_cli.txt"
start "" /wait "%BURN_EXE%" --check
if not exist "%TEMP%\stadia_burn_cli.txt" exit /b 1
for /f "usebackq tokens=1" %%a in (`findstr /b /c:"state=" "%TEMP%\stadia_burn_cli.txt"`) do set "STATE=%%a"
for /f "tokens=2 delims==" %%s in ("%STATE%") do set "STATE=%%s"
for /f "usebackq delims=" %%l in (`findstr /v /b /c:"state=" "%TEMP%\stadia_burn_cli.txt"`) do set "NOTE=%%l"
exit /b 0

:xbox_found
set "FOUND="
for /f "delims=" %%l in ('pnputil /enum-devices /connected ^| findstr /i "Xbox"') do set "FOUND=%%l"
exit /b

:L_END
echo.
echo   Bye.
exit /b 0
