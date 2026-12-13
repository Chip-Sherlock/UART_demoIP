@echo off
setlocal

:: 1. Check user local python (common on Windows without global PATH)
if exist "%LOCALAPPDATA%\Python\bin\python.exe" (
    "%LOCALAPPDATA%\Python\bin\python.exe" "%~dp0check_mutant.py" %*
    exit /b %errorlevel%
)

:: 2. Check standard Python launcher (py.exe)
where py >nul 2>&1
if %errorlevel% equ 0 (
    py -3 "%~dp0check_mutant.py" %*
    exit /b %errorlevel%
)

:: 3. Check python in PATH
where python >nul 2>&1
if %errorlevel% equ 0 (
    python "%~dp0check_mutant.py" %*
    exit /b %errorlevel%
)

:: 4. Check python3 in PATH
where python3 >nul 2>&1
if %errorlevel% equ 0 (
    python3 "%~dp0check_mutant.py" %*
    exit /b %errorlevel%
)

:: 5. Search Programs/Python directories
for /d %%D in ("%LOCALAPPDATA%\Programs\Python\Python*") do (
    if exist "%%D\python.exe" (
        "%%D\python.exe" "%~dp0check_mutant.py" %*
        exit /b %errorlevel%
    )
)
for /d %%D in ("%ProgramFiles%\Python*") do (
    if exist "%%D\python.exe" (
        "%%D\python.exe" "%~dp0check_mutant.py" %*
        exit /b %errorlevel%
    )
)

:: Fallback attempt
python "%~dp0check_mutant.py" %*
exit /b %errorlevel%
