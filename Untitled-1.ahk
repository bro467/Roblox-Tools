; ============================================================
; BRO'S CAMERA HELPER — CLEAN VERSION (NO THEMES)
; ============================================================

#SingleInstance Force
SetBatchLines, -1
SetMouseDelay, -1

global scriptEnabled := false
global lookMode := false
global camSpeed := 6
global configFile := A_ScriptDir "\camera_config.ini"

; ============================================================
; LOAD CONFIG
; ============================================================
if FileExist(configFile)
{
    IniRead, camSpeed, %configFile%, Settings, CameraSpeed, 6
}

; ============================================================
; GUI SETUP
; ============================================================
Gui, +AlwaysOnTop +ToolWindow +LastFound
Gui, Color, 1A1A1A
Gui, Font, cWhite s10 Bold, Segoe UI

Gui, Add, Tab3, vMainTabs w360 h300, MAIN|CONFIG|UPDATES

; ============================================================
; MAIN TAB
; ============================================================
Gui, Tab, MAIN
Gui, Add, Text, vLogoText c00FF66 Center, ▢
Gui, Add, Text, vTitleText c00FF66, bro's studio camera helper

Gui, Add, Button, vStartBtn gStartScript w120 h28 cBlack Background00FF66, Start
Gui, Add, Button, vStopBtn gStopScript w120 h28 cBlack BackgroundFF5555, Stop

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

; ============================================================
; UPDATES TAB
; ============================================================
Gui, Tab, UPDATES
Gui, Font, s12 Bold, Segoe UI
Gui, Add, Text, c00FF66, UPDATES
Gui, Font, s10 Bold, Segoe UI
Gui, Add, Text, cFFFFFF, 6-21-26 // RELEASE
Gui, Add, Text, cAAAAAA, Initial release with tabs and config.

Gui, Show, AutoSize Center, bro's camera helper
return

; ============================================================
; CONFIG LOGIC
; ============================================================
UpdateCamSpeed:
    GuiControlGet, camVal,, CamSpeedSlider
    camSpeed := camVal
    GuiControl,, CamSpeedLabel, Current Speed: %camSpeed%
return

SaveConfig:
    IniWrite, %camSpeed%, %configFile%, Settings, CameraSpeed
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
