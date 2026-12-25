@echo off
setlocal EnableExtensions DisableDelayedExpansion
chcp 65001 >nul
set "patchFile=%~dp0tongji-track-v2026.10.29.patch"
if not exist "%~dp0..\rea-analysis\map\campus-data.json" (
    echo 请将整个 patches 文件夹放到 v2026.10.29 干净版中，与启动.cmd 同级。
    goto failed
)
if not exist "%patchFile%" (
    echo 未找到同济操场补丁，请重新复制整个 patches 文件夹。
    goto failed
)
where.exe git.exe >nul 2>nul
if errorlevel 1 (
    echo 应用或撤销补丁需要 Git for Windows。
    goto failed
)

rem Ignore any parent repository so git apply uses the extracted release as its root.
for %%D in ("%~dp0..\..") do set "GIT_CEILING_DIRECTORIES=%%~fD"
echo 请先关闭控制台。此补丁适用于原版 v2026.10.29。
set "direction="
choice /C 12Q /N /M "1 应用同济操场补丁    2 撤销补丁    Q 退出 "
if errorlevel 3 exit /b 0
if not errorlevel 1 exit /b 1
if errorlevel 2 set "direction=--reverse"

git.exe -C "%~dp0.." -c core.autocrlf=false -c core.whitespace=cr-at-eol -c core.quotePath=false apply %direction% --check --verbose "%patchFile%"
if errorlevel 1 goto failed
git.exe -C "%~dp0.." -c core.autocrlf=false -c core.whitespace=cr-at-eol -c core.quotePath=false apply %direction% --verbose "%patchFile%"
if errorlevel 1 goto failed
echo 操作完成。可以用干净版中的校验文件.cmd 核对文件。
pause
exit /b 0

:failed
echo 操作未完成，请检查上方提示。
pause
exit /b 1
