@echo off
rem Run a RISC-V program from PowerShell or cmd:   .\run.cmd programs\game.riv [-tokens] [-ast] [-s] [-d]
bash "%~dp0run.sh" %*
