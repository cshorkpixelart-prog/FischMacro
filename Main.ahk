#Requires AutoHotkey v2.0

; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰
; DIRECTIVES & CONFIGURATIONS
; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰

#SingleInstance Force
CoordMode "Mouse", "Client"
CoordMode "Pixel", "Client"
SetMouseDelay 10
SendMode "Input"
#NoTrayIcon

; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰
; LIBRARIES
; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰

#Include <Pin>
#Include <OCR>

#Include "%A_ScriptDir%\Modules"
#Include Casting.ahk
#Include Catching.ahk
#Include ChatMenu.ahk
#Include Gamepass.ahk
#Include RandomFunctions.ahk
#Include RodData.ahk
#Include Shaking.ahk
#Include StatusUpdates.ahk
#Include UserInterface.ahk

; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰
; GLOBAL VARIABLES
; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰

MACRO_TITLE := "Fisch Mode"


; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰
; HOTKEYS
; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰

F1::startMacro()
F2::pauseMacro()
F3::exitMacro()
F4::openFeedbackGui()
F5::reloadMacro()

; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰
; MACRO
; ▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰▰

runMacro()

runMacro() {
    activateRoblox()
    checkDisplayScaling()
    ;changeGraphicsSettings()
    updateTrayIcon()
    ;displaySettingsGui()
    ;displayMainGui()
    resizeRobloxWindow()
    disableResizing()
    openSetupGuiAtRun()
    updateStatus("Finish setup in GUI, then press F1.") 
}

startMacro(*) {
    if !isMacroSetupComplete() {
        showRodSelectionGui()
        updateStatus("Finish setup in GUI, then press F1.")
        return
    }

    if syncSelectedRodFromServer(false)
        updateStatus("Rod data synced from server. Starting macro...")
    else
        updateStatus("Using local rod data. Starting macro...")

    Loop {
        activateRoblox()
        ;closeChatMenu()
        ;closeBackpack()
        ;showUserInterface()
        ;equipRod()
        ;hideUserInterface()
        ;Sleep 100
        ensureRodEquippedQuick()
        castLine()
        try shakeOk := autoShake()
        catch as err {
            updateStatus(formatAhkError("Shake error", err))
            Sleep 1200
            continue
        }
        if !shakeOk {
            ; Some rods skip/flash through shake state. Try one catch pass anyway.
            updateStatus("Catch: fallback")
            try catchFish()
            catch as err {
                updateStatus(formatAhkError("Catch error", err))
                Sleep 1200
                continue
            }
            processCatchLearningCycle()
            Sleep 800
            continue
        }

        ;getArrowOffsets()

        updateStatus("Catch: init")
        try catchFish()
        catch as err {
            updateStatus(formatAhkError("Catch error", err))
            Sleep 1200
            continue
        }
        processCatchLearningCycle()


        
        Sleep 3000
    }

}




pauseMacro(*) { 
    if A_IsPaused
        updateStatus("")
    else 
        updateStatus("*MACRO PAUSED*")
    Pause -1 
}

exitMacro(*) {
    ExitApp
}

reloadMacro(*) {
    Reload
}

formatAhkError(prefix, err) {
    message := prefix
    try {
        if err.HasOwnProp("Message") && err.Message != ""
            message .= ": " err.Message
    }
    try {
        if err.HasOwnProp("Line") && err.Line
            message .= " (L" err.Line ")"
    }
    return message
}
