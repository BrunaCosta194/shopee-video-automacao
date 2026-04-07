@echo off
setlocal enabledelayedexpansion

set FFMPEG=C:\ffmpeg\bin\ffmpeg.exe
cd /d C:\shopee-automacao

echo =========================
echo AUTOMACAO SHOPEE
echo =========================
pause


REM OVERLAY ALEATORIO
set /a OVC=0

for %%i in (fotos\preto*.png fotos\branco*.png) do (
set /a OVC+=1
set OV!OVC!=%%i
)

if !OVC! EQU 0 (
echo Overlay nao encontrado
pause
exit
)

set /a RANDOV=%random% %% !OVC! + 1
call set OVERLAY=%%OV!RANDOV!%%

echo Overlay escolhido: !OVERLAY!

:loop

set FOTO=
set VIDEO=
set LINK=

REM FOTO
for %%i in (entrada\*.jpg entrada\*.png entrada\*.jpeg entrada\*.webp) do (
set FOTO=%%i
goto foto_ok
)
:foto_ok

REM VIDEO
for %%i in (entrada\*) do (
set EXT=%%~xi
if /I "!EXT!"==".mp4" set VIDEO=%%i
if /I "!EXT!"==".mov" set VIDEO=%%i
if /I "!EXT!"==".mkv" set VIDEO=%%i
if /I "!EXT!"==".avi" set VIDEO=%%i
if /I "!EXT!"==".webm" set VIDEO=%%i
if /I "!EXT!"==".m4v" set VIDEO=%%i

if defined VIDEO goto video_ok
)

:video_ok

REM LINK
for %%i in (entrada\*.txt) do (
set LINK=%%i
goto link_ok
)
:link_ok

if not defined FOTO goto fim
if not defined VIDEO goto fim
if not defined LINK goto fim

set NOME=produto_%random%_%random%

echo.
echo =========================
echo Processando !NOME!
echo =========================

REM RANDOM
set /a CORTE=%random% %% 3

set /a SPEED=%random% %% 2
if !SPEED! == 0 set VEL=1.000
if !SPEED! == 1 set VEL=1.002

set FPS=30

echo Corte: !CORTE!
echo Velocidade: !VEL!
echo FPS: !FPS!

REM VELOCIDADE SUAVE
set /a SPEED=%random% %% 2
if !SPEED! == 0 set VEL=1.000
if !SPEED! == 1 set VEL=1.001

REM MICRO ZOOM 1.00 - 1.02
set /a ZOOM=%random% %% 2
if !ZOOM! == 0 set ZOOMF=1.01
if !ZOOM! == 1 set ZOOMF=1.02

REM SHIFT POSICAO
set /a SHIFTX=%random% %% 6
set /a SHIFTY=%random% %% 6

REM FPS VARIAVEL
set /a FPSR=%random% %% 3
if !FPSR! == 0 set FPS=29.97
if !FPSR! == 1 set FPS=30
if !FPSR! == 2 set FPS=30.01

echo Corte: !CORTE!
echo Velocidade: !VEL!
echo Zoom: !ZOOMF!
echo ShiftX: !SHIFTX!
echo ShiftY: !SHIFTY!
echo FPS: !FPS!

REM INTRO RANDOM
set /a INTRO=%random% %% 3

echo Tipo intro: !INTRO!

if !INTRO! == 0 (

%FFMPEG% -y ^
-loop 1 -t 2 -i "!FOTO!" ^
-i "!OVERLAY!" ^
-filter_complex "[0:v]scale=1080:1920,setsar=1[v0];[1:v]scale=450:-1[ov];[v0][ov]overlay=W-w-40:H-h-60" ^
-c:v libx264 ^
-r 30 ^
-pix_fmt yuv420p ^
intro.mp4

)

if !INTRO! == 1 (

%FFMPEG% -y ^
-loop 1 -t 2 -i "!FOTO!" ^
-i "!OVERLAY!" ^
-filter_complex "[0:v]scale=1100:2000,crop=1080:1920,setsar=1[v0];[1:v]scale=450:-1[ov];[v0][ov]overlay=W-w-40:H-h-60" ^
-c:v libx264 ^
-r 30 ^
-pix_fmt yuv420p ^
intro.mp4

)

if !INTRO! == 2 (

%FFMPEG% -y ^
-loop 1 -t 2 -i "!FOTO!" ^
-filter_complex "scale=1080:1920,setsar=1" ^
-c:v libx264 ^
-r 30 ^
-pix_fmt yuv420p ^
intro.mp4

)

REM VIDEO
%FFMPEG% -y ^
-ss !CORTE! ^
-i "!VIDEO!" ^
-filter_complex "scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,setsar=1,setpts=PTS/!VEL!,fps=!FPS!" ^
-c:v libx264 ^
-c:a aac ^
video.mp4

if not exist video.mp4 (
echo.
echo ERRO NA ETAPA VIDEO
pause
goto loop
)

REM =========================
REM CONCAT COM AUDIO ORIGINAL
REM =========================
%FFMPEG% -y ^
-i intro.mp4 ^
-i video.mp4 ^
-filter_complex "[0:v][1:v]concat=n=2:v=1:a=0[v]" ^
-map "[v]" ^
-map 1:a? ^
-c:v libx264 ^
-c:a aac ^
-map_metadata -1 ^
-metadata title= ^
-metadata comment= ^
-metadata description= ^
-metadata encoder= ^
-metadata artist= ^
-metadata album= ^
-metadata creation_time= ^
-video_track_timescale 30000 ^
"prontos\!NOME!.mp4"

echo.
echo Verificando saida...

if exist prontos\!NOME!.mp4 (

echo Video criado com sucesso

if exist "!LINK!" (
copy /Y "!LINK!" "prontos\!NOME!.txt" >nul
) else (
echo ERRO: link nao encontrado
)

move "!FOTO!" usados\ >nul
move "!VIDEO!" usados\ >nul
move "!LINK!" usados\ >nul

del intro.mp4 >nul 2>&1
del video.mp4 >nul 2>&1

) else (

echo ERRO no processamento

move "!FOTO!" erro\ >nul
move "!VIDEO!" erro\ >nul
move "!LINK!" erro\ >nul

del intro.mp4 >nul 2>&1
del video.mp4 >nul 2>&1

echo Arquivos movidos para pasta ERRO
echo Continuando lote...

)

goto loop

:fim
echo.
echo FINALIZADO
pause