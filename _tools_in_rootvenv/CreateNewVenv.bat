@echo off
setlocal

:: --- 設定エリア ---
:: starterフォルダのパス
set "STARTER_PATH=..\_tools\starter"
:: ----------------

cd /d "%~dp0"

:: starterフォルダの存在確認
if not exist "%STARTER_PATH%" (
    echo [エラー] starterフォルダが見つかりません: %STARTER_PATH%
    pause
    exit /b 1
)

:: venv名の入力
set "VENV_NAME="
set /p VENV_NAME=作成するvenv名を入力してください:
if "%VENV_NAME%"=="" (
    echo [エラー] venv名が入力されていません。
    pause
    exit /b 1
)

:: 同名フォルダの存在確認
if exist "%VENV_NAME%" (
    echo [エラー] 同名のフォルダが既に存在します: %VENV_NAME%
    pause
    exit /b 1
)

:: venv作成
echo venv "%VENV_NAME%" を作成しています...
python -m venv "%VENV_NAME%"
if errorlevel 1 (
    echo [エラー] venvの作成に失敗しました。Pythonがインストールされているか確認してください。
    pause
    exit /b 1
)

:: starterの中身をコピー（隠しファイル含む）
echo starterの中身をコピーしています...
xcopy /e /i /h /k /y "%STARTER_PATH%\*" "%VENV_NAME%\" >nul
if errorlevel 1 (
    echo [エラー] starterのコピーに失敗しました。
    pause
    exit /b 1
)

echo.
echo 完了しました: %VENV_NAME%

:: 完了通知音
rundll32 user32.dll,MessageBeep

pause
