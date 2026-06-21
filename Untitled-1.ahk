; ============================================================
; BRO'S CAMERA HELPER — CONFIG SAVE + LOAD SYSTEM
; ============================================================

#SingleInstance Force
SetBatchLines, -1
SetWinDelay, -1

global scriptEnabled := false
global lookMode := false
global camSpeed := 6
global configFile := A_ScriptDir "\camera_config.ini"

global isFullscreen := false
global oldX := 0, oldY := 0, oldW := 0, oldH := 0

; ============================================================
; LOAD MAIN CONFIG
; ============================================================
if FileExist(configFile)
{
    IniRead, camSpeed, %configFile%, Settings, CameraSpeed, 6
}

; ============================================================
; GUI SETUP
; ============================================================
Gui, +Resize +MinSize300x200
Gui, Color, 1A1A1A
Gui, Font, cWhite s10 Bold, Segoe UI

Gui, Add, Tab3, vMainTabs w600 h400, MAIN|CONFIG|UPDATES

; ============================================================
; MAIN TAB
; ============================================================
Gui, Tab, MAIN
Gui, Add, Text, vLogoText c00FF66 Center, ▢
Gui, Add, Text, vTitleText c00FF66 gToggleFullscreen, bro's studio camera helper

Gui, Add, Button, vStartBtn gStartScript w120 h28 cBlack Background00FF66, Start
Gui, Add, Button, vStopBtn gStopScript w120 h28 cBlack BackgroundFF5555, Stop
Gui, Add, Button, vMinBtn gMinimize w120 h28 cBlack BackgroundAAAAAA, Minimize

Gui, Add, Text, vStatusText cAAAAAA, Status: OFF
Gui, Add, Text, vLookStatusText cAAAAAA, Look Mode: OFF

Gui, Add, Text,, Press F to toggle Look Mode
Gui, Add, Text,, (Camera follows mouse movement while active)

; ============================================================
; CONFIG TAB
; ============================================================
Gui, Tab, CONFIG
Gui, Add, Text, c00FF66, CAMERA SPEED
Gui, Add, Slider, vCamSpeedSlider Range1-12 TickInterval1 gUpdateCamSpeed w300 ToolTip, %camSpeed%
Gui, Add, Text, vCamSpeedLabel cAAAAAA, Current Speed: %camSpeed%

Gui, Add, Button, vSaveCfgBtn gSaveConfig w120 h28 cBlack Background00FF66, Save Config
Gui, Add, Button, vLoadCfgBtn gLoadConfig w120 h28 cBlack Background7777FF, Load Config

; ============================================================
; UPDATES TAB
; ============================================================
Gui, Tab, UPDATES
Gui, Font, s12 Bold, Segoe UI
Gui, Add, Text, c00FF66, UPDATES
Gui, Font, s10 Bold, Segoe UI
Gui, Add, Text, cFFFFFF, 6-21-26 // RELEASE
Gui, Add, Text, cAAAAAA, Added config save + load system.

Gui, Show, w600 h400 Center, bro's camera helper
return

; ============================================================
; FULLSCREEN TOGGLE
; ============================================================
ToggleFullscreen:
    if (!isFullscreen) {
        WinGetPos, oldX, oldY, oldW, oldH, A
        Gui, -Caption
        Gui, Show, x0 y0 w%A_ScreenWidth% h%A_ScreenHeight%
        isFullscreen := true
    } else {
        Gui, +Caption
        Gui, Show, x%oldX% y%oldY% w%oldW% h%oldH%
        isFullscreen := false
    }
return

F11::Gosub ToggleFullscreen

; ============================================================
; MINIMIZE BUTTON
; ============================================================
Minimize:
    Gui, Minimize
return

; ============================================================
; RESIZE HANDLER
; ============================================================
GuiSize:
    if (A_EventInfo = 1)
        return

    GuiControl, Move, MainTabs, % "w" . (A_GuiWidth - 20) . " h" . (A_GuiHeight - 20)
return

; ============================================================
; CONFIG SAVE SYSTEM
; ============================================================
SaveConfig:
    FileCreateDir, %A_ScriptDir%\configs

    timestamp := A_YYYY "-" A_MM "-" A_DD "_" A_Hour "-" A_Min "-" A_Sec
    savePath := A_ScriptDir "\configs\config_" timestamp ".cfg"

    FileAppend, CameraSpeed=%camSpeed%`nLookMode=%lookMode%, %savePath%

    MsgBox, 64, Saved, Config saved to:`n%savePath%
return

; ============================================================
; CONFIG LOAD SYSTEM
; ============================================================
LoadConfig:
    FileSelectFile, cfgPath, 3, %A_ScriptDir%\configs, Select a config file, *.cfg
    if (cfgPath = "")
        return

    IniRead, camSpeed, %cfgPath%, Settings, CameraSpeed, %camSpeed%
    IniRead, lookMode, %cfgPath%, Settings, LookMode, %lookMode%

    GuiControl,, CamSpeedSlider, %camSpeed%
    GuiControl,, CamSpeedLabel, Current Speed: %camSpeed%

    if (lookMode)
        GuiControl,, LookStatusText, LOOK MODE: ON
    else
        GuiControl,, LookStatusText, Look Mode: OFF

    MsgBox, 64, Loaded, Config loaded successfully.
return

; ============================================================
; CONFIG LOGIC
; ============================================================
UpdateCamSpeed:
    GuiControlGet, camVal,, CamSpeedSlider
    camSpeed := camVal
    GuiControl,, CamSpeedLabel, Current Speed: %camSpeed%
return

; ============================================================
; START / STOP
; ============================================================
StartScript:
    scriptEnabled := true
    GuiControl,, StatusText, Status: ON
return

StopScript:
    scriptEnabled := false
    lookMode := false
    GuiControl,, StatusText, Status: OFF
    GuiControl,, LookStatusText, Look Mode: OFF
return

; ============================================================
; LOOK MODE
; ============================================================
#If scriptEnabled
$f::
    lookMode := !lookMode
    if (lookMode) {
        GuiControl,, LookStatusText, LOOK MODE: ON
        SendEvent {RButton down}
    } else {
        GuiControl,, LookStatusText, Look Mode: OFF
        SendEvent {RButton up}
    }
return
#If

GuiClose:
ExitApp
