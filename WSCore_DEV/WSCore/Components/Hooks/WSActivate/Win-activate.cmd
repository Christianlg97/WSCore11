@echo off
:: Ejecución del comando remoto
echo   ####################################################
echo   # Activador de Windows y Office (By Christianlg97) #
echo.  ####################################################

whoami /groups | find "Administradores" >nul
if %errorlevel%==0 (
    echo.
    echo [INFO:] Bien!, Cuentas con permisos de administrador.
    echo.
) else (
    echo.
    echo [Advertencia!:] El script no cuenta con permisos de administrador,
    echo                 se solicitaran mas tarde.
    echo.
    pause
    exit
)
echo  _______________________________________________________________________________________
echo.
echo   [INSTRUCCIONES ACTIVACION DE WINDOWS:] 
echo - Asegurate de ejecutar el Activador como administrador.
echo - Cuando cargue el Menu del Script "Activation Methods", presiona la tecla [1] "HWID".
echo - Espera a que finalice el proceso y luego pulsa la tecla [0] Para salir.
echo - finalmente pulsa enter para finalizar.
echo.
echo  _______________________________________________________________________________________
echo.
echo   [INSTRUCCIONES ACTIVACION DE OFFICE:] 
echo - Asegurate de instalado correctamente tu paquete office preferido.
echo - Cuando cargue el Menu del Script "Activation Methods", presiona la tecla [2] "Ohook".
echo - Espera a que finalice el proceso y luego pulsa la tecla [0] Para salir.
echo - finalmente pulsa enter para finalizar.
echo.
echo  _______________________________________________________________________________________
echo.
pause
powershell -Command "irm https://get.activated.win | iex"

:: Finaliza el script
echo.
echo [INFO:] Pulsa Enter cerrar el programa.
echo.
pause
exit
