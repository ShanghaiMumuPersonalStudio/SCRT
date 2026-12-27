@echo off
setlocal enabledelayedexpansion
chcp 936 >nul
set "self_path=%~s0"
set "self_name=%~n0%"
set "self_ext=%~x0"
rem 命令行支持：参数解析
set "ARG_HELP=F"
set "ARG_SET=F"
set "ARG_START=F"
set "ARG_UNINSTALL=F"
set "ARG_NET=F"
set "ARG_CLEAN=F"
set "ARG_REPAIR=F"
set "ARG_SILENT="
set "ARG_RECOVERY="
set "ARG_ADVANCE="
set "ARG_CC="
set "ARG_AUTORUN="
set "ARG_SFC="
set "ARG_MRT="
set "ARG_RUNDIR="
set "ARG_RUNDIR_SET=F"
set "ARG_ERR="
rem 值选项的错误标志
set "ERR_RUNDIR=F"
:scrt_arg_loop
if "%~1"=="" goto :scrt_arg_done
set "a=%~1"
if /i "!a!"=="--help" goto :scrt_arg_help
if /i "!a!"=="-h" goto :scrt_arg_help
if /i "!a!"=="--set" goto :scrt_arg_set
if /i "!a!"=="--net" goto :scrt_arg_net
if /i "!a!"=="-n" goto :scrt_arg_net
if /i "!a!"=="--clean" goto :scrt_arg_clean
if /i "!a!"=="-c" goto :scrt_arg_clean
if /i "!a!"=="--repair" goto :scrt_arg_repair
if /i "!a!"=="-r" goto :scrt_arg_repair
if /i "!a!"=="--start" goto :scrt_arg_start
if /i "!a!"=="--uninstall" goto :scrt_arg_uninstall
if /i "!a!"=="--run-dir" goto :scrt_arg_rundir
if /i "!a!"=="-d" goto :scrt_arg_rundir
if /i "!a!"=="--clean-cfg" goto :scrt_arg_cc
if /i "!a!"=="-cc" goto :scrt_arg_cc
if /i "!a!"=="--auto-run" goto :scrt_arg_autorun
if /i "!a!"=="-a" goto :scrt_arg_autorun
if /i "!a!"=="--slient" goto :scrt_arg_silent
if /i "!a!"=="--silent" goto :scrt_arg_silent
if /i "!a!"=="-s" goto :scrt_arg_silent
if /i "!a!"=="--recovery" goto :scrt_arg_recovery
if /i "!a!"=="-rc" goto :scrt_arg_recovery
if /i "!a!"=="--advance" goto :scrt_arg_advance
if /i "!a!"=="-adv" goto :scrt_arg_advance
set "ARG_ERR=未知选项（!a!）"
goto :scrt_arg_fail
:scrt_arg_help
set "ARG_HELP=T"
shift
goto :scrt_arg_loop
:scrt_arg_set
set "ARG_SET=T"
shift
goto :scrt_arg_loop
:scrt_arg_net
set "ARG_NET=T"
shift
goto :scrt_arg_loop
:scrt_arg_clean
set "ARG_CLEAN=T"
shift
goto :scrt_arg_loop
:scrt_arg_repair
set "ARG_REPAIR=T"
shift
goto :scrt_arg_loop
:scrt_arg_start
set "ARG_START=T"
shift
goto :scrt_arg_loop
:scrt_arg_uninstall
set "ARG_UNINSTALL=T"
shift
goto :scrt_arg_loop
:scrt_arg_rundir
shift
set "next=%~1"
if "!next!"=="" (
    set "ERR_RUNDIR=T"
    goto :scrt_arg_loop
)
set "ARG_RUNDIR=!next!"
set "bs=\"
:scrt_arg_rundir_trim
if "!ARG_RUNDIR:~-1!"=="!bs!" (
    set "ARG_RUNDIR=!ARG_RUNDIR:~0,-1!"
    goto :scrt_arg_rundir_trim
)
set "ARG_RUNDIR_SET=T"
shift
goto :scrt_arg_loop
:scrt_arg_cc
set "v="
set "next=%~2"
if /i "!next!"=="enable" (
    set "v=T"
    shift
) else if /i "!next!"=="disable" (
    set "v=F"
    shift
) else (
    set "v=T"
)
set "ARG_CC=!v!"
shift
goto :scrt_arg_loop
:scrt_arg_autorun
set "v="
set "next=%~2"
if /i "!next!"=="enable" (
    set "v=T"
    shift
) else if /i "!next!"=="disable" (
    set "v=F"
    shift
) else (
    set "v=T"
)
set "ARG_AUTORUN=!v!"
shift
goto :scrt_arg_loop
:scrt_arg_silent
set "v=on"
set "next=%~2"
if /i "!next!"=="enable" (
    set "v=T"
    shift
) else if /i "!next!"=="disable" (
    set "v=F"
    shift
)
set "ARG_SILENT=!v!"
shift
goto :scrt_arg_loop
:scrt_arg_recovery
set "v=on"
set "next=%~2"
if /i "!next!"=="enable" (
    set "v=T"
    shift
) else if /i "!next!"=="disable" (
    set "v=F"
    shift
)
set "ARG_RECOVERY=!v!"
shift
goto :scrt_arg_loop
:scrt_arg_advance
set "v=on"
set "next=%~2"
if /i "!next!"=="enable" (
    set "v=T"
    shift
) else if /i "!next!"=="disable" (
    set "v=F"
    shift
)
set "ARG_ADVANCE=!v!"
shift
goto :scrt_arg_loop
:scrt_arg_done
rem 参数合法性校验
if "!ERR_RUNDIR!"=="T" set "ARG_ERR=--run-dir 或 -d 缺少路径参数"
if defined ARG_ERR goto :scrt_arg_fail
if "!ARG_SET!"=="T" goto :scrt_val_setmode
if not defined ARG_CC goto :scrt_val_nocc
set "ARG_ERR=--clean-cfg 或 -cc 必须和 --set 一起使用"
goto :scrt_arg_fail
:scrt_val_nocc
if not defined ARG_AUTORUN goto :scrt_val_noauto
set "ARG_ERR=--auto-run 或 -a 必须和 --set 一起使用"
goto :scrt_arg_fail
:scrt_val_noauto
if not "!ARG_RUNDIR_SET!"=="T" goto :scrt_val_nodir
set "ARG_ERR=--run-dir 或 -d 必须和 --set 一起使用"
goto :scrt_arg_fail
:scrt_val_nodir
rem 单次运行选项不接受 enable|disable 参数
if not defined ARG_SILENT goto :scrt_val_sil2
if "!ARG_SILENT!"=="on" goto :scrt_val_sil2
set "ARG_ERR=--silent 或 -s 的 enable|disable 参数必须和 --set 一起使用"
goto :scrt_arg_fail
:scrt_val_sil2
if not defined ARG_RECOVERY goto :scrt_val_rec2
if "!ARG_RECOVERY!"=="on" goto :scrt_val_rec2
set "ARG_ERR=--recovery 或 -rc 的 enable|disable 参数必须和 --set 一起使用"
goto :scrt_arg_fail
:scrt_val_rec2
if not defined ARG_ADVANCE goto :scrt_val_prep
if "!ARG_ADVANCE!"=="on" goto :scrt_val_prep
set "ARG_ERR=--advance 或 -adv 的 enable|disable 参数必须和 --set 一起使用"
goto :scrt_arg_fail
:scrt_val_setmode
rem --set 与运行部分、初始化、卸载互斥
if "!ARG_START!"=="T" set "ARG_ERR=--set 不能和 --start 一起使用"
if "!ARG_UNINSTALL!"=="T" set "ARG_ERR=--set 不能和 --uninstall 一起使用"
if "!ARG_NET!"=="T" set "ARG_ERR=--set 不能和 --net 一起使用"
if "!ARG_CLEAN!"=="T" set "ARG_ERR=--set 不能和 --clean 一起使用"
if "!ARG_REPAIR!"=="T" set "ARG_ERR=--set 不能和 --repair 一起使用"
if defined ARG_ERR goto :scrt_arg_fail
:scrt_val_prep
rem 命令行调用判断
set "CLI_MODE=F"
if "!ARG_HELP!"=="T" set "CLI_MODE=T"
if "!ARG_SET!"=="T" set "CLI_MODE=T"
if "!ARG_START!"=="T" set "CLI_MODE=T"
if "!ARG_UNINSTALL!"=="T" set "CLI_MODE=T"
if "!ARG_NET!"=="T" set "CLI_MODE=T"
if "!ARG_CLEAN!"=="T" set "CLI_MODE=T"
if "!ARG_REPAIR!"=="T" set "CLI_MODE=T"
if "!ARG_HELP!"=="T" goto :scrt_help
goto :scrt_main_begin
:scrt_arg_fail
echo ERROR:命令行参数错误：!ARG_ERR!
echo 使用 --help 或 -h 查看可用选项。
endlocal
exit /b 1
rem 命令行调用
:scrt_cli_dispatch
if not "!CLI_MODE!"=="T" exit /b 0
if "!ARG_HELP!"=="T" goto :scrt_help
if "!ARG_UNINSTALL!"=="T" goto :scrt_uninstall
if "!ARG_START!"=="T" goto :scrt_start
if "!ARG_SET!"=="T" goto :scrt_set
rem 运行部分：用跳过标志选择要执行的部分，然后进入运行部分起始位置
set "start=%time%"
set "SKIP_NET=T"
set "SKIP_CLEAN=T"
set "SKIP_REPAIR=T"
if "!ARG_NET!"=="T" set "SKIP_NET=F"
if "!ARG_CLEAN!"=="T" set "SKIP_CLEAN=F"
if "!ARG_REPAIR!"=="T" set "SKIP_REPAIR=F"
if "!ARG_SILENT!"=="on" set "auto=T"
if "!ARG_RECOVERY!"=="on" set "sfcs=T"
if "!ARG_ADVANCE!"=="on" set "sfcs=T"
if "!ARG_ADVANCE!"=="on" set "mrts=T"
if "!ARG_REPAIR!"=="T" set "sfcs=T"
if "!ARG_REPAIR!"=="T" if not "!ARG_ADVANCE!"=="on" set "mrts=F"
goto :scrt_run_parts
rem 控制台帮助
:scrt_help
cls
echo ========================================================================================================================
echo  系统清理诊断程序[版本 8.6.0.0 正式版] 命令行帮助
echo ========================================================================================================================
echo 用法：%self_name%%self_ext% [选项]
echo.
echo 【帮助选项】
echo   -h,  --help                         仅显示本帮助信息并立即退出
echo.
echo 【设置选项】必须带 --set，未指定的设置项会自动设为禁用
echo        --advance [enable^|disable]    设置增强模式（通过 mrt 删除可疑文件，需恢复模式开启）
echo   -a,  --auto-run [enable^|disable]   设置自动运行（禁用时同时删除计划任务 SCRT）
echo   -cc, --clean-cfg [enable^|disable]  设置清理配置（cleanmgr 配置 5）
echo   -rc, --recovery [enable^|disable]   设置恢复模式（每次运行自动修复系统文件）
echo   -d,  --run-dir ^<路径^>              设置运行目录；--run-dir default 恢复默认目录
echo        --set                          进入设置模式
echo   -s,  --silent [enable^|disable]     设置静默模式（无延时、无 ping 测试）
echo.
echo 【运行选项】可组合使用，只执行选中的部分
echo   -c,  --clean                        仅执行清理部分
echo   -n,  --net                          仅执行网络连通性测试部分
echo   -r,  --repair                       仅执行修复部分（默认开启恢复模式，忽略设置中的恢复模式）
echo.
echo 【单次运行模式选项】仅对本次运行生效，不得与 --set 同时使用
echo        --advance                      本次运行强制开启增强模式
echo   -rc, --recovery                     本次运行强制开启恢复模式
echo   -s,  --silent                       本次运行强制开启静默模式
echo.
echo 【初始化选项】
echo        --start                        创建运行目录及必要文件（不清除现有设置）
echo.
echo 【卸载选项】
echo        --uninstall                    部署并执行卸载程序 uninstall.bat
echo.
echo 示例：
echo   %self_name%%self_ext% --set -d D:\SCRT -cc enable -s disable -a enable
echo   %self_name%%self_ext% --net --silent
echo   %self_name%%self_ext% -r --advance
echo ========================================================================================================================
endlocal
exit /b 0
rem 设置模式
:scrt_set
echo ECHO:正在应用命令行设置……
rem 1. 运行目录
if not "!ARG_RUNDIR_SET!"=="T" goto :scrt_set_dir_done
if /i "!ARG_RUNDIR!"=="default" goto :scrt_set_dir_default
pushd "!ARG_RUNDIR!" 2>nul
if errorlevel 1 goto :scrt_set_dir_missing
popd
if not exist "!ARG_RUNDIR!\SCRT" md "!ARG_RUNDIR!\SCRT"
reg add "HKLM\SOFTWARE\SCRT" /f >nul
reg add "HKLM\SOFTWARE\SCRT" /v "home" /t REG_SZ /d "!ARG_RUNDIR!\SCRT" /f >nul
set "home=!ARG_RUNDIR!\SCRT\"
echo 运行目录已设置为：!home!
goto :scrt_set_dir_done
:scrt_set_dir_default
reg delete "HKLM\SOFTWARE\SCRT" /v "home" /f >nul 2>nul
set "home=%systemdrive%\SCRT\"
echo 运行目录已恢复默认：!home!
goto :scrt_set_dir_done
:scrt_set_dir_missing
echo ERROR:目录 "!ARG_RUNDIR!" 不存在或无法访问，运行目录保持不变！
:scrt_set_dir_done
if not exist "!home!" md "!home!"
if not exist "!home!logs" md "!home!logs"
set "logf=!home!logs\"
set "logs=!logf!%date_f%.log"
rem 2. 生成设置文件：未指定的设置项一律设为禁用
set "s_cc=F"
set "s_silent=F"
set "s_auto=F"
set "s_sfc=F"
set "s_mrt=F"
if defined ARG_CC if "!ARG_CC!"=="T" set "s_cc=T"
if defined ARG_SILENT if "!ARG_SILENT!"=="T" set "s_silent=T"
if defined ARG_AUTORUN if "!ARG_AUTORUN!"=="T" set "s_auto=T"
if defined ARG_RECOVERY if "!ARG_RECOVERY!"=="T" set "s_sfc=T"
if defined ARG_ADVANCE if "!ARG_ADVANCE!"=="T" set "s_mrt=T"
> "!home!main.set" echo SCRT-main.set:
>>"!home!main.set" echo cleanmgrset:!s_cc!
>>"!home!main.set" echo automode:!s_silent!
>>"!home!main.set" echo startup:!s_auto!
>>"!home!main.set" echo sfcset:!s_sfc!
>>"!home!main.set" echo mrtset:!s_mrt!
rem 3. 自动运行设置与计划任务保持一致
if not "!s_auto!"=="T" goto :scrt_set_su_off
if not "!s_silent!"=="T" goto :scrt_set_su_task
echo start /min "" %SCRT% >"!home!startup.bat"
echo exit >>"!home!startup.bat"
schtasks /create /sc ONLOGON /tn "SCRT" /tr "!home!startup.bat" /f >nul
goto :scrt_set_report
:scrt_set_su_task
schtasks /create /sc ONLOGON /tn "SCRT" /tr %SCRT% /f >nul
goto :scrt_set_report
:scrt_set_su_off
schtasks /delete /tn "SCRT" /f >nul 2>nul
:scrt_set_report
if not exist "!logs!" echo SCRT-cli-set-log >"!logs!"
echo. >>"!logs!"
echo [%date% %time%]set by command line: >>"!logs!"
echo cleanmgrset=!s_cc! >>"!logs!"
echo automode=!s_silent! >>"!logs!"
echo startup=!s_auto! >>"!logs!"
echo sfcset=!s_sfc! >>"!logs!"
echo mrtset=!s_mrt! >>"!logs!"
echo home=!home! >>"!logs!"
echo.
echo 设置结果：
echo   运行目录       ：!home!
echo   清理配置       ：!s_cc!
echo   静默模式       ：!s_silent!
echo   自动运行       ：!s_auto!
echo   恢复模式       ：!s_sfc!
echo   增强模式(mrt)  ：!s_mrt!
echo.
echo 设置已应用，程序退出。
endlocal
exit /b 0
rem 初始化（--start）
:scrt_start
set "st_start=%time%"
echo ECHO:正在初始化SCRT运行环境……
echo [%date% %time%]initialization begin >>"%logs%"
echo [%date% %time%]start time=%st_start% >>"%logs%"
if exist "!home!" goto :scrt_start_home_ok
md "!home!"
if errorlevel 1 goto :scrt_start_home_err
echo [%date% %time%]created directory:!home! >>"%logs%"
goto :scrt_start_logs
:scrt_start_home_ok
echo [%date% %time%]directory already exists:!home! >>"%logs%"
:scrt_start_logs
if exist "!home!logs\" goto :scrt_start_logs_ok
md "!home!logs\"
echo [%date% %time%]created directory:!home!logs\ >>"%logs%"
goto :scrt_start_uns
:scrt_start_logs_ok
echo [%date% %time%]directory already exists:!home!logs\ >>"%logs%"
:scrt_start_uns
if exist "!uns!" goto :scrt_start_uns_ok
call :gen_uns
echo [%date% %time%]created file:!uns! >>"%logs%"
goto :scrt_start_settings
:scrt_start_uns_ok
echo [%date% %time%]file already exists:!uns! >>"%logs%"
:scrt_start_settings
if exist "%set%" goto :scrt_start_settings_ok
rem 设置文件不存在时创建空白设置文件
echo SCRT-main.set: >"%set%"
echo cleanmgrset:F >>"%set%"
echo automode:F >>"%set%"
echo startup:F >>"%set%"
echo sfcset:F >>"%set%"
echo mrtset:F >>"%set%"
echo [%date% %time%]created file:%set% >>"%logs%"
goto :scrt_start_end
:scrt_start_settings_ok
echo [%date% %time%]file already exists:%set% >>"%logs%"
:scrt_start_end
set "st_end=%time%"
echo [%date% %time%]initialization end >>"%logs%"
echo [%date% %time%]end time=!st_end! >>"%logs%"
echo.
echo 初始化完成！
echo 运行目录：!home!
echo 日志文件：%logs%
endlocal
exit /b 0
:scrt_start_home_err
echo ERROR:无法创建运行目录 "!home!"！
echo [%date% %time%]ERROR:create directory failed:!home! >>"%logs%"
endlocal
exit /b 1
rem 卸载（--uninstall）
:scrt_uninstall
echo ECHO:正在部署卸载程序……
set "uns=!home!uninstall.bat"
call :gen_uns
if not exist "!home!uninstall.bat" goto :scrt_uninstall_err
echo [%date% %time%]uninstall.bat deployed:!home!uninstall.bat >>"%logs%"
echo [%date% %time%]uninstall.bat begin >>"%logs%"
echo 卸载程序已部署：!home!uninstall.bat
echo 正在执行卸载程序……
start "" "!home!uninstall.bat"
endlocal
exit /b 0
:scrt_uninstall_err
echo ERROR:卸载程序部署失败！
echo [%date% %time%]uninstall.bat deploy failed >>"%logs%"
endlocal
exit /b 1
rem 生成安全重置（卸载）工具
:gen_uns
echo @echo off >"%uns%"
echo color 0A^&^mode con COLS=120 LINES=50 >>"%uns%"
echo title SCRT安全重置程序 >>"%uns%"
echo echo SCRT安全重置程序[版本 3.0] >>"%uns%"
echo echo 欢迎使用SCRT安全重置程序！ >>"%uns%"
echo echo 继续重置请按任意键（退出请关闭当前窗口） >>"%uns%"
echo pause >>"%uns%"
echo schtasks /delete /tn "SCRT" /f >>"%uns%"
echo echo @echo off ^>"%%temp%%\unstc.bat" >>"%uns%"
echo echo cd %systemdrive%\Windows ^>^>"%%temp%%\unstc.bat" >>"%uns%"
echo echo rd /s /q "%home%" ^>^>"%%temp%%\unstc.bat" >>"%uns%"
echo reg delete HKLM\SOFTWARE\SCRT\ >>"%uns%"
echo echo exit ^>^>"%%temp%%\unstc.bat" >>"%uns%"
echo start %%temp%%\unstc.bat >>"%uns%"
echo exit >>"%uns%"
goto :eof
:scrt_main_begin
color 0A&&mode con COLS=120 LINES=50
echo 制作者：林先生
echo 系统清理诊断程序[版本 8.6.0.0 正式版]
echo 制作者：林先生。制作团队：Shanghai Mumu Personal Studio（上海木木个人工作室）。保留所有权利。
echo THIS APPLICATION IS MADE BY SHANGHAI MUMU PERSONAL STUDIO
echo 本文件已开源，使用GNU通用开源许可证第三版，请访问https://github.com/ShanghaiMumuPersonalStudio/SCRT/！
echo ECHO:初始化中……
echo ECHO:设置中……
echo ECHO:正在设置基础变量……
set d=%self_path%
set v=8.6.0.0 正式版
set name=系统清理诊断程序
set fname=%self_name%
set type=%self_ext%
set date_f=%date:/=%_%time::=%
set date_f=%date_f:.=%
set SCRT="%cd%%fname%%type%"
for /f "tokens=2,* delims=	 " %%a in ('reg query "HKLM\SOFTWARE\SCRT" /v "home" 2^>nul') do (
    set "home=%%b"
)
if defined home if not "!home:~-1!"=="\" set "home=!home!\"
if defined home (
	echo ECHO:已找到SCRT\home注册表项，正在检查有效性！
	if exist "%home%" (
		pushd "%home%" 2>nul
    		if !errorLevel! equ 0 (
        		popd
			echo ECHO:注册表信息有效，正在设置变量
			set logf=%home%logs\
			set subat=%home%startup.bat
			set SFCD=%home%SFC.bat
			set cleanbat=%home%cb.bat
			set set=%home%main.set
			set uns=%home%uns.bat
		) else (
			echo WARNING"%home%" 存在但可能不是一个有效的目录或无法访问
			set logf=%systemdrive%\SCRT\logs\
			set subat=%systemdrive%\SCRT\startup.bat
			set SFCD=%systemdrive%\SCRT\SFC.bat
			set cleanbat=%systemdrive%\SCRT\cb.bat
			set set=%systemdrive%\SCRT\main.set
			set uns=%systemdrive%\SCRT\uns.bat
			set home=%systemdrive%\SCRT\
		)
	) else (
        	echo WARNING:%home%不存在！
		set logf=%systemdrive%\SCRT\logs\
		set subat=%systemdrive%\SCRT\startup.bat
		set SFCD=%systemdrive%\SCRT\SFC.bat
		set cleanbat=%systemdrive%\SCRT\cb.bat
		set set=%systemdrive%\SCRT\main.set
		set uns=%systemdrive%\SCRT\uns.bat
		set home=%systemdrive%\SCRT\
	)
) else (
	echo WARNING:注册表项未找到！
	set logf=%systemdrive%\SCRT\logs\
	set subat=%systemdrive%\SCRT\startup.bat
	set SFCD=%systemdrive%\SCRT\SFC.bat
	set cleanbat=%systemdrive%\SCRT\cb.bat
	set set=%systemdrive%\SCRT\main.set
	set uns=%systemdrive%\SCRT\uns.bat
	set home=%systemdrive%\SCRT\
)
set logs=%logf%%date_f%.log
set cls=cls^&^title %name%^&^ver^&^echo %name%[版本 %v%]^&^echo 制作者：林先生^&^echo.
echo ECHO:基础变量设置完成！
echo.
echo ECHO:自检中……
echo
echo ECHO:正在检查程序运行目录……
if not exist "%home%" (
	pushd "%home%" 2>nul
    	if !errorLevel! neq 0 (
        	popd
		echo ECHO:未找到程序运行目录！正在创建！
		md "%home%"
		md "%home%logs"
		if !errorlevel! == 1 (
			echo ERROR:无法创建运行目录！
		) else (
			echo ECHO:创建成功！
		)
	) else (
		echo ECHO:已找到程序运行目录！无需进行任何操作！
	)
) else (
	echo ECHO:已找到程序运行目录！无需进行任何操作！
)
echo ECHO:自检完成！
echo.
echo ECHO:正在设置错误报告变量……
set auto=F
set su=F
if exist "%set%" (
	type "%set%" | findstr /c:"automode:T" >nul && set auto=T || set auto=F
	type "%set%" | findstr /c:"startup:T" >nul && set su=T || set su=F
)
set sfcs=F
set mrts=F
set suserr=F
set ierr=F
set nperr=F
set cerr=F
set serr=F
set mrterr=F
echo ECHO:设置错误报告变量完成！
echo ECHO:设置自动模式中……
echo ECHO:设置自动模式完成！
echo ECHO:设置完成！
echo ECHO:创建卸载程序中……
call :gen_uns
echo ECHO:创建完成！
echo.
echo ECHO:正在对日志文件进行检查
for /f "delims=" %%c in ('dir /b %logf% ^| find /c /v ""') do set count=%%c
echo ECHO:日志文件数量%count%个
if %count% geq 10 (
    set /a del_count=%count% - 9
    echo ECHO:需删除的日志文件数量!del_count!个
    for /l %%i in (1, 1, !del_count!) do (
        for /f "delims=" %%f in ('dir /b /od %logf%') do (
            set "oldest_file=%%f"
            goto :delete_file
        )
        :delete_file
        del "%logf%!oldest_file!"
        echo 删除文件 "%logf%!oldest_file!"
        )
    )
) else (
    echo 无需删除多余日志文件
)
echo ECHO:已自动保留最新的九个日志文件
echo ---------------------------------------------------------------------------------------------------- >"%logs%"
echo THIS LOG FILE IS CREATED BY SCRT PROGRAM >>"%logs%"
echo SCRT-runbegintime:%date% %time% >>"%logs%"
echo SCRT-vision:%v% >>"%logs%"
echo.
echo SCRT-suserr:%suserr% >>"%logs%"
echo.
echo runbegin >>"%logs%"
echo ---------------------------------------------------------------------------------------------------- >>"%logs%"
echo logbegin: >>"%logs%"
rem 命令行入口
if "!CLI_MODE!"=="T" goto :scrt_cli_dispatch
title 系统清理诊断程序[版本 %v%]
if !errorlevel! == 1 (
	set ierr=T
	echo ERROR:初始化失败！
) 
echo ECHO:初始化完成！
echo ECHO:开始计时！
set start=%time%
color 0A&&mode con COLS=120 LINES=50
cls&&title %name%
echo.
cls&&title 系统清理诊断程序[版本 %v%]
echo ---------------------------------------------------------开源说明------------------------------------------------------
echo 系统清理诊断程序[版本 8.6.0.0 正式版] 
echo.
echo 本程序使用GNU通用开源许可证第三版
echo.
echo GNU通用开源许可证第三版允许他人只有使用、复制、修改和分发本软件，但需要用于任何合法目的，
echo 修改后的新程序必须使用必须含有GNU通用许可证并提供源代码，告知获取源代码的方式，
echo 不得限制他人对软件的使用、复制、修改和分发，严禁通过任意方式增加对用户的额外限制和在
echo 本开源许可证下的任何权利不得被他人剥夺
echo -----------------------------------------------------------------------------------------------------------------------
if %auto% == F (
	TIMEOUT /T 5
)
cls&&title 系统清理诊断程序[版本 %v%]
echo -----------------------------------------------------------说明--------------------------------------------------------
echo 系统清理诊断程序[版本 8.6.0.0 正式版] 
echo 制作者：林先生。制作团队：Shanghai Mumu Personal Studio（上海木木个人工作室）。保留所有权利。
echo 本说明林先生（制作者）保留其所有解释权。
echo 本说明说明了所有可能存在纠纷或刑事的任何问题。
echo.
echo 安全声明：本程序部分操作会被误判为危险操作，可以查看日志文件和弹窗提示检查文件是否有病毒存在！
echo.
echo 调用软件：cmd.exe；taskschd.msc；ping.exe；cleanmgr；SFC.exe
echo 调用软件版权：版权所有 (C) Microsoft Corporation。保留所有权利。
echo 网络连通性测试网址：www.baidu.com
echo.
echo 本软件已开源，请前往https://github.com/ShanghaiMumuPersonalStudio/SCRT/！
echo 恶意改版软件报告邮箱：Lin@SHcodelin.top
echo -----------------------------------------------------------------------------------------------------------------------
if %auto% == F (
	TIMEOUT /T 5
)
echo. >>"%logs%"
echo set: >>"%logs%"
color 0A&&mode con COLS=120 LINES=50
%cls%
echo 开始运行！
echo 提示：如需修改任何设置项请前往%uns%进行重置操作
echo.
if not exist "%set%" (
	set /p ip=您想要设置SCRT吗（n为跳过）？（y/n）:
	if "!ip!"=="n" (
			echo SCRT-main.set: >"%set%"
			echo cleanmgrset:F >> "%set%"
			echo automode:F >> "%set%"
			echo startup:F >> "%set%"
			echo sfcset:F >> "%set%"
			echo mrtset:F >> "%set%"
			set auto=F
			set su=F
			set sfcs=F
			set mrts=F
			echo 已跳过设置过程
			echo SCRT运行文件存放目录：默认（%systemdrive%:\SCRT）
			echo 其余选项：全部关闭
	) else (
		echo 对于SCRT运行文件存放目录：应当设置为一个专用空目录，否则重置时将会造成数据丢失
		set /p ip=您想要改变SCRT的运行文件存放目录吗？（y/n）:
		if "!ip!"=="y" (
			:input_loop
			echo 请输入一个有效的目录路径：
			set "dir_path="
			set /p "dir_path=路径(将会被设置为：您输入的路径\SCRT\): "
			if "!dir_path!"=="" (
    				echo 错误：路径不能为空！
    				TIMEOUT /T 2
    				goto input_loop
			)
			echo 正在验证目录路径...

			:check_loop
			if exist "!dir_path!\" (
    				pushd "!dir_path!\" 2>nul
    				if %errorLevel% equ 0 (
        				popd
        				echo ECHO:目录 "!dir_path!\" 存在且有效！
					rd /s /q "%home%"
					set home="!dir_path!\SCRT\"
					reg add "HKLM\SOFTWARE\SCRT" /f
					reg add "HKLM\SOFTWARE\SCRT" /v "home" /t REG_SZ /d !dir_path!\SCRT\ /f
					echo 请重新启动SCRT！
					pause
					exit

        				goto end_loop
				) else (
					echo WARNING"!dir_path!\" 存在但可能不是一个有效的目录或无法访问
				)
			) else (
				echo ERROR:目录 "!dir_path!\" 不存在
			)
			set "retry="
			echo.
			echo 请选择：
			echo [1] 重试（输入新路径）
			echo [2] 继续等待（目录可能正在创建中）
			echo [3] 退出
			set /p "retry=请选择 (1/2/3): "
			if /i "!retry!"=="1" goto input_loop
			if /i "!retry!"=="3" goto end_loop
			echo 等待 5 秒后重新检查...
			TIMEOUT /T 5
			goto check_loop

			:end_loop
			echo 目录设置已完成！
			echo [%date% %time%]scrt_home: >>"%logs%"
		) else if "!ip!"=="n" (
			echo 跳过设置过程成功！
			echo [%date% %time%]scrt_home:standard >>"%logs%"
		) else (
			echo 无效输入，请输入y或 n。
			echo [%date% %time%]scrt_home:ERROR >>"%logs%"
		)
		echo [%date% %time%]home_dir set >>"%logs%"
		echo SCRT-main.set: >"%set%"
		echo.
		set /p ip=您想要设置清理配置吗（将配置在配置5）？（y/n）:
		if "!ip!"=="y" (
			echo 请您在弹出的新窗口中选中要清理的所有文件！
			cleanmgr /sageset:5
			echo 设置成功！
			echo cleanmgrset:T >> "%set%"
			echo [%date% %time%]cleanmgr:T >>"%logs%"
		) else if "!ip!"=="n" (
			echo 跳过设置过程成功！
			echo cleanmgrset:F >> "%set%"
			echo [%date% %time%]cleanmgr:F >>"%logs%"
		) else (
			echo 无效输入，请输入y或 n。
			echo [%date% %time%]cleanmgr:ERROR >>"%logs%"
		)
		echo [%date% %time%]cleanmgr set >>"%logs%"
		echo.
		echo 静默运行说明：当开启静默模式后，所有延时代码将不会运行，并禁用本程序的ping测试
		echo                           适用于需要自启动或仅需要功能不需要UI的人
		set /p ip=您想让SCRT静默运行吗？（y/n）:
		if "!ip!"=="y" (
			set auto=T
			echo 设置成功！
			echo automode:T >> "%set%"
			echo [%date% %time%]auto mode:T >>"%logs%"
		) else if "!ip!"=="n" (
			echo 跳过设置过程成功！
			echo automode:F >> "%set%"
			echo [%date% %time%]auto mode:F >>"%logs%"
		) else (
			echo 无效输入，请输入y或 n。
			echo [%date% %time%]auto mode:ERROR >>"%logs%"
		)
		echo [%date% %time%]auto mode set >>"%logs%"
		echo.
		set /p ip=您想要让SCRT自启动运行吗？（y/n）:
		if "!ip!"=="y" (
			echo ECHO:正在启用自启动……
			if !auto!==F (
				Schtasks /Create /SC ONLOGON /TN "SCRT" /TR "%SCRT%" /F
			) else (
				echo start /min "" %SCRT% >"%subat%"
				echo exit >>"%subat%"
				Schtasks /Create /SC ONLOGON /TN "SCRT" /TR "%subat%" /F
			)
			echo ECHO:启用自启动完成！
			if !errorlevel! == 1 (
				set suserr=T
				echo ERROR:错误！
				echo [!date! !time!]startup set error >>"%logs%"
			) 
			set su=T
			echo 打开成功！
			echo startup:T >> "%set%"
			echo [!date! !time!]startup:T >>"%logs%"
		) else if "!ip!"=="n" (
			set su=F
			echo 关闭成功！
			echo startup:F >> "%set%"
			echo [!date! !time!]startup:F >>"%logs%"
	 	) else (
			echo 无效输入，请输入y或 n。
			echo [!date! !time!]startup:ERROR >>"%logs%"
		)
		echo [!date! !time!]startup set >>"%logs%"
		echo.
		echo 恢复模式说明:每次运行SCRT时会自动尝试修复被恶意软件修改的
		echo                系统文件，特别是中病毒或特殊情况导致文件损坏时！
		echo 警告:此功能在部分性能不佳的电脑上会导致卡顿，请谨慎开启！
		set /p ip=您想要让SCRT以增强模式运行吗？（y/n）:
		if "!ip!"=="y" (
			set sfcs=T
			echo 打开成功！
			echo sfcset:T >> "%set%"
			echo [!date! !time!]sfc:T >>"%logs%"
			echo.
			echo 增强模式说明:通过mrt删除您电脑上的可疑文件，
			echo               来保护您的电脑！如果恢复模式未开
			echo               启，则此项无效！
			echo 警告:此功能在部分性能不佳的电脑上会导致卡顿，请谨慎开启！
			echo       如电脑未安装mrt更新包，请勿开启此扩展项！
			echo 提示:mrt扫描速度较慢，默认全盘扫描并自动删除危险
			echo       程序，请耐心等待（无需等待其扫描完成，不会
			echo       影响电脑的正常使用）！
			set /p ip=您想要让SCRT以增强模式运行吗？（y/n）:
			if "!ip!"=="y" (
				set mrts=T
				echo 打开成功！
				echo mrtset:T >> "%set%"
				echo [!date! !time!]mrt:T >>"%logs%"
			) else if "!ip!"=="n" (
				set mrts=F
				echo 关闭成功！
				echo mrtset:F >> "%set%"
				echo [!date! !time!]mrt:F >>"%logs%"
			) else (
				echo 无效输入，请输入y或 n。
				echo [!date! !time!]mrt:ERROR >>"%logs%"
			)
		) else if "!ip!"=="n" (
			set sfcs=F
			set mrts=F
			echo 关闭成功！
			echo sfcset:F >> "%set%"
			echo mrtset:F >> "%set%"
			echo [!date! !time!]sfc:F >>"%logs%"
			echo [!date! !time!]mrt:F >>"%logs%"
		 ) else (
			echo 无效输入，请输入y或 n。
			echo [!date! !time!]sfc:ERROR >>"%logs%"
		)
		echo [!date! !time!]sfc^&mrt set >>"%logs%"
	)
	TIMEOUT /T 3
) else (
	echo 自动模式已设置
	echo.
	echo cleanmgr已设置
	echo.
	type "%set%" | findstr /c:"startup:T" >nul && set su=T || set su=F
	echo 自启动已设置
	echo [!date! !time!]startup set >>"%logs%"
	echo.
	type "%set%" | findstr /c:"sfcset:T" >nul && set sfcs=T || set sfcs=F
	echo 恢复模式已设置
	echo [!date! !time!]sfc set >>"%logs%"
	echo.
	type "%set%" | findstr /c:"mrtset:T" >nul && set mrts=T || set mrts=F
	echo [!date! !time!]mrt set >>"%logs%"
	echo 增强模式已设置
)
rem 单次运行模式覆盖（--silent/--recovery/--advance）
if not defined ARG_SILENT goto :ovr_mode2
if "!ARG_SILENT!"=="on" set auto=T
:ovr_mode2
if not defined ARG_RECOVERY goto :ovr_mode3
if "!ARG_RECOVERY!"=="on" set sfcs=T
:ovr_mode3
if not defined ARG_ADVANCE goto :ovr_mode4
if "!ARG_ADVANCE!"=="on" set sfcs=T
if "!ARG_ADVANCE!"=="on" set mrts=T
:ovr_mode4
rem 运行部分：网络连通性测试
:scrt_run_parts
if "!SKIP_NET!"=="T" goto :scrt_after_net
echo.
color 0A&&mode con COLS=120 LINES=50
%cls%
echo. >>"%logs%"
echo ---------------------------------------------------------------------------------------------------- >>"%logs%"
echo network-ping: >>"%logs%"
echo. >>"%logs%"
echo ping#1:www.baidu.com >>"%logs%"
echo 正在清理网络缓存……
del "%userprofile%\Local Settings\Temporary Internet Files\*.*" /s /q /f >nul 2>nul
echo [%date% %time%]Temporary Internet Files cleaned >>"%logs%"
echo 清理完成！
echo.
echo 正在刷新DNS缓存……
ipconfig /flushdns
echo [%date% %time%]Temporary DNS cleaned >>"%logs%"
echo 刷新缓存完成！
if %auto% == F (
	echo.
	echo 正在测试网络连通性（www.baidu.com）……
	ping www.baidu.com
	echo [!date! !time!]ping www.baidu.com completed >>"%logs%"
	echo 网络连通性已测试完成！
	echo 网络测试已完成！
	TIMEOUT /T 2
)
if !errorlevel! == 1 (
	set nperr=T
	echo [!date! !time!]ping error >>"%logs%"
) 
echo. >>"%logs%"
echo network-ping end >>"%logs%"
echo. >>"%logs%"
rem 运行部分：清理
:scrt_after_net
if "!SKIP_CLEAN!"=="T" goto :scrt_after_clean
%cls%&&echo 正在清理电脑垃圾文件……
echo.
echo 正在启动cleanmgr……
start /min cleanmgr /sagerun:5 /autoclean
echo.
echo 正在自动清理……
echo @echo off >%cleanbat%
echo color 0A^&^mode con COLS=120 LINES=50 >>%cleanbat%
echo title C盘垃圾文件后台清理脚本-SCRT >>%cleanbat%
echo powershell -Command "Get-ChildItem 'C:\' -Include '*.old','*.tmp','*.temp' -Recurse -ErrorAction SilentlyContinue | Where-Object {$_.PSIsContainer -eq $false} | Remove-Item -Force"^&^exit >>%cleanbat%
start /min %cleanbat%
echo [%date% %time%]clean bat started >>"%logs%"
rd /s /q %temp%
md %temp%
del %windir%\KB*.log /f /s /q
del /f /s /q %windir%\*.bak
del %windir%\temp\*.* /s /q /f
del "%windir%\Downloaded Program Files\*.*" /s /q /f
del "%windir%\System32\LogFiles\*.*" /s /q /f
del "%windir%\Help\*.*" /s /q /f
del %userprofile%\Cookies\*.* /s /q /f
del %userprofile%\Recent\*.* /s /q /f
del %userprofile%\AppData\Local\Microsoft\Windows\INetCache\IE\*.* /s /q /f
del %systemdrive%\ProgramData\Microsoft\Windows\WER\*.* /s /q /f
rd /s /q %systemdrive%\$WINDOWS.~BT
rd /s /q %windir%\SoftwareDistribution\Download\
md %windir%\SoftwareDistribution\Download\
rd /s /q %userprofile%\AppData\Local\CrashDumps
md %userprofile%\AppData\Local\CrashDumps
DISM /Online /Cleanup-Image /StartComponentCleanup
echo. >>"%logs%"
echo [%date% %time%]files cleaned >>"%logs%"
echo.
echo 清理完成！
if %auto% == F (
	TIMEOUT /t 2
)
rem 运行部分：修复
:scrt_after_clean
if "!SKIP_REPAIR!"=="T" goto :scrt_after_repair
%cls%&&echo 开始后台修复系统文件！
echo @echo off >"%SFCD%"
echo color 0A^&^mode con COLS=120 LINES=50 >>"%SFCD%"
echo title SCRT全自动系统修复工具 >>"%SFCD%"
echo SFC /scannow >>"%SFCD%"
echo dism /online /cleanup-image /restorehealth >>"%SFCD%"
if %mrts% == T (
	echo mrt /q /f:y >>"%SFCD%"
	if !errorlevel! == 1 (
		set mrterr=T
		echo ERROR:mrt命令写入失败！
		echo [!date! !time!]mrt error >>"%logs%"
	) 
)
echo exit >>"%SFCD%"
if %sfcs% == T (
	start /min %SFCD%
	echo [!date! !time!]sfc ran >>"%logs%"
	echo 请等待SCRT全自动系统修复工具自动修复完成
	if !errorlevel! == 1 (
		set serr=T
		echo ERROR:%SFCD%打开失败！
		echo [!date! !time!]sfc error >>"%logs%"
	)
	echo.
	if %auto% == F (
		TIMEOUT /t 5
	)
)
:scrt_after_repair
set end=%time%
echo ECHO:结束计时！
echo ECHO:正在计算时间……
set options="tokens=1-4 delims=:.,"
for /f %options% %%a in ("%start%") do set start_h=%%a&set /a start_m=100%%b %% 100&set /a start_s=100%%c %% 100&set /a start_ms=100%%d %% 100
for /f %options% %%a in ("%end%") do set end_h=%%a&set /a end_m=100%%b %% 100&set /a end_s=100%%c %% 100&set /a end_ms=100%%d %% 100
set /a hours=%end_h%-%start_h%
set /a mins=%end_m%-%start_m%
set /a secs=%end_s%-%start_s%
set /a ms=%end_ms%-%start_ms%
if %ms% lss 0 set /a secs = %secs% - 1 & set /a ms = 100%ms%
if %secs% lss 0 set /a mins = %mins% - 1 & set /a secs = 60%secs%
if %mins% lss 0 set /a hours = %hours% - 1 & set /a mins = 60%mins%
if %hours% lss 0 set /a hours = 24%hours%
if 1%ms% lss 100 set ms=0%ms%
set /a totalsecs = %hours%*3600 + %mins%*60 + %secs%
set runtime=%hours%:%mins%:%secs%.%ms% (共%totalsecs%.%ms%s)
echo ECHO:计算完成！运行时间:%runtime%！
echo ECHO:写入日志中……
echo set: >>"%logs%"
echo auto mode=%auto% >>"%logs%"
echo start up=%su% >>"%logs%"
echo repair mode=%sfcs% >>"%logs%"
echo mrt=%mrts% >>"%logs%"
echo set end >>"%logs%"
echo. >>"%logs%"
echo errors: >>"%logs%"
echo. >>"%logs%"
echo sus error=%suserr% >>"%logs%"
echo initialization error=%ierr% >>"%logs%"
echo network-ping error=%nperr% >>"%logs%"
echo clean error=%cerr% >>"%logs%"
echo SFC-scan error=%serr% >>"%logs%"
echo mrt error=%mrterr% >>"%logs%"
echo. >>"%logs%"
echo error end >>"%logs%"
echo. >>"%logs%"
echo log end >>"%logs%"
echo ---------------------------------------------------------------------------------------------------- >>"%logs%"
echo SCRT-vision:%v% >>"%logs%"
echo run end >>"%logs%"
echo. >>"%logs%"
echo SCRT-runendtime:%date% %time% >>"%logs%"
echo SCRT-runtime:%runtime% >>"%logs%"
echo ---------------------------------------------------------------------------------------------------- >>"%logs%"
echo ECHO:写入日志成功！
%cls%
echo [!date! !time!]SCRT运行完成
echo 运行日志在%logs%中
echo.
echo mrt扫描速度较慢，如果已经开启了此功能，请耐心等待！
echo.
echo 当前运行目录：%d%
echo 当前文件后缀名：%type%
echo.
echo 本次运行时间：%runtime%
echo.
echo 程序执行已完成！
if %auto% == F (
	echo 5秒后自动退出......
	TIMEOUT /T 5
)
echo ECHO:正在退出……
endlocal
exit /b 0
rem 本文件已经开源，使用GNU通用开源许可证第三版，请访问https://github.com/ShanghaiMumuPersonalStudio/SCRT/！
rem 本文件开源！
rem 备用代码信息begin
rem 制作者：林先生。制作团队：Shanghai Mumu Personal Studio（上海木木工作室）。保留所有权利。
rem 系统清理诊断程序[版本 8.6.0.0 正式版]
rem 工作室内部版本号：8524
rem 备用代码信息end