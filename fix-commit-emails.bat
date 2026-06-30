@echo off
chcp 65001 >nul
cd /d "%~dp0"
set GIT_PAGER=cat
set PAGER=cat
echo ============================================
echo   Gaza-s-Memory-Platform - Fix Commit Emails
echo ============================================
echo.
echo Running from folder:
echo   %cd%
echo.
echo.
echo This script will:
echo   1. Verify you are in the correct project folder
echo   2. Rewrite old commits that used you@example.com
echo      to use am.farani@std.alaqsa.edu.ps instead
echo   3. Show you the result for review
echo   4. STOP before pushing - you must approve the push yourself
echo.
echo A backup already exists at:
echo   Gaza-s-Memory-Platform-backup
echo.
pause

REM --- Step 1: Confirm we are inside a git repo ---
git rev-parse --is-inside-work-tree >nul 2>&1
if errorlevel 1 (
    echo.
    echo ERROR: This does not look like a git project folder.
    echo Please copy this script into the Gaza-s-Memory-Platform folder
    echo and run it again from there.
    echo.
    pause
    exit /b 1
)

echo.
echo [OK] Confirmed: this is a git project folder.
echo.

REM --- Step 2: Show current state before touching anything ---
echo --------------------------------------------
echo Current commit history (before fix):
echo --------------------------------------------
git log --format="%%h %%ad %%an <%%ae>" --date=short
echo --------------------------------------------
echo.
pause

REM --- Step 3: Rewrite history using git filter-branch (no Python needed) ---
echo.
echo Rewriting commit author/committer email for old commits...
echo This may take a moment, please wait...
echo.

REM Write a standalone shell script file using simple echo lines.
REM Each line below is a plain literal line with no special cmd.exe syntax,
REM so this is safe regardless of how cmd.exe parses quotes or carets.
del rewrite_emails.sh >nul 2>&1
echo #!/bin/sh > rewrite_emails.sh
echo git filter-branch -f --env-filter ' >> rewrite_emails.sh
echo OLD_EMAIL="you@example.com" >> rewrite_emails.sh
echo NEW_EMAIL="am.farani@std.alaqsa.edu.ps" >> rewrite_emails.sh
echo NEW_NAME="Ahmed Farani" >> rewrite_emails.sh
echo if test "$GIT_AUTHOR_EMAIL" = "$OLD_EMAIL" >> rewrite_emails.sh
echo then >> rewrite_emails.sh
echo     export GIT_AUTHOR_EMAIL="$NEW_EMAIL" >> rewrite_emails.sh
echo     export GIT_AUTHOR_NAME="$NEW_NAME" >> rewrite_emails.sh
echo fi >> rewrite_emails.sh
echo if test "$GIT_COMMITTER_EMAIL" = "$OLD_EMAIL" >> rewrite_emails.sh
echo then >> rewrite_emails.sh
echo     export GIT_COMMITTER_EMAIL="$NEW_EMAIL" >> rewrite_emails.sh
echo     export GIT_COMMITTER_NAME="$NEW_NAME" >> rewrite_emails.sh
echo fi >> rewrite_emails.sh
echo ' --tag-name-filter cat -- --all >> rewrite_emails.sh

set FILTER_BRANCH_SQUELCH_WARNING=1

REM Locate bash.exe: try PATH first, fall back to the default Git install location.
where bash >nul 2>&1
if errorlevel 1 (
    if exist "C:\Program Files\Git\bin\bash.exe" (
        set BASH_EXE="C:\Program Files\Git\bin\bash.exe"
    ) else (
        echo.
        echo ERROR: Could not find bash.exe ^(part of Git for Windows^).
        echo This script needs it to safely rewrite commit history.
        echo Please make sure Git for Windows is installed, then try again.
        echo.
        pause
        exit /b 1
    )
) else (
    set BASH_EXE=bash
)

%BASH_EXE% rewrite_emails.sh

set FILTER_RESULT=%errorlevel%
del rewrite_emails.sh >nul 2>&1

if not %FILTER_RESULT%==0 (
    echo.
    echo ERROR: Something went wrong during the rewrite.
    echo Your project was NOT changed in a way that affects GitHub yet.
    echo If you are unsure, restore from the backup folder and ask for help.
    echo.
    pause
    exit /b 1
)

echo.
echo [OK] Rewrite finished.
echo.

REM --- Step 4: Show the result for manual verification ---
echo --------------------------------------------
echo Commit history AFTER fix (please check this carefully):
echo --------------------------------------------
git log --format="%%h %%ad %%an <%%ae>" --date=short
echo --------------------------------------------
echo.
echo Look through the list above.
echo Every line should now show: am.farani@std.alaqsa.edu.ps
echo If you still see you@example.com anywhere, DO NOT push.
echo Take a screenshot and ask before continuing.
echo.
pause

REM --- Step 5: STOP. Do not push automatically. ---
echo.
echo ============================================
echo   NOTHING has been pushed to GitHub yet.
echo ============================================
echo.
echo If, and only if, the list above looks correct
echo (every commit shows your real email), you can push with:
echo.
echo     git push origin main --force
echo.
echo This script will NOT run that command for you.
echo Please review the result first.
echo.
pause
