@echo off
echo ========================================
echo   Initializing Backend Module
echo ========================================
echo.
echo Checking dependencies...
call dart pub get
echo.
echo Initializing backend database module
echo Press Ctrl+C to stop
echo.
dart run lib/server.dart
