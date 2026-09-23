@echo off
setlocal enabledelayedexpansion

:: ============================================================
:: UpdatePlaywrightVersionToAllVenv.bat  (旧 InstallPlaywrightBrowser.bat)
::
:: 目的: playwrightを使っている全venvのバージョンを揃える。
:: myPackageのpyproject.tomlはplaywrightをバージョン固定していないため、
:: 各venvは「最後にInitializingPackages.batを回した時点の最新版」がバラバラに
:: 入り続ける。venvごとにバージョンが違うと、配布キット側の
:: バージョン合わせ(SyncPlaywrightVersion.bat)をプロジェクトごとに
:: 毎回追いかける必要が生じ、事故りやすい。
:: 定期的に本batを実行し、全venvを最新の同一バージョンに揃えること。
::
:: 処理内容:
::   1) playwrightが入っている全venvを見つけ、それぞれ最新へ更新する
::   2) 開発機での動作確認用に、いずれかのvenvでChromium本体も最新へ更新する
::      (ブラウザ本体はvenvでなくPC共通の場所に入るので1回でよい)
::
:: 実行後、配布予定の各プロジェクトでは忘れずに
:: _tools配下の PlaywrightBrowserInstaller\SyncPlaywrightVersion.bat を実行すること。
:: ============================================================

set "FOUND_ANY=0"

echo playwrightが導入済みの全venvを更新します...
echo.

for /d %%D in (*) do (
    if exist "%%D\Scripts\python.exe" (
        "%%D\Scripts\python.exe" -m pip show playwright >nul 2>&1
        if !errorlevel! equ 0 (
            set "FOUND_ANY=1"
            echo [%%D] playwrightを最新へ更新します...
            "%%D\Scripts\python.exe" -m pip install --upgrade playwright
        )
    )
)

if "!FOUND_ANY!"=="0" (
    echo [エラー] playwrightがインストールされているvenvが見つかりませんでした。
    echo 先に対象venvで InitializingPackages.bat を実行してください。
    goto :end
)

echo.
echo 開発機での動作確認用に、Chromium本体も更新します...
for /d %%D in (*) do (
    if exist "%%D\Scripts\python.exe" (
        "%%D\Scripts\python.exe" -m pip show playwright >nul 2>&1
        if !errorlevel! equ 0 (
            "%%D\Scripts\python.exe" -m playwright install chromium
            goto :done
        )
    )
)

:done
echo.
echo 完了しました。配布予定の各プロジェクトでは、忘れずに
echo _tools配下の PlaywrightBrowserInstaller\SyncPlaywrightVersion.bat も実行してください。

:end
:: 完了通知音
rundll32 user32.dll,MessageBeep

pause
