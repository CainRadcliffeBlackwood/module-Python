@echo off
setlocal enabledelayedexpansion

:: ============================================================
::  CALL_InitializingPackages_ToAllVenv.bat
::  役割: 各venvの tools\InitializingPackages.bat を順に呼び出す。
::        tools が無い / 当該batが無い venv はスキップする。
::
::  [仕様メモ]
::   ・呼び出し先は自身で cd するため、1件ごとにカレントを戻す。
::   ・呼び出し先の末尾には pause があるため < nul で自動送りし、
::     全venvを止まらずに処理する（結果は最後にまとめて出す）。
:: ============================================================

set "ROOT=%~dp0"
cd /d "%ROOT%"

set /a CNT_OK=0
set /a CNT_SKIP=0
set /a CNT_NG=0
set "LIST_OK="
set "LIST_SKIP="
set "LIST_NG="

echo ============================================================
echo  各venvの InitializingPackages.bat を順に実行します
echo ============================================================

for /d %%D in (*) do call :RUNONE "%%~D"

echo.
echo ============================================================
echo  結果: 完了 !CNT_OK! 件 / スキップ !CNT_SKIP! 件 / 失敗 !CNT_NG! 件
echo ============================================================
if not "!LIST_OK!"==""   echo  完了    :!LIST_OK!
if not "!LIST_SKIP!"=="" echo  スキップ:!LIST_SKIP!
if not "!LIST_NG!"==""   echo  失敗    :!LIST_NG!
echo.
pause
exit /b 0


:: ------------------------------------------------------------
::  1つのvenvを処理する（引数: venvフォルダ名）
:: ------------------------------------------------------------
:RUNONE
set "VENV=%~1"

:: venv以外のフォルダは対象外（メッセージも出さない）
if not exist "%VENV%\Scripts\python.exe" goto :eof

:: tools フォルダが無い場合はスキップ
if not exist "%VENV%\tools\" (
    set /a CNT_SKIP+=1
    set "LIST_SKIP=!LIST_SKIP! %VENV%"
    echo [スキップ] %VENV% : tools フォルダがありません
    goto :eof
)

:: 呼び出す bat が無い場合はスキップ
if not exist "%VENV%\tools\InitializingPackages.bat" (
    set /a CNT_SKIP+=1
    set "LIST_SKIP=!LIST_SKIP! %VENV%"
    echo [スキップ] %VENV% : InitializingPackages.bat がありません
    goto :eof
)

echo.
echo ------------------------------------------------------------
echo  [実行] %VENV%
echo ------------------------------------------------------------

:: 呼び出し先は末尾に pause があるため < nul で自動送りする
call "%VENV%\tools\InitializingPackages.bat" < nul
set "RC=%errorlevel%"

:: 呼び出し先が cd で移動するため、必ず元の場所へ戻す
cd /d "%ROOT%"

if not "%RC%"=="0" (
    set /a CNT_NG+=1
    set "LIST_NG=!LIST_NG! %VENV%"
    echo   -^> 失敗 ^(exit=%RC%^)
) else (
    set /a CNT_OK+=1
    set "LIST_OK=!LIST_OK! %VENV%"
    echo   -^> 完了
)
goto :eof
