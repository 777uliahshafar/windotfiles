; ************************
; Most common programs
; ************************


RemoveToolTip:
ToolTip
return

;=========================================
; Check whether the target window is activation target
; Alt- tab function for remapping
;=========================================
IsWindow(hWnd){
    WinGet, dwStyle, Style, ahk_id %hWnd%
    if ((dwStyle&0x08000000) || !(dwStyle&0x10000000)) {
        return false
    }
    WinGet, dwExStyle, ExStyle, ahk_id %hWnd%
    if (dwExStyle & 0x00000080) {
        return false
    }
    WinGetClass, szClass, ahk_id %hWnd%
    if (szClass = "TApplication") {
        return false
    }
    return true
}

AltTab(){
    list := ""
    WinGet, id, list
    Loop, %id%
    {
        this_ID := id%A_Index%
        IfWinActive, ahk_id %this_ID%
            continue
        WinGetTitle, title, ahk_id %this_ID%
        If (title = "")
            continue
        If (!IsWindow(WinExist("ahk_id" . this_ID)))
            continue
        WinActivate, ahk_id %this_ID%
        WinWaitActive, ahk_id %this_ID%,,2
            break
    }
}

; =========================================
; Window Arrangement (Windows Terminal, Chrome, Sioyek)
; =========================================

FixedWindow(winTitle,XP, WP) {

	; Get Taskbar height
	WinGetPos,,, tbW, tbH, ahk_class Shell_TrayWnd

	; Calculate new position and size
	XNew := (A_ScreenWidth * XP / 100)
	WNew := (A_ScreenWidth * WP / 100)
	HNew := (A_ScreenHeight - tbH)
	TopNew := 2
	; MsgBox, %XNew% - %WNew% ; DEBUG
	WinRestore, %WinTitle%
	WinMove, %WinTitle%,, %XNew%, %TopNew%, %WNew%, %HNew%
	WinActivate
}

AltWindow(winTitle,XP, WP) {

	; Get Taskbar height
	WinGetPos,,, tbW, tbH, ahk_class Shell_TrayWnd

	; Calculate new position and size
	XNew := (A_ScreenWidth * XP / 100)
	WNew := (A_ScreenWidth * WP / 100)
	HNew := (A_ScreenHeight - tbH)
	TopNew := 2
	; MsgBox, %XNew% - %WNew% ; DEBUG
	WinRestore, %WinTitle%
	WinMove, %WinTitle%,, %XNew%, %TopNew%, %WNew%, %HNew%
}

SwitchWindow(winTitle){
	 If WinExist(winTitle) {
	; MsgBox, %XNew% - %WNew% ; DEBUG
    WinActivate, %winTitle%
    ; WinRestore, %winTitle%
} Else MsgBox 48, Error, % "Window was not found.`n`n" winTitle
}

WhichWindow(winTitle, winProg){
	 If WinExist(winTitle) {
	; MsgBox, %XNew% - %WNew% ; DEBUG
    WinActivate, %winTitle%
} Else Run, %winProg%

}

;=========================================
; RESIZE WINDOW
;=========================================

Home::
    ; Tunggu hingga tombol Home dilepas, maksimal 0.3 detik (300 ms)
    ; Ubah T0.3 menjadi T0.4 atau T0.5 jika dirasa terlalu cepat
    KeyWait, Home, T0.3
    
    if (ErrorLevel) {
        ; --- TEKAN LAMA (HOLD): MAXIMIZE / RESTORE ---
        WinGet, active_id, ID, A
        WinGetClass, class, ahk_id %active_id%

        if (class = "CabinetWClass") {
            Send !{Enter}
        } else {
            WinGet, windowState, MinMax, ahk_id %active_id%
            
            if (windowState = 1) {
                ; --- RESTORE PHASE ---
                WinRestore, ahk_id %active_id%
                
                saved_X := WinX_%active_id%
                saved_Y := WinY_%active_id%
                saved_W := WinW_%active_id%
                saved_H := WinH_%active_id%
                
                if (saved_X != "") {
                    WinMove, ahk_id %active_id%,, %saved_X%, %saved_Y%, %saved_W%, %saved_H%
                }
            } else {
                ; --- MAXIMIZE PHASE ---
                WinGetPos, current_X, current_Y, current_W, current_H, ahk_id %active_id%
                
                WinX_%active_id% := current_X
                WinY_%active_id% := current_Y
                WinW_%active_id% := current_W
                WinH_%active_id% := current_H
                
                WinMaximize, ahk_id %active_id%
            }
        }
        
        ; Tunggu sampai tombol dilepas agar tidak memicu berulang kali saat masih ditahan
        KeyWait, Home
    } else {
        ; --- TEKAN SEBENTAR (TAP): TOGGLE LAYOUT ---
        ToggleLayoutF12()
    }
return

ToggleLayoutF12() {
    static f12_layout_toggle := false
    f12_layout_toggle := !f12_layout_toggle
    if (f12_layout_toggle) {
        FixedWindow("ahk_exe WindowsTerminal.exe", 0, 66.66666)
        FixedWindow("ahk_exe sioyek.exe", 66.66666, 34.4444)
        AltWindow("ahk_exe chrome.exe", 66.66666, 34.4444)
    } else {
        FixedWindow("ahk_exe WindowsTerminal.exe", 0, 34.4444)
        FixedWindow("ahk_exe sioyek.exe", 34.4444, 66.66666)
        AltWindow("ahk_exe chrome.exe", 34.4444, 66.66666)
    }
}

F11::
FixedWindow("ahk_exe WindowsTerminal.exe", 0, 49.95)
FixedWindow("ahk_exe sioyek.exe", 50.05, 49.95)
AltWindow("ahk_exe chrome.exe", 50.05, 49.95)
Return

;=========================================
; SWITCH BETWEEN WINDOW
;=========================================

!l::
    WinGet, winList, List, ahk_exe chrome.exe
    validWindows := []

    Loop, %winList% {
        hwnd := winList%A_Index%
        WinGetTitle, title, ahk_id %hwnd%
        WinGetPos, , , w, h, ahk_id %hwnd%
        if (title != "" && w > 0 && h > 0) {
            validWindows.Push(hwnd)
        }
    }

    total := validWindows.MaxIndex()
    if (!total || total < 1) {
        Run, chrome.exe
    } else if (total = 1) {
        hwnd := validWindows[1]
        WinGet, minMax, MinMax, ahk_id %hwnd%
        if (minMax = -1)
            WinRestore, ahk_id %hwnd%
        WinActivate, ahk_id %hwnd%
    } else {
        activeHwnd := WinExist("A")
        currentPos := 0

        ; Cari tahu apakah jendela yang sedang aktif saat ini adalah salah satu jendela Chrome
        for idx, hwnd in validWindows {
            if (hwnd = activeHwnd) {
                currentPos := idx
                break
            }
        }

        ; Jika sudah di jendela Chrome, geser ke jendela berikutnya; jika dari luar Chrome, mulai dari pertama
        if (currentPos > 0) {
            nextPos := currentPos + 1
            if (nextPos > total)
                nextPos := 1
        } else {
            nextPos := 1
        }

        targetHwnd := validWindows[nextPos]
        WinGet, minMax, MinMax, ahk_id %targetHwnd%
        if (minMax = -1)
            WinRestore, ahk_id %targetHwnd%
        WinActivate, ahk_id %targetHwnd%
        WinWaitActive, ahk_id %targetHwnd%, , 0.5
    }

    ToolTip, Zotero(P) Terminal(J) Sioyek(K) Chrome(N), 695, 95
    SetTimer, RemoveToolTip, -1500
Return

!k::
KeyWait,k,T0.3 ;wait 0.5 seconds for release key
If (ErrorLevel) ;more than 0.5 sec have passed
{
WinMaximize, "ahk_exe sioyek.exe"
send #{Left}
send !{ESC}
WinMaximize, "ahk_exe sioyek.exe"
send #{Right}
KeyWait,k ;prevent sending n after notepad opened
}
Else
{
    WhichWindow("ahk_exe sioyek.exe", "sioyek.exe")
    ToolTip, Zotero(P) Terminal(J) Sioyek(K) Chrome(N), 695, 95
SetTimer, RemoveToolTip, -1500
}
Return

!m::
    WhichWindow("ahk_exe zotero.exe", "zotero.exe")
    ToolTip, quit sioyek before rename zotfile, 695, 95
SetTimer, RemoveToolTip, -1500
Return

!j::
    KeyWait, j, T0.3 ; tunggu 0.3 detik untuk pelepasan tombol
    If (ErrorLevel) ; jika ditahan lebih dari 0.3 detik
    {
        WhichWindow("ahk_exe WindowsTerminal.exe", "WindowsTerminal.exe")
        FixedWindow("ahk_exe WindowsTerminal.exe", 0, 49.9999)
        FixedWindow("ahk_exe sioyek.exe", 49.9999, 49.9999)
        KeyWait, j ; mencegah tombol terkirim ulang
    }
    Else ; jika ditekan singkat (lakukan loop jendela Windows Terminal)
    {
        WinGet, winList, List, ahk_exe WindowsTerminal.exe
        validWindows := []

        Loop, %winList% {
            hwnd := winList%A_Index%
            WinGetTitle, title, ahk_id %hwnd%
            WinGetPos, , , w, h, ahk_id %hwnd%
            if (title != "" && w > 0 && h > 0) {
                validWindows.Push(hwnd)
            }
        }

        total := validWindows.MaxIndex()
        if (!total || total < 1) {
            Run, wt.exe
        } else if (total = 1) {
            hwnd := validWindows[1]
            WinGet, minMax, MinMax, ahk_id %hwnd%
            if (minMax = -1)
                WinRestore, ahk_id %hwnd%
            WinActivate, ahk_id %hwnd%
        } else {
            activeHwnd := WinExist("A")
            currentPos := 0

            ; Cari tahu apakah jendela yang sedang aktif saat ini adalah salah satu jendela Windows Terminal
            for idx, hwnd in validWindows {
                if (hwnd = activeHwnd) {
                    currentPos := idx
                    break
                }
            }

            ; Jika sudah di jendela Terminal, geser ke jendela berikutnya; jika dari luar, mulai dari pertama
            if (currentPos > 0) {
                nextPos := currentPos + 1
                if (nextPos > total)
                    nextPos := 1
            } else {
                nextPos := 1
            }

            targetHwnd := validWindows[nextPos]
            WinGet, minMax, MinMax, ahk_id %targetHwnd%
            if (minMax = -1)
                WinRestore, ahk_id %targetHwnd%
            WinActivate, ahk_id %targetHwnd%
            WinWaitActive, ahk_id %targetHwnd%, , 0.5
        }

        ToolTip, Zotero(P) Terminal(J) Sioyek(K) Chrome(N), 695, 95
        SetTimer, RemoveToolTip, -1500
    }
Return

;=========================================
; MOVE WINDOW TO NEXT DESKTOP CTRL+SHIFT+ALT+ARROW
;=========================================


^#+Left::
n := VD.getCurrentDesktopNum()
if (n = 1)
    return

n -= 1
VD.MoveWindowToDesktopNum("A", n)
VD.goToDesktopNum(n)
return


^#+Right::
n := VD.getCurrentDesktopNum()
if (n = VD.getCount())
    return

n += 1
VD.MoveWindowToDesktopNum("A", n)
VD.goToDesktopNum(n)
return



;=========================================
; TOGGLE MAXIMIZE
;=========================================


#enter::
Process, Exist, WindowsTerminal.exe
If Not ErrorLevel ; errorlevel will = 0 if process doesn't exist
{
Run, "%UserProfile%\AppData\Local\Microsoft\WindowsApps\wt.exe"
Sleep, 10
Run, "sioyek.exe"
Sleep, 10
Run, "chrome.exe"
Sleep, 10
Run, "zotero.exe"
}
Else
    MsgBox, % "Please, Close Terminal`n`n"
    WinActivate,% "ahk_pid  " ErrorLevel
Return





;=========================================
;Vertical Bar Key 
;=========================================


;~PgUp up::
;toggle := !toggle
;if (toggle)
    ;Send, ^#{Right}  ; Switches to the next virtual desktop in Windows 11.
;	AltTab() 
;else
    ;Send, ^#{Left}  ; Switches to the previous virtual desktop in Windows 11.
;AltTab() 
;return

;PgUp::
;If !start                      ; If time marker is not set,
; start := A_TickCount          ;  then set it to the current "time", to mark the start of key-down
;Send {Blind}{vkE8}             ; Disable Start menu activation while allowing use of LWin as a modifier
;Return                         ; See https://www.autohotkey.com/docs/v1/lib/_MenuMaskKey.htm#Remarks

;~PgDn up::
;If (A_PriorKey = "PgDn"        ; If no keys were pressed after LWin,
; && A_TickCount - start < 300) ;  and key-up occurred shortly after key-down,
;        WinGet, proc, ProcessName, A
;    WinGet, win, List, ahk_exe %proc%
;    Loop, %win%
;     uid := win%A_Index%
;    WinActivate, ahk_id %uid%
;   WinGetTitle, title, A
;start := 0                     ; Reset the time marker
;Return

;PgDn::
;If !start                      ; If time marker is not set,
; start := A_TickCount          ;  then set it to the current "time", to mark the start of key-down
;Send {Blind}{vkE8}             ; Disable Start menu activation while allowing use of LWin as a modifier
;Return                         ; See https://www.autohotkey.com/docs/v1/lib/_MenuMaskKey.htm#Remarks

~end up::
    AltTab()
    WinGetTitle, title, A
    ToolTip, %title%, 295, 495
    SetTimer, RemoveToolTip, -1500
Return

End::
If !start                      ; If time marker is not set,
 start := A_TickCount          ;  then set it to the current "time", to mark the start of key-down
Send {Blind}{vkE8}             ; Disable Start menu activation while allowing use of LWin as a modifier
Return                         ; See https://www.autohotkey.com/docs/v1/lib/_MenuMaskKey.htm#Remarks
														

double_tap_tab() {
    Static last := 0             ; Permanent variable to track last press

    If (A_TickCount - last < 175) ; Diff current tick from last tick. Has it been 500ms?
		{
        AltTab()           ; If yes, run stuff
    WinGetTitle, title, A
    ToolTip, %title%, 295, 495
SetTimer, RemoveToolTip, -1500
        last := 0                 ; Then set last to 0. This prevents a triple tap from firing
		}
	Else
		{
		last := A_TickCount     ; If it hasn't been 500ms, set last press to current tick
		}
	return
}

!esc::
    WinGetTitle, title, A
    WinActivate, %title%
    WinGet, proc, ProcessName, A
    WinGet, win, List, ahk_exe %proc%
    Loop, %win%
     uid := win%A_Index%
    WinActivate, ahk_id %uid%

    Return

;*~enter::double_tap_enter()

double_tap_enter() {
    Static last := 0             ; Permanent variable to track last press

    If (A_TickCount - last < 400) ; Diff current tick from last tick. Has it been 500ms?
		{
    WinGet, proc, ProcessName, A
    WinGet, win, List, ahk_exe %proc%
    Loop, %win%
     uid := win%A_Index%
    WinActivate, ahk_id %uid%
    WinGetTitle, title, A
    ToolTip, %title%, 295, 495
SetTimer, RemoveToolTip, -1500
        last := 0                 ; Then set last to 0. This prevents a triple tap from firing
		}
	Else
		{
		last := A_TickCount     ; If it hasn't been 500ms, set last press to current tick
		}
	return
}

;=========================================
; Way to Activate chrome instance
;=========================================

; !n::
; KeyWait,n,T0.3 ;wait 0.5 seconds for release key
; If (ErrorLevel) ;more than 0.5 sec have passed
; {
;     uid := WinActive("A")
;     SoundBeep, 1500, 100 ; Mark the active window
; KeyWait,n ;prevent sending n after notepad opened
; }
; Else
; {
;     WinActivate, ahk_id %uid% ;Activate the marked window
;     ; WinActivate, ahk_id %uid%
;     ToolTip, hold !n to mark the window, 695, 95
;     SetTimer, RemoveToolTip, -1500
; }
; Return

; F2::
; WinGetTitle, title, A
; MsgBox, "%title%"

!c::
WinGetActiveTitle, Title
Clipboard := StrSplit( Title, ".").1
Return

#IfWinActive ahk_exe zotero.exe
F1::
zotmsg =
(
1,2,3,4 = assign tags in item
)
SplashTextOn, 300, 100, Message #1, %zotmsg%,
Sleep, 5000
SplashTextOff
Return
#IfWinActive

#IfWinActive ahk_exe zotero.exe
!f:: Send, ^f
#IfWinActive

#IfWinActive ahk_exe zotero.exe
!d:: Send, ^d
#IfWinActive

#IfWinActive ahk_exe zotero.exe
!w::
KeyWait,w,T0.3 ;wait 0.5 seconds for release key
If (ErrorLevel) ;more than 0.5 sec have passed
{
    Send, +[
    KeyWait,w ;prevent sending n after notepad opened
}
Else
{
	SetKeyDelay, 200, 50 ;SetKeyDelay , Delay, PressDuration
	Send, +[
	Send, +]
}
Return
#IfWinActive

#IfWinActive ahk_exe chrome.exe
$LCtrl::
KeyWait, LCtrl, T0.3  ; wait up to 0.3s for release
if (ErrorLevel) {
    ; held down
    SoundBeep, 1500
    Send, {LCtrl down}
    KeyWait, LCtrl
    SoundBeep, 1000
    Send, {LCtrl up}
} else {
    ; single or double tap logic
    if (A_PriorHotkey = A_ThisHotkey && A_TimeSincePriorHotkey < 400) {
        chromsg =
    (LTrim
    	Alt+d grouptab
	F2 sharegdrive
	Alt+w closegroup
	Alt+1-4 togglegroup
 	F3 Bookmark manager
 	Alt+. speed higher 
	Alt+, speed lower
    )

    ToolTip, %chromsg%
    Sleep, 6000
    ToolTip
    } else {
        Send, {Esc}  ; single press action (you can change this)
    }
}
return


F2::Send ^!a

F3::Send ^+o
!.::Send +.
!,::Send +,

#IfWinActive

;=========================================
; help global
;=========================================

F1::
msg =
(
GENERAL SHORTCUTS
------------------------------
Alt + J          Terminal
Alt + K          Sioyek
Alt + H          Zotero
Alt + L          Chrome
Ctrl + Tab	 Switch Pane WTerminal
Ctrl + enter 	 ZoomPane WTerminal
Ctrl + Win + Arrow   Move desktop
Win + Space          Switch desktop
Win + Tab            Task View
Alt + Shift + enter  zoompane window
Shift + Alt + Arrow  Resize terminal pane
Ctrl + End          Toggle dark/light mode
F12                 Always on top
End 		     Switch AltTab()
F11/!enter	     FullScreen
F12 /!F12/^F12	     Windows Size 
SIOYEK SHORTCUTS
------------------------------
Ctrl + B         Add bookmark
Ctrl + A         Add highlight
Shift + B        Global bookmark
B                Bookmark
Shift + A        Global highlight
F4 -> Rclick     Synctex
)
SplashTextOn, 390, 650, Keyboard Shortcuts, %msg%
Sleep, 2200
SplashTextOff
Return


#IfWinActive ahk_exe sioyek.exe
*CapsLock::
    Send {Blind}{Ctrl Down}
    cDown := A_TickCount
Return

*CapsLock up::
    ; Modify the threshold time (in milliseconds) as necessary
    If ((A_TickCount-cDown) < 150)
        Send {Blind}{Ctrl Up}{Esc}
    Else
        Send {Blind}{Ctrl Up}
Return
#IfWinActive

#IfWinActive ahk_exe WindowsTerminal.exe
*CapsLock::
    Send {Blind}{Ctrl Down}
    cDown := A_TickCount
Return

*CapsLock up::
    ; Modify the threshold time (in milliseconds) as necessary
    If ((A_TickCount-cDown) < 150)
        Send {Blind}{Ctrl Up}{Esc}
    Else
        Send {Blind}{Ctrl Up}
Return

#IfWinActive

; =========================
; 1. Win+`  → Task View
; =========================
;#Space::
    Send, #{Tab}
;return

; =========================
; 2. Win+Tab → Toggle desktop (your original code)
; =========================
#Space::
    toggle := !toggle
    if (toggle)
        Send, ^#{Right}   ; next desktop
    else
        Send, ^#{Left}    ; previous desktop
return

; Prevent CapsLock from toggling when used with Win
#CapsLock up::
return


;~#tab up::
;toggle := !toggle
;if (toggle)
;    Send, ^#{Right}  ; Switches to the next virtual desktop in Windows 11.
;else
;    Send, ^#{Left}  ; Switches to the previous virtual desktop in Windows 11.
;return

;#tab::
;If !start                      ; If time marker is not set,
; start := A_TickCount          ;  then set it to the current "time", to mark the start of key-down
;Send {Blind}{vkE8}             ; Disable Start menu activation while allowing use of LWin as a modifier
;Return                         ; See https://www.autohotkey.com/docs/v1/lib/_MenuMaskKey.htm#Remarks
#IfWinActive ahk_exe WORD.EXE
F4:: SendInput, {Alt down}{Alt up}hvst

#IfWinActive
; =========================================
; Microsoft Excel
; =========================================
#IfWinActive ahk_exe EXCEL.EXE
!F1:: SendInput, {Alt down}{Alt up}hvst{Enter} ;format 
F1:: SendInput, {Alt down}{Alt up}hvsl ;link
F2:: SendInput, {Alt down}{Alt up}hvv ;text
F3:: SendInput, {Alt down}{Alt up}hvsf{Enter} ;paste formula
!F3::
    SendInput, {Alt down}{Alt up}hfd{s}y{Enter}
    Sleep, 300                     ; penting! beri waktu excel kembali ke normal mode
    SendInput, {Ctrl down}c{Ctrl up}   ; copy yang lebih reliable
return ;visible test only

F4::
Send, {F4}
return
F5::
Send, {F2}
return
$!`::
Send, {F2}
return
F8::
;    try {
;        xl := ComObjActive("Excel.Application")
;        xl.Selection.RowHeight := 0
;   }
    SendInput, {Alt down}{Alt up}hoh  ; Open Row Height
    Sleep, 50                         ; Small delay so dialog loads
    SendInput, 0                      ; Type row height = 0
    SendInput, {Enter}                ; Confirm
return

F9::
;    try {
;        xl := ComObjActive("Excel.Application")
;        xl.Selection.EntireRow.AutoFit()   
;    }
	SendInput, {Alt down}{Alt up}hoa
return

F10::Send !hh

F11::
Stop := false
Loop, 4
{
    if (Stop)
        break
    Send, ^+e
    Sleep, 300
    Send, {Enter}
    Sleep, 300
}
return
F12::^+t
#`:: SendInput, ^m ;configure in macros options
;#v:: SendInput, {Alt down}{Alt up}hvsl ;passte source
#w:: ^F1
#r::               ; Alt + R
    Send, ^+=      ; Tekan Ctrl+Shift+=
    Sleep, 200     ; Tunggu 200 ms (atur sesuai kebutuhan)
    Send, r{Enter} ; Ketik r lalu Enter
return
!f::
toggle := !toggle
if (toggle)
    Send, !wff
else
    Send, !wfu
return

^6::
    if WinActive("ahk_exe EXCEL.EXE")
    {
        SendInput {Alt Down}h{Alt Up}  ; Tidak memicu hotkey !h kamu
        Sleep 40
        SendInput fs                  ; Decrease Font Size
    }
return


^Space:: Send, {F5 down}{F5 up}{enter} ;goto linked ref

$Shift::
KeyWait, Shift, T.3
If ErrorLevel {
 SoundBeep, 1500
 Send {Shift down}
 KeyWait, Shift
 SoundBeep, 1000
 Send {Shift up}
} Else Send % A_PriorHotkey = A_ThisHotkey && A_TimeSincePriorHotkey < 400 ? "^[" : ""
Return

#1::
xl := ComObjActive("Excel.Application")
xl.Selection.Style := "Style1"
return
#2::
xl := ComObjActive("Excel.Application")
xl.Selection.Style := "Style2"
return
#3::
xl := ComObjActive("Excel.Application")
xl.Selection.Style := "Style3"
return
#4::
Try {
    xl := ComObjActive("Excel.Application")
    rng := xl.Selection

    ; Bottom border — thick + grey
    rng.Borders(9).LineStyle := 1       ; xlContinuous
    rng.Borders(9).Weight    := 4       ; xlThick
    rng.Borders(9).Color     := 0xC0C0C0

    ; Left border
    rng.Borders(7).LineStyle := 1
    rng.Borders(7).Weight    := 2

    ; Top border
    rng.Borders(8).LineStyle := 1
    rng.Borders(8).Weight    := 2

    ; Right border
    rng.Borders(10).LineStyle := 3
    rng.Borders(10).Weight    := 4
    rng.Borders(10).Color     := 0xC0C0C0


} Catch e {
    MsgBox, Excel is not active
}
return

$LCtrl::
KeyWait, LCtrl, T0.3  ; wait up to 0.3s for release
if (ErrorLevel) {
    ; held down
    SoundBeep, 1500
    Send, {LCtrl down}
    KeyWait, LCtrl
    SoundBeep, 1000
    Send, {LCtrl up}
} else {
    ; single or double tap logic
    if (A_PriorHotkey = A_ThisHotkey && A_TimeSincePriorHotkey < 400) {
        chromsg =
    (LTrim
    ctrl help (double)
    F1 paste link
    F2 paste text
    F3 paste only formula
    alt+f1 paste formatting
    alt+f3 visible cell only
    F4 absolote cell
    F5 edit active cell 
    F6 Colorize cell / visible cell
    F8 Row height input
    F9 Row height standard
    F10 Repeat last command
    F11-F12 Assigned Macros
    Shift+del delete row
    Ctrl+Shift+del clear content
    Shift go to ref (double)
    Ctrl+space go last view
    ctrl + enter isi nilai ke semua sel
    Alt+(F11>i>m) create macros module
    Alt+F8 macros
    ; Macros map ctrl+shift+(q-t)
    ; `` / stop recurring macro (hold)
    win+` / ctrl+m switchcolour 
    Win+w hide ribbon (maximize)
    Alt+= autosum (visible cell)
    Alt+f Freeze/unfreeze pane toggle
    Win+r add full row above
    ` copy
    ctrl+f3 nameranged manager
    ctrl+del clear all content
    ctrl+number format text
    ctrl+shift+f format text dialog
    Win + Num cell style
    )

    ToolTip, %chromsg%
    Sleep, 6000
    ToolTip
    } else {
        Send, {Esc}  ; single press action (you can change this)
    }
}
return

; Robust single / double / hold for the backtick key (`).
; AutoHotkey v1.1

#SingleInstance Force
SetBatchLines -1
global TapCount := 0

$`::SendInput, ^c
+Del::
    ; Delete entire active row in Excel
    SendInput, ^-{r}{enter}                              ; Ctrl + -  (delete)
return

^Del::
MsgBox, 4, Confirm Clear, Are you sure you want to CLEAR all content in selected cells?`n`nThis action cannot be undone!,  ; 4 = Yes/No
IfMsgBox, No
    return    ; cancel

Try {
    xl := ComObjActive("Excel.Application")
    xl.Selection.Clear()   ; clear selected cells
} Catch e {
    MsgBox, 48, Error, Could not connect to Excel.`nPlease open an Excel workbook.
}
return

^+Del::
MsgBox, 4, Confirm Clear, Are you sure you want to CLEAR CONTENTS of selected cells?`n`nThis action cannot be undone!
IfMsgBox, No
    return

Try {
    xl := ComObjActive("Excel.Application")
    xl.Selection.ClearContents()   ; hanya isi sel, format tetap
} Catch e {
    MsgBox, 48, Error, Could not connect to Excel.`nPlease open an Excel workbook.
}
return


#IfWinActive

; Alt + = autosum only visible cell
;=========================================
!SC00D::
<^>!SC00D::
if WinActive("ahk_exe EXCEL.EXE")
{
    xl := ComObjActive("Excel.Application")
    c  := xl.Selection
    c.Formula := "=SUBTOTAL(109," . xl.Range(c.Offset(-1,0), c.Offset(-1,0).End(-4162)).Address(0,0) . ")"
}
else Send, ≠
return


;=========================================
; Microsoft Word
;=========================================
#IfWinActive ahk_exe word.exe

F3:: Send, {Alt down}{Alt up}hvh {enter} ;paste formating

#IfWinActive

; =========================================
; Spotify
; =========================================

#IfWinActive ahk_exe spotify.EXE
!.::SoundSet,+5 

!,::SoundSet,-5 
#IfWinActive

; ==========================================
; CTRL + HOME = TOGGLE DARK / LIGHT
; ==========================================
#NoEnv
#SingleInstance Force
SendMode Input

^End::
    RegRead, mode, HKEY_CURRENT_USER, Software\Microsoft\Windows\CurrentVersion\Themes\Personalize, AppsUseLightTheme

    if (mode = 1)
    {
        ; DARK MODE
        RegWrite, REG_DWORD, HKEY_CURRENT_USER, Software\Microsoft\Windows\CurrentVersion\Themes\Personalize, AppsUseLightTheme, 0
        RegWrite, REG_DWORD, HKEY_CURRENT_USER, Software\Microsoft\Windows\CurrentVersion\Themes\Personalize, SystemUsesLightTheme, 0
    }
    else
    {
        ; LIGHT MODE
        RegWrite, REG_DWORD, HKEY_CURRENT_USER, Software\Microsoft\Windows\CurrentVersion\Themes\Personalize, AppsUseLightTheme, 1
        RegWrite, REG_DWORD, HKEY_CURRENT_USER, Software\Microsoft\Windows\CurrentVersion\Themes\Personalize, SystemUsesLightTheme, 1
    }

    ; Refresh pengaturan tema Windows
    DllCall("uxtheme\RefreshImmersiveColorPolicyState")
    DllCall("user32\SendMessageTimeout"
        , "Ptr", 0xFFFF
        , "UInt", 0x001A
        , "Ptr", 0
        , "Str", "ImmersiveColorSet"
        , "UInt", 0x0002
        , "UInt", 1000
        , "Ptr*", 0)

return

; =========================================
; Always on top
; =========================================
; Press Ctrl+Shift+Space to set any currently active window to be always on top.
; Press Ctrl+Shift+Space again set the window to no longer be always on top.
; Source: https://www.howtogeek.com/196958/the-3-best-ways-to-make-a-window-always-on-top-on-windows

F12::
    WinGet, ExStyle, ExStyle, A
    WinGetTitle, Title, A

    if (ExStyle & 0x8)
    {
        WinSet, AlwaysOnTop, Off, A
        ToolTip, Always on Top: OFF
    }
    else
    {
        WinSet, AlwaysOnTop, On, A
        ToolTip, Always on Top: ON
    }

    SetTimer, RemoveToolTip, -700
return
;=========================================
; Autodesk AUtocad
;=========================================

#IfWinActive ahk_exe acad.exe
;ahk class of palette window can be checked in window spy ahk by over cursor in the window
F1:: 
toggle := !toggle
    if (toggle)
        SendInput, RIBBON{Enter}
    else
        SendInput, RIBBONCLOSE{Enter}
return

SetTitleMatchMode, 2  ; allows partial title matches

F2::
    ; Check if the Layer Properties Manager palette is open
    if WinExist("Layer")
    {
        SendInput, LAYERCLOSE{Enter}
        toggle := false
    }
    else
    {
        SendInput, LAYER{Enter}
        toggle := true
    }
return

F3::
    ; Try to find the Blocks palette window by title (partial match)
    If WinExist("Blocks")
    {
        SendInput, BLOCKSPALETTECLOSE{Enter}
        toggle := false
    }
    else
    {
        SendInput, INSERT{Enter}
        toggle := true
    }
return

SetTitleMatchMode, 2  ; allows partial title matches (e.g., "Sheet Set" anywhere in the title)

F4::
    ; Check if the Sheet Set Manager palette is open
    if WinExist("Sheet Set Manager")
    {
        SendInput, SHEETSETHIDE{Enter}  ; hides or closes the palette
        toggle := false
    }
    else
    {
        SendInput, SHEETSET{Enter}       ; opens the palette
        toggle := true
    }
return

F5::^1

;F12::Send, ^0

$LCtrl::
KeyWait, LCtrl, T0.3  ; wait up to 0.3s for release
if (ErrorLevel) {
    ; held down
    SoundBeep, 1500
    Send, {LCtrl down}
    KeyWait, LCtrl
    SoundBeep, 1000
    Send, {LCtrl up}
} else {
    ; single or double tap logic
    if (A_PriorHotkey = A_ThisHotkey && A_TimeSincePriorHotkey < 400) {
        chromsg =
        (
	ctrl help
        F1 ribbon
        F2 toggle layer
        F3 toggle block
        F4 toggle sheetset
        F5 properties
        F12 fullscreen
        1 copy
        2 move
        3 rotate
        4 mirror
        5 dimlinear
        6 xline
        7 dimcontinue
        8 copybase
        e matchprop
        z laymcurer
        r textedit
        q quickproperties
        )
        ToolTip, %chromsg%
        Sleep, 5000
        ToolTip
    } else {
        Send, {Esc}  ; single press action (you can change this)
    }
}
return



#IfWinActive

; Mengubah tombol Windows + k menjadi Media Play/Pause untuk AHK v1.1
#k::Send {Media_Play_Pause}

