@echo off
rem Run a RISC-V program from PowerShell or cmd:   .\run.cmd programs\game.riv [-tokens] [-ast] [-s] [-d] [-norun]
bash "%~dp0run.sh" %*
