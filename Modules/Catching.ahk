#Requires AutoHotkey v2.0

;CATCH_BAR := {x1: 239, y1: 502, x2: 561, y2: 517, xLeft: 288, xRight: 511}
CATCH_BAR := {x1: 249, y1: 502, x2: 551, y2: 517, xLeft: 288, xRight: 511}

CATCH_BAR_TOP_LINE := {x1: 238, y1: 501, x2: 561, y2: 501}
;CATCH_BAR_ARROW_LINE := {x1: 238, y1: 508, x2: 561, y2: 508}
CATCH_BAR_ARROW_LINE := {x1: 239, y1: 508, x2: 560, y2: 508}

LEFT_ARROW_TO_MIDDLE_OFFSET := 0
RIGHT_ARROW_TO_MIDDLE_OFFSET := 0
CONTROL_BAR_HALF_WIDTH := 0
CONTROL_BAR_WIDTH := 0

DISTANCE_FROM_LEFT_TOLERANCE := 80
DISTANCE_FROM_RIGHT_TOLERANCE := 80

CATCH_BAR_LEFT_X := 0
CATCH_BAR_RIGHT_X := 0

ROBLOX_X := 0
ROBLOX_Y := 0

CATCHING_CENTER_RATIO := 0.35
CATCHING_LOOKAHEAD_MS := 60
CATCHING_BRAKE_SPEED := 0.95
CATCHING_DEADZONE_PX := 3
CATCHING_FISH_VELOCITY_SMOOTHING := 0.45
CATCHING_BAR_VELOCITY_SMOOTHING := 0.40
ENABLE_CATCH_DEBUG_PINS := false

CEREBRA_PRIMARY_PINK := "0xff16a7"
CEREBRA_PRIMARY_PINK_VARIATION := 62
CEREBRA_BAR_SCAN_AREA := {x1: 248, y1: 502, x2: 568, y2: 543}
CEREBRA_FISH_SCAN_AREA := {x1: 245, y1: 404, x2: 568, y2: 522}
CEREBRA_BAR_COLORS := ["0xff16a7", "0xff2dbd", "0xff54ca", "0xff7ed8", "0xf8a6e4"]
CEREBRA_BAR_COLOR_VARIATION := 56
CEREBRA_DEFAULT_BAR_WIDTH := 120
CEREBRA_BAR_MIN_RUN_WIDTH := 55
CEREBRA_BAR_MAX_RUN_WIDTH := 180
CEREBRA_TRACK_X_PADDING := 110
CEREBRA_TRACK_Y_OFFSET_TOP := 14
CEREBRA_TRACK_Y_OFFSET_BOTTOM := 34
CEREBRA_TRACK_MIN_RUN_WIDTH := 170
CEREBRA_BAR_Y_OFFSET_TOP := 24
CEREBRA_BAR_Y_OFFSET_BOTTOM := 8
CEREBRA_BAR_BORDER_TOP_OFFSET := 6
CEREBRA_BAR_BORDER_BOTTOM_OFFSET := 1
CEREBRA_BAR_MIN_BORDER_HITS := 2
CEREBRA_BAR_SCAN_X_PADDING := 72
CEREBRA_BAR_BLUE_Y_OFFSET_TOP := 1
CEREBRA_BAR_BLUE_Y_OFFSET_BOTTOM := 11
CEREBRA_BAR_WHITE_COLOR := "0xffffff"
CEREBRA_BAR_WHITE_VARIATION := 42
CEREBRA_BAR_WHITE_MIN_COLUMN_HITS := 3
CEREBRA_BAR_WHITE_MIN_SEGMENT_WIDTH := 2
CEREBRA_BAR_WHITE_MIN_PAIR_DISTANCE := 55
CEREBRA_BAR_WHITE_MAX_PAIR_DISTANCE := 220
; Cerebra side boundary signature: both colors must appear adjacent in the same local area.
CEREBRA_BOUNDARY_COLOR_A := "0xff16a7"
CEREBRA_BOUNDARY_COLOR_A_VARIATION := 56
CEREBRA_BOUNDARY_COLOR_B := "0xff9ce6"
CEREBRA_BOUNDARY_COLOR_B_VARIATION := 58
CEREBRA_BOUNDARY_ADJACENT_DISTANCE := 2
CEREBRA_BOUNDARY_SCAN_X_RADIUS := 7
CEREBRA_BOUNDARY_SCAN_Y_RADIUS := 5
CEREBRA_BOUNDARY_MIN_PAIR_HITS := 1
CEREBRA_BAR_SIDE_PADDING := 12
CEREBRA_BAR_MIN_PIXEL_COUNT := 24
CEREBRA_BAR_FOCUS_EXPAND_X := 26
CEREBRA_BAR_FOCUS_EXPAND_Y := 8
CEREBRA_BAR_MIN_COLUMN_HITS := 3
CEREBRA_BAR_MIN_HEIGHT := 8
CEREBRA_FISH_COLORS := ["0xff1cb7", "0xff35c2", "0xff57cc", "0xff7dd8", "0xff2dbd", "0xff54ca"]
CEREBRA_FISH_COLOR_VARIATION := 48
CEREBRA_FISH_X_COLOR := "0xea0092"
CEREBRA_FISH_X_COLOR_VARIATION := 12
CEREBRA_FISH_WHITE := "0xffffff"
CEREBRA_FISH_WHITE_VARIATION := 48
CEREBRA_FISH_Y_OFFSET_TOP := 60
CEREBRA_FISH_Y_OFFSET_BOTTOM := 0
CEREBRA_FISH_SCAN_X_PADDING := 76
CEREBRA_WHITE_CORE_VARIATION := 58
CEREBRA_FISH_MARKER_TOP_OFFSET := 170
CEREBRA_FISH_MARKER_BOTTOM_OFFSET := 0
CEREBRA_FISH_MARKER_MIN_VERTICAL_HITS := 6
CEREBRA_FISH_WHITE_SCAN_STEP := 2
CEREBRA_FISH_VERTICAL_MIN_HITS := 10
CEREBRA_FISH_VERTICAL_MIN_HEIGHT := 10
CEREBRA_FISH_MIN_SEGMENT_WIDTH := 2
CEREBRA_FISH_MAX_SEGMENT_WIDTH := 26
CEREBRA_FISH_MIN_HEIGHT := 8
CEREBRA_BAR_SCAN_TOP_OFFSET := 24
CEREBRA_BAR_SCAN_BOTTOM_OFFSET := 28
CEREBRA_BAR_PINK_COLUMN_MIN_HITS := 2
CEREBRA_BAR_WHITE_CORE_MIN_HITS := 2
CEREBRA_SEARCH_EDGE_PADDING := 24
CEREBRA_FISH_MIN_COLUMN_HITS := 2
CEREBRA_MISSING_FISH_MAX_FRAMES := 1200
CEREBRA_NO_TARGET_GRACE_FRAMES := 8
CEREBRA_NO_TARGET_MAX_FRAMES := 45
CEREBRA_BAR_DEEP_SCAN_INTERVAL_MS := 900
CEREBRA_FISH_FOCUS_RADIUS := 120

CEREBRA_LAST_BAR_BOUNDS := false
CEREBRA_LAST_TRACK_BOUNDS := false
CEREBRA_LAST_BAR_DEEP_SCAN_TICK := 0
CEREBRA_LAST_FISH_X := 0
LAST_CATCH_LEARNING_METRICS := false

catchFish() {
    global
    WinGetClientPos &ROBLOX_X, &ROBLOX_Y, , , "ahk_exe RobloxPlayerBeta.exe"
    learning := createCatchLearningMetrics()
    loopStartTick := A_TickCount

    cerebraMode := isCerebraRodSelected()
    activateRoblox()
    if cerebraMode {
        ; Cerebra does not use the normal white arrow calibration reliably.
        if CONTROL_BAR_WIDTH < 40 {
            CONTROL_BAR_WIDTH := CEREBRA_DEFAULT_BAR_WIDTH
            CONTROL_BAR_HALF_WIDTH := Round(CEREBRA_DEFAULT_BAR_WIDTH / 2)
        }
        CEREBRA_LAST_BAR_DEEP_SCAN_TICK := A_TickCount
        CEREBRA_LAST_TRACK_BOUNDS := false
        CEREBRA_LAST_FISH_X := 0
    } else {
        getArrowOffsets()
        if CONTROL_BAR_WIDTH <= 0 {
            CONTROL_BAR_HALF_WIDTH := 15
            CONTROL_BAR_WIDTH := 30
        }
    }
    updateStatus("Catching: init")

    catchMinX := CATCH_BAR_TOP_LINE.x1
    catchMaxX := CATCH_BAR_TOP_LINE.x2
    if cerebraMode {
        catchMinX := CEREBRA_BAR_SCAN_AREA.x1
        catchMaxX := CEREBRA_BAR_SCAN_AREA.x2
    }

    CATCH_BAR_LEFT_X := catchMinX + (CONTROL_BAR_WIDTH * 0.70)
    CATCH_BAR_RIGHT_X := catchMaxX - (CONTROL_BAR_WIDTH * 0.70)
    ToolTip("|", CATCH_BAR_LEFT_X, 560, 1)
    ToolTip("|", CATCH_BAR_RIGHT_X, 560, 2)

    catchBarPin := false
    if ENABLE_CATCH_DEBUG_PINS
        catchBarPin := createCatchBarPin()
    state := createCatchingState()
    lastTick := A_TickCount
    missingFishFrames := 0
    maxMissingFishFrames := CEREBRA_MISSING_FISH_MAX_FRAMES
    noTargetFrames := 0

    ; Cerebra often transitions instantly; do not block pre-loop.
    if cerebraMode
        updateStatus("Catching: ready-skip")

    updateStatus("Catching: loop")
    activateRoblox()
    Loop {
        now := A_TickCount
        dt := Max(now - lastTick, 1)
        lastTick := now

        if ENABLE_CATCH_DEBUG_PINS {
            try fishPin.Destroy()
            try controlBarPin.Destroy()
        }

        learning.frames += 1

        updateStatus("Catching: " A_Index)
        ToolTip("", , , 3)

        ; Search for the fish indicator.
        ; Normal rods use the top line; Cerebra uses a dedicated marker rectangle.
        search := CATCH_BAR_TOP_LINE
        if cerebraMode
            search := CEREBRA_FISH_SCAN_AREA
        fishDetected := findFishIndicatorX(search, &xFish)
        fishFromFallback := false
        if fishDetected
            learning.fishDetectedFrames += 1
        if !fishDetected {
            if !cerebraMode
                break

            missingFishFrames += 1
            probeBar := getControlBarProperties()
            if probeBar.isWhite {
                xFish := probeBar.x + CONTROL_BAR_HALF_WIDTH
            } else if state.hasFish {
                xFish := Round(clampValue(state.lastFishX + (state.fishVelocity * dt), catchMinX, catchMaxX))
            } else if state.hasBar {
                xFish := Round(clampValue(state.lastBarMiddleX, catchMinX, catchMaxX))
            } else if IsObject(CEREBRA_LAST_BAR_BOUNDS) {
                lastBarCenter := Round((CEREBRA_LAST_BAR_BOUNDS.x1 + CEREBRA_LAST_BAR_BOUNDS.x2) / 2)
                xFish := Round(clampValue(lastBarCenter, catchMinX, catchMaxX))
            } else {
                xFish := Round((catchMinX + catchMaxX) / 2)
            }
            fishFromFallback := true
            learning.fallbackFishFrames += 1

            if missingFishFrames > maxMissingFishFrames {
                break
            }
        } else {
            missingFishFrames := 0
        }

        if cerebraMode && fishDetected
            CEREBRA_LAST_FISH_X := xFish

        if ENABLE_CATCH_DEBUG_PINS
            fishPin := createFishPin(xFish)
        updateFishState(state, xFish, dt)
        CATCH_BAR_LEFT_X := catchMinX + (CONTROL_BAR_WIDTH * 0.70)
        CATCH_BAR_RIGHT_X := catchMaxX - (CONTROL_BAR_WIDTH * 0.70)

        ; Force direction near edges to avoid pinball bounces.
        if xFish > CATCH_BAR_RIGHT_X {
            ToolTip(">|", 400, 560, 3)
            setControlDirection(state, 1)
            Sleep 12
            continue
        }
        if xFish < CATCH_BAR_LEFT_X {
            ToolTip("|<", 400, 560, 3)
            setControlDirection(state, -1)
            Sleep 12
            continue
        }

        controlBar := getControlBarProperties()
        barMiddleX := false

        if controlBar.isWhite {
            barMiddleX := controlBar.x + CONTROL_BAR_HALF_WIDTH
            learning.whiteBarFrames += 1
            if ENABLE_CATCH_DEBUG_PINS
                controlBarPin := createControlBarPin(controlBar.x)
        } else {
            learning.multicolorBarFrames += 1
            search := CATCH_BAR_ARROW_LINE
            if !cerebraMode && PixelSearch(&arrowX, &Y, search.x1, search.y1, search.x2, search.y2, "0x7a7879", 10)
                barMiddleX := estimateBarMiddleFromArrow(arrowX, state)
            else if state.hasBar {
                if cerebraMode
                    barMiddleX := state.lastBarMiddleX
                else
                    barMiddleX := state.lastBarMiddleX + (state.barVelocity * dt)
            }
        }

        if cerebraMode {
            hasLiveTarget := fishDetected || controlBar.isWhite || (missingFishFrames < CEREBRA_NO_TARGET_GRACE_FRAMES)
            if hasLiveTarget
                noTargetFrames := 0
            else
                noTargetFrames += 1

            if noTargetFrames >= CEREBRA_NO_TARGET_MAX_FRAMES
                break

            if !controlBar.isWhite && !IsObject(CEREBRA_LAST_BAR_BOUNDS) && !state.hasBar {
                ToolTip("SCAN", 400, 560, 3)
                if Mod(A_Index, 24) < 12
                    setControlDirection(state, 1)
                else
                    setControlDirection(state, -1)
                Sleep 10
                continue
            }
        }

        if !barMiddleX {
            if cerebraMode {
                if IsObject(CEREBRA_LAST_BAR_BOUNDS)
                    barMiddleX := Round((CEREBRA_LAST_BAR_BOUNDS.x1 + CEREBRA_LAST_BAR_BOUNDS.x2) / 2)
                else if state.hasBar
                    barMiddleX := state.lastBarMiddleX + (state.barVelocity * dt)
                else
                    barMiddleX := Round((catchMinX + catchMaxX) / 2)
            } else {
                continue
            }
        }

        updateBarState(state, barMiddleX, dt)
        absError := Abs(xFish - barMiddleX)
        learning.errorSamples += 1
        learning.totalAbsErrorPx += absError
        if absError > learning.maxAbsErrorPx
            learning.maxAbsErrorPx := absError

        zoneHalfWidth := Max(4, CONTROL_BAR_WIDTH * CATCHING_CENTER_RATIO)
        centerLeftX := Round(clampValue(barMiddleX - zoneHalfWidth, catchMinX, catchMaxX))
        centerRightX := Round(clampValue(barMiddleX + zoneHalfWidth, catchMinX, catchMaxX))
        ToolTip("|", centerLeftX, 580, 4)
        ToolTip("|", centerRightX, 580, 5)

        inCenterZone := (xFish >= centerLeftX && xFish <= centerRightX)
        predictedFishX := xFish + (state.fishVelocity * CATCHING_LOOKAHEAD_MS)
        predictedFishX := clampValue(predictedFishX, catchMinX, catchMaxX)
        positionError := predictedFishX - barMiddleX
        speedGap := state.fishVelocity - state.barVelocity
        controlBarSpeed := Abs(state.barVelocity)

        if inCenterZone {
            ToolTip("CENTER", 400, 560, 3)
            if cerebraMode && fishFromFallback && missingFishFrames >= 2 {
                ; Keep moving while marker detection is uncertain so we can reacquire it.
                if Mod(A_Index, 20) < 10
                    setControlDirection(state, 1)
                else
                    setControlDirection(state, -1)
                Sleep 8
                continue
            }
            if controlBarSpeed > CATCHING_BRAKE_SPEED && state.barDirection != 0 {
                ; Brake against current travel so it does not bounce off side walls.
                setControlDirection(state, state.barDirection * -1)
            } else if Abs(speedGap) > 0.12 {
                setControlDirection(state, speedGap > 0 ? 1 : -1)
            } else if state.fishDirection != 0 {
                setControlDirection(state, state.fishDirection)
            }
            Sleep 2
            continue
        }

        if Abs(positionError) <= CATCHING_DEADZONE_PX {
            ToolTip("HOLD", 400, 560, 3)
            if state.fishDirection != 0
                setControlDirection(state, state.fishDirection)
            Sleep 2
            continue
        }

        if positionError > 0 {
            ToolTip(">>", 400, 560, 3)
            setControlDirection(state, 1)
        } else {
            ToolTip("<<", 400, 560, 3)
            setControlDirection(state, -1)
        }
        Sleep computePulseDelay(positionError, speedGap)
    }

    releaseControl(state)
    ToolTip("", , , 1)
    ToolTip("", , , 2)
    ToolTip("", , , 3)
    ToolTip("", , , 4)
    ToolTip("", , , 5)

    if ENABLE_CATCH_DEBUG_PINS
        try catchBarPin.Destroy()

    finalizeCatchLearningMetrics(learning, loopStartTick)
}

ensureRodEquippedQuick() {
    activateRoblox()
    SendEvent "{2}"
    Sleep 60
    SendEvent "{1}"
    Sleep 80

    try {
        return isRodEquipped()
    } catch {
        return false
    }
}

createCatchLearningMetrics() {
    return {
        frames: 0,
        fishDetectedFrames: 0,
        fallbackFishFrames: 0,
        whiteBarFrames: 0,
        multicolorBarFrames: 0,
        errorSamples: 0,
        totalAbsErrorPx: 0.0,
        maxAbsErrorPx: 0.0,
        avgAbsErrorPx: 0.0,
        durationMs: 0,
        popupDetected: false,
        popupKnown: false,
        outcome: "unknown"
    }
}

finalizeCatchLearningMetrics(learning, loopStartTick) {
    global LAST_CATCH_LEARNING_METRICS

    if !IsObject(learning)
        return

    learning.durationMs := Max(0, A_TickCount - loopStartTick)
    if learning.errorSamples > 0
        learning.avgAbsErrorPx := Round(learning.totalAbsErrorPx / learning.errorSamples, 3)

    popupResult := detectCatchPopupResult()
    learning.popupKnown := popupResult.known
    learning.popupDetected := popupResult.detected
    learning.outcome := popupResult.outcome
    LAST_CATCH_LEARNING_METRICS := learning
}

getLastCatchLearningMetrics() {
    global LAST_CATCH_LEARNING_METRICS
    if !IsObject(LAST_CATCH_LEARNING_METRICS)
        return false
    return LAST_CATCH_LEARNING_METRICS
}

detectCatchPopupResult() {
    if !isCatchPopupDetectionEnabled()
        return {known: false, detected: false, outcome: "unknown"}

    timeoutMs := Round(parseOptionalNumber(getInfoConfigValue("CatchPopupTimeoutMs", "1100"), 1100))
    timeoutMs := Max(100, Min(timeoutMs, 3000))
    deadline := A_TickCount + timeoutMs
    ocrAvailable := true
    while A_TickCount <= deadline {
        if detectCatchPopupByRegex(&matchType, &ocrText, &ocrAvailable) {
            if matchType = "success"
                return {known: true, detected: true, outcome: "success"}
            if matchType = "failure"
                return {known: true, detected: false, outcome: "failure"}
        }
        if !ocrAvailable
            return {known: false, detected: false, outcome: "unknown"}
        Sleep 45
    }

    return {known: true, detected: false, outcome: "failure"}
}

isCatchPopupDetectionEnabled() {
    mode := StrLower(Trim(getInfoConfigValue("CatchPopupDetect", "regex")))
    if mode = "off" || mode = "0" || mode = "false"
        return false
    if mode = "regex" || mode = "auto" || mode = "on" || mode = "1" || mode = "true"
        return hasCatchPopupRegexConfigured()
    return false
}

hasCatchPopupRegexConfigured() {
    successRegex := Trim(getInfoConfigValue("CatchPopupSuccessRegex", ""))
    failureRegex := Trim(getInfoConfigValue("CatchPopupFailureRegex", ""))

    if successRegex != "" && isValidCatchPopupRegex(successRegex)
        return true
    if failureRegex != "" && isValidCatchPopupRegex(failureRegex)
        return true
    return false
}

isValidCatchPopupRegex(pattern) {
    try {
        RegExMatch("", pattern)
        return true
    } catch {
        return false
    }
}

detectCatchPopupByRegex(&matchType, &ocrText, &ocrAvailable) {
    matchType := ""
    ocrText := readCatchPopupOcrText(&ocrAvailable)
    if !ocrAvailable
        return false

    text := Trim(RegExReplace(ocrText, "\s+", " "))
    if text = ""
        return false
    normalizedText := normalizeCatchPopupOcrText(text)

    successRegex := Trim(getInfoConfigValue("CatchPopupSuccessRegex", ""))
    if successRegex != "" {
        if matchCatchPopupRegex(successRegex, text, normalizedText) {
            matchType := "success"
            return true
        }
    }

    failureRegex := Trim(getInfoConfigValue("CatchPopupFailureRegex", ""))
    if failureRegex != "" {
        if matchCatchPopupRegex(failureRegex, text, normalizedText) {
            matchType := "failure"
            return true
        }
    }

    return false
}

matchCatchPopupRegex(pattern, rawText, normalizedText := "") {
    try {
        if RegExMatch(rawText, pattern)
            return true
    } catch {
        return false
    }

    if normalizedText = ""
        return false

    try return RegExMatch(normalizedText, pattern)
    catch
        return false
}

normalizeCatchPopupOcrText(text) {
    cleaned := StrLower(text)
    cleaned := RegExReplace(cleaned, "[^a-z0-9]+", " ")
    return Trim(RegExReplace(cleaned, "\s+", " "))
}

readCatchPopupOcrText(&ocrAvailable := true) {
    global ROBLOX_X, ROBLOX_Y

    search := getCatchPopupSearchArea()
    width := search.x2 - search.x1 + 1
    height := search.y2 - search.y1 + 1
    if width <= 0 || height <= 0 {
        ocrAvailable := false
        return ""
    }

    winX := ROBLOX_X
    winY := ROBLOX_Y
    if winX = 0 && winY = 0 {
        try WinGetClientPos &winX, &winY, , , "ahk_exe RobloxPlayerBeta.exe"
        catch {
            ocrAvailable := false
            return ""
        }
    }

    scale := parseOptionalNumber(getInfoConfigValue("CatchPopupOcrScale", "2.2"), 2.2)
    scale := Max(0.5, Min(scale, 4.0))
    lang := Trim(getInfoConfigValue("CatchPopupOcrLang", "auto"))
    if lang = ""
        lang := "auto"

    screenX := winX + search.x1
    screenY := winY + search.y1
    languages := []
    if StrLower(lang) = "auto" {
        languages.Push("")
        languages.Push("en-US")
    } else {
        languages.Push(lang)
    }

    for _, selectedLang in languages {
        try {
            if selectedLang = ""
                ocrResult := OCR.FromRect(screenX, screenY, width, height, , scale)
            else
                ocrResult := OCR.FromRect(screenX, screenY, width, height, selectedLang, scale)
            return IsObject(ocrResult) ? ("" ocrResult.Text) : ""
        } catch {
        }
    }

    ocrAvailable := false
    return ""
}

getCatchPopupSearchArea() {
    defaultArea := {x1: 120, y1: 250, x2: 760, y2: 560}
    x1 := parseOptionalNumber(getInfoConfigValue("CatchPopupX1", ""), "")
    y1 := parseOptionalNumber(getInfoConfigValue("CatchPopupY1", ""), "")
    x2 := parseOptionalNumber(getInfoConfigValue("CatchPopupX2", ""), "")
    y2 := parseOptionalNumber(getInfoConfigValue("CatchPopupY2", ""), "")

    if x1 = "" || y1 = "" || x2 = "" || y2 = ""
        return defaultArea
    if x2 < x1 || y2 < y1
        return defaultArea

    return {x1: Round(x1), y1: Round(y1), x2: Round(x2), y2: Round(y2)}
}

configureCatchingForRod(rodStats) {
    global

    if !IsObject(rodStats)
        return

    control := 0.0
    resilience := 0.0

    try control := Number(rodStats.control)
    try resilience := Number(rodStats.resilience)

    CATCHING_CENTER_RATIO := 0.35
    CATCHING_LOOKAHEAD_MS := Round(clampValue(60 - (resilience * 0.20), 28, 75))
    CATCHING_BRAKE_SPEED := clampValue(0.95 - (control * 0.45), 0.50, 1.20)
    CATCHING_DEADZONE_PX := Round(clampValue(3 + ((20 - resilience) / 20), 2, 6))

    if rodStats.HasOwnProp("catching") && IsObject(rodStats.catching)
        applyCatchingTuning(rodStats.catching)
}

applyCatchingTuning(tuning) {
    global

    if !IsObject(tuning)
        return

    if tuning.HasOwnProp("centerRatio")
        try CATCHING_CENTER_RATIO := clampValue(Number(tuning.centerRatio), 0.15, 0.48)
    if tuning.HasOwnProp("lookaheadMs")
        try CATCHING_LOOKAHEAD_MS := Round(clampValue(Number(tuning.lookaheadMs), 15, 120))
    if tuning.HasOwnProp("brakeSpeed")
        try CATCHING_BRAKE_SPEED := clampValue(Number(tuning.brakeSpeed), 0.20, 1.60)
    if tuning.HasOwnProp("deadzonePx")
        try CATCHING_DEADZONE_PX := Round(clampValue(Number(tuning.deadzonePx), 1, 10))
    if tuning.HasOwnProp("fishVelocitySmoothing")
        try CATCHING_FISH_VELOCITY_SMOOTHING := clampValue(Number(tuning.fishVelocitySmoothing), 0.05, 0.95)
    if tuning.HasOwnProp("barVelocitySmoothing")
        try CATCHING_BAR_VELOCITY_SMOOTHING := clampValue(Number(tuning.barVelocitySmoothing), 0.05, 0.95)
}

createCatchingState() {
    return {
        hasFish: false,
        lastFishX: 0,
        fishVelocity: 0.0,
        fishDirection: 0,
        hasBar: false,
        lastBarMiddleX: 0,
        barVelocity: 0.0,
        barDirection: 0,
        clickDown: GetKeyState("LButton", "P")
    }
}

updateFishState(state, xFish, dt) {
    global

    if !state.hasFish {
        state.hasFish := true
        state.lastFishX := xFish
        return
    }

    deltaX := xFish - state.lastFishX
    instantVelocity := deltaX / dt
    smoothing := CATCHING_FISH_VELOCITY_SMOOTHING
    state.fishVelocity := (state.fishVelocity * (1 - smoothing)) + (instantVelocity * smoothing)

    if Abs(deltaX) >= 1
        state.fishDirection := deltaX > 0 ? 1 : -1

    state.lastFishX := xFish
}

updateBarState(state, barMiddleX, dt) {
    global

    if !state.hasBar {
        state.hasBar := true
        state.lastBarMiddleX := barMiddleX
        return
    }

    deltaX := barMiddleX - state.lastBarMiddleX
    instantVelocity := deltaX / dt
    smoothing := CATCHING_BAR_VELOCITY_SMOOTHING
    state.barVelocity := (state.barVelocity * (1 - smoothing)) + (instantVelocity * smoothing)

    if Abs(deltaX) >= 1
        state.barDirection := deltaX > 0 ? 1 : -1

    state.lastBarMiddleX := barMiddleX
}

setControlDirection(state, direction) {
    if direction > 0 {
        if !state.clickDown {
            SendEvent "{Click down}"
            state.clickDown := true
        }
        return
    }

    if direction < 0 && state.clickDown {
        SendEvent "{Click up}"
        state.clickDown := false
    }
}

releaseControl(state) {
    if IsObject(state) && state.clickDown {
        SendEvent "{Click up}"
        state.clickDown := false
    }
}

estimateBarMiddleFromArrow(arrowX, state) {
    global

    if state.barDirection > 0
        xMiddle := arrowX + LEFT_ARROW_TO_MIDDLE_OFFSET
    else if state.barDirection < 0
        xMiddle := arrowX - RIGHT_ARROW_TO_MIDDLE_OFFSET
    else if state.clickDown
        xMiddle := arrowX + LEFT_ARROW_TO_MIDDLE_OFFSET
    else
        xMiddle := arrowX - RIGHT_ARROW_TO_MIDDLE_OFFSET

    return clampValue(xMiddle, CATCH_BAR_ARROW_LINE.x1, CATCH_BAR_ARROW_LINE.x2)
}

computePulseDelay(positionError, speedGap) {
    magnitude := Abs(positionError)
    speedBias := Abs(speedGap) * 6
    return Round(clampValue(2 + (magnitude * 0.06) + speedBias, 2, 11))
}

clampValue(value, minValue, maxValue) {
    if value < minValue
        return minValue
    if value > maxValue
        return maxValue
    return value
}

waitForCerebraCatchBarReady(timeoutMs := 1200) {
    global CEREBRA_BAR_SCAN_AREA, CATCH_BAR

    deadline := A_TickCount + Max(0, timeoutMs)
    search := CEREBRA_BAR_SCAN_AREA
    while A_TickCount <= deadline {
        if findCerebraBarX(search, &barX)
            return true
        if detectCerebraTrackBounds(search, &trackBounds)
            return true
        if findCerebraBarX(CATCH_BAR, &barX)
            return true
        if detectCerebraTrackBounds(CATCH_BAR, &trackBounds)
            return true
        Sleep 25
    }
    return false
}

getCerebraFishSearchArea(defaultSearch) {
    global CEREBRA_BAR_SCAN_AREA, CATCH_BAR

    if detectCerebraTrackBounds(CEREBRA_BAR_SCAN_AREA, &trackBounds) {
        x1 := trackBounds.x1 + 18
        x2 := trackBounds.x2 - 18
        if x2 > x1
            return {x1: x1, y1: defaultSearch.y1, x2: x2, y2: defaultSearch.y2}
    }
    if detectCerebraTrackBounds(CATCH_BAR, &trackBounds) {
        x1 := trackBounds.x1 + 18
        x2 := trackBounds.x2 - 18
        if x2 > x1
            return {x1: x1, y1: defaultSearch.y1, x2: x2, y2: defaultSearch.y2}
    }
    return defaultSearch
}

findFishIndicatorX(search, &xFish) {
    if isCerebraRodSelected() {
        if findCerebraFishXFast(search, &foundX) {
            xFish := foundX
            return true
        }
        return false
    }

    if PixelSearch(&foundX, &Y, search.x1, search.y1, search.x2, search.y2, "0x434b5b", 1) {
        xFish := foundX
        return true
    }

    return false
}

findCerebraFishXFast(search, &xFish) {
    global CEREBRA_FISH_SCAN_AREA, CEREBRA_BAR_SCAN_AREA, CEREBRA_FISH_X_COLOR, CEREBRA_FISH_X_COLOR_VARIATION, CEREBRA_FISH_WHITE, CEREBRA_FISH_WHITE_VARIATION, CEREBRA_PRIMARY_PINK, CEREBRA_PRIMARY_PINK_VARIATION, CEREBRA_LAST_FISH_X, CEREBRA_FISH_FOCUS_RADIUS

    searchAreas := [
        {x1: CEREBRA_FISH_SCAN_AREA.x1, x2: CEREBRA_FISH_SCAN_AREA.x2, y1: CEREBRA_FISH_SCAN_AREA.y1, y2: CEREBRA_FISH_SCAN_AREA.y2}
    ]

    legacyX1 := Max(0, search.x1 - 16)
    legacyX2 := search.x2 + 16
    legacyY1 := Max(0, CEREBRA_BAR_SCAN_AREA.y1 - 100)
    legacyY2 := Max(legacyY1, CEREBRA_BAR_SCAN_AREA.y1 - 14)
    searchAreas.Push({x1: legacyX1, x2: legacyX2, y1: legacyY1, y2: legacyY2})

    for _, area in searchAreas {
        x1 := area.x1
        x2 := area.x2
        y1 := area.y1
        y2 := area.y2
        if x2 <= x1 || y2 < y1
            continue

        markerY1 := y1 + Round((y2 - y1) * 0.35)
        if markerY1 > y2
            markerY1 := y1

        if CEREBRA_LAST_FISH_X > 0 {
            focusX1 := Round(clampValue(CEREBRA_LAST_FISH_X - CEREBRA_FISH_FOCUS_RADIUS, x1, x2))
            focusX2 := Round(clampValue(CEREBRA_LAST_FISH_X + CEREBRA_FISH_FOCUS_RADIUS, x1, x2))
            if focusX2 > focusX1 && PixelSearch(&foundX, &foundY, focusX1, markerY1, focusX2, y2, CEREBRA_FISH_X_COLOR, CEREBRA_FISH_X_COLOR_VARIATION) {
                xFish := foundX
                return true
            }
            if focusX2 > focusX1 && PixelSearch(&foundX, &foundY, focusX1, y1, focusX2, y2, CEREBRA_FISH_WHITE, CEREBRA_FISH_WHITE_VARIATION + 10) {
                if isCerebraFishCandidateStrong(foundX, foundY) {
                    xFish := foundX
                    return true
                }
            }
        }

        if PixelSearch(&foundX, &foundY, x1, markerY1, x2, y2, CEREBRA_FISH_X_COLOR, CEREBRA_FISH_X_COLOR_VARIATION) {
            xFish := foundX
            return true
        }

        if PixelSearch(&foundX, &foundY, x1, y1, x2, y2, CEREBRA_FISH_WHITE, CEREBRA_FISH_WHITE_VARIATION + 10) {
            if isCerebraFishCandidateStrong(foundX, foundY) {
                xFish := foundX
                return true
            }
        }

        if PixelSearch(&foundX, &foundY, x1, y1, x2, y2, CEREBRA_PRIMARY_PINK, CEREBRA_PRIMARY_PINK_VARIATION + 10) {
            xFish := foundX
            return true
        }
    }

    return false
}

isCerebraFishCandidateStrong(x, y) {
    global CEREBRA_FISH_WHITE, CEREBRA_FISH_WHITE_VARIATION, CEREBRA_PRIMARY_PINK, CEREBRA_PRIMARY_PINK_VARIATION

    score := 0
    if areColorsSimilar(PixelGetColor(x, y, "RGB"), CEREBRA_FISH_WHITE, CEREBRA_FISH_WHITE_VARIATION + 12)
        score += 3
    if areColorsSimilar(PixelGetColor(x - 2, y, "RGB"), CEREBRA_FISH_WHITE, CEREBRA_FISH_WHITE_VARIATION + 12)
        score += 1
    if areColorsSimilar(PixelGetColor(x + 2, y, "RGB"), CEREBRA_FISH_WHITE, CEREBRA_FISH_WHITE_VARIATION + 12)
        score += 1
    if areColorsSimilar(PixelGetColor(x, y - 2, "RGB"), CEREBRA_FISH_WHITE, CEREBRA_FISH_WHITE_VARIATION + 12)
        score += 1
    if areColorsSimilar(PixelGetColor(x, y + 2, "RGB"), CEREBRA_FISH_WHITE, CEREBRA_FISH_WHITE_VARIATION + 12)
        score += 1

    if areColorsSimilar(PixelGetColor(x, y + 8, "RGB"), CEREBRA_PRIMARY_PINK, CEREBRA_PRIMARY_PINK_VARIATION + 18)
        score += 2
    else if areColorsSimilar(PixelGetColor(x, y + 12, "RGB"), CEREBRA_PRIMARY_PINK, CEREBRA_PRIMARY_PINK_VARIATION + 18)
        score += 2

    return score >= 5
}

findCerebraFishX(search, &xFish) {
    global CEREBRA_BAR_SCAN_AREA, CATCH_BAR, CEREBRA_FISH_COLORS, CEREBRA_FISH_COLOR_VARIATION, CEREBRA_FISH_WHITE, CEREBRA_FISH_WHITE_VARIATION, CEREBRA_FISH_Y_OFFSET_TOP, CEREBRA_FISH_Y_OFFSET_BOTTOM, CEREBRA_FISH_SCAN_X_PADDING, CEREBRA_SEARCH_EDGE_PADDING, CEREBRA_FISH_MARKER_TOP_OFFSET, CEREBRA_FISH_MARKER_BOTTOM_OFFSET

    areaX1 := Max(0, search.x1 - CEREBRA_FISH_SCAN_X_PADDING)
    areaX2 := search.x2 + CEREBRA_FISH_SCAN_X_PADDING

    markerAnchorY := CEREBRA_BAR_SCAN_AREA.y1
    if detectCerebraTrackBounds(CEREBRA_BAR_SCAN_AREA, &trackBounds) {
        areaX1 := trackBounds.x1 + 18
        areaX2 := trackBounds.x2 - 18
        markerAnchorY := trackBounds.y
    } else if detectCerebraTrackBounds(CATCH_BAR, &trackBounds) {
        areaX1 := trackBounds.x1 + 18
        areaX2 := trackBounds.x2 - 18
        markerAnchorY := trackBounds.y
    } else if areaX2 <= areaX1 {
        areaX1 := search.x1 + CEREBRA_SEARCH_EDGE_PADDING
        areaX2 := search.x2 - CEREBRA_SEARCH_EDGE_PADDING
    }
    if areaX2 <= areaX1 {
        areaX1 := search.x1
        areaX2 := search.x2
    }

    markerY1 := Max(0, markerAnchorY - CEREBRA_FISH_MARKER_TOP_OFFSET)
    markerY2 := Max(markerY1, markerAnchorY - CEREBRA_FISH_MARKER_BOTTOM_OFFSET)

    ; Primary Cerebra signal: the white fish marker (+ with stem) above the control bar.
    if findCerebraFishMarkerX(areaX1, markerY1, areaX2, markerY2, &foundX) {
        xFish := foundX
        return true
    }

    areaY1 := Max(0, search.y1 - CEREBRA_FISH_Y_OFFSET_TOP)
    areaY2 := Max(areaY1, search.y1 - Max(6, CEREBRA_FISH_Y_OFFSET_BOTTOM))

    ; Secondary fallback: bright cross-like fish marker.
    if findCerebraBrightFishCrossX(areaX1, areaY1, areaX2, areaY2, &foundX) {
        xFish := foundX
        return true
    }

    ; New fallback: vertical pink stem marker.
    if findCerebraVerticalFishStemX(areaX1, areaY1, areaX2, areaY2, &foundX) {
        xFish := foundX
        return true
    }

    ; Legacy fallbacks.
    if findCerebraPinkFishX(areaX1, areaY1, areaX2, areaY2, &foundX) {
        xFish := foundX
        return true
    }
    if findWhiteCrossX(areaX1, areaY1, areaX2, areaY2, CEREBRA_FISH_WHITE, CEREBRA_FISH_WHITE_VARIATION, &foundX) {
        xFish := foundX
        return true
    }

    for _, targetColor in CEREBRA_FISH_COLORS {
        if PixelSearch(&foundX, &Y, areaX1, areaY1, areaX2, areaY2, targetColor, CEREBRA_FISH_COLOR_VARIATION) {
            xFish := foundX
            return true
        }
    }

    return false
}

findCerebraFishMarkerX(x1, y1, x2, y2, &xFish) {
    global CEREBRA_FISH_WHITE, CEREBRA_WHITE_CORE_VARIATION, CEREBRA_FISH_MARKER_MIN_VERTICAL_HITS, CEREBRA_FISH_WHITE_SCAN_STEP

    if x2 <= x1 || y2 < y1
        return false

    step := Max(1, CEREBRA_FISH_WHITE_SCAN_STEP)
    centerX := Round((x1 + x2) / 2)
    bestX := 0
    bestScore := -999999

    x := x1
    while x <= x2 {
        verticalHits := 0
        plusSupport := 0

        y := y1
        while y <= y2 {
            color := PixelGetColor(x, y, "RGB")
            isWhite := areColorsSimilar(color, CEREBRA_FISH_WHITE, CEREBRA_WHITE_CORE_VARIATION) || isCerebraBrightWhiteColor(color)
            if isWhite {
                verticalHits += 1

                if x > x1 + 2 && x < x2 - 2 {
                    leftColor := PixelGetColor(x - 2, y, "RGB")
                    rightColor := PixelGetColor(x + 2, y, "RGB")
                    leftWhite := areColorsSimilar(leftColor, CEREBRA_FISH_WHITE, CEREBRA_WHITE_CORE_VARIATION) || isCerebraBrightWhiteColor(leftColor)
                    rightWhite := areColorsSimilar(rightColor, CEREBRA_FISH_WHITE, CEREBRA_WHITE_CORE_VARIATION) || isCerebraBrightWhiteColor(rightColor)
                    if leftWhite && rightWhite
                        plusSupport += 1
                }
            }
            y += step
        }

        if verticalHits >= CEREBRA_FISH_MARKER_MIN_VERTICAL_HITS {
            score := (verticalHits * 4) + (plusSupport * 10) - (Abs(x - centerX) * 0.40)
            if score > bestScore {
                bestScore := score
                bestX := x
            }
        }

        x += 1
    }

    if bestX = 0
        return false

    xFish := bestX
    return true
}

findCerebraBrightFishCrossX(x1, y1, x2, y2, &xFish) {
    global CEREBRA_FISH_WHITE_SCAN_STEP

    step := Max(1, CEREBRA_FISH_WHITE_SCAN_STEP)
    y := y1
    while y <= y2 {
        x := x1
        while x <= x2 {
            if isCerebraBrightWhiteColor(PixelGetColor(x, y, "RGB")) {
                hHits := 0
                if isCerebraBrightWhiteColor(PixelGetColor(x - 2, y, "RGB"))
                    hHits += 1
                if isCerebraBrightWhiteColor(PixelGetColor(x + 2, y, "RGB"))
                    hHits += 1
                if isCerebraBrightWhiteColor(PixelGetColor(x - 4, y, "RGB"))
                    hHits += 1
                if isCerebraBrightWhiteColor(PixelGetColor(x + 4, y, "RGB"))
                    hHits += 1

                vHits := 0
                if isCerebraBrightWhiteColor(PixelGetColor(x, y - 2, "RGB"))
                    vHits += 1
                if isCerebraBrightWhiteColor(PixelGetColor(x, y + 2, "RGB"))
                    vHits += 1
                if isCerebraBrightWhiteColor(PixelGetColor(x, y - 4, "RGB"))
                    vHits += 1
                if isCerebraBrightWhiteColor(PixelGetColor(x, y + 4, "RGB"))
                    vHits += 1

                if hHits >= 2 && vHits >= 2 {
                    xFish := x
                    return true
                }
            }
            x += step
        }
        y += step
    }
    return false
}

findCerebraVerticalFishStemX(x1, y1, x2, y2, &xFish) {
    global CEREBRA_FISH_VERTICAL_MIN_HITS, CEREBRA_FISH_VERTICAL_MIN_HEIGHT

    bestX := 0
    bestScore := -999999

    x := x1
    while x <= x2 {
        hits := 0
        minY := 99999
        maxY := -1

        y := y1
        while y <= y2 {
            color := PixelGetColor(x, y, "RGB")
            if isCerebraMarkerPinkColor(color) {
                hits += 1
                if y < minY
                    minY := y
                if y > maxY
                    maxY := y
            }
            y += 1
        }

        if hits >= CEREBRA_FISH_VERTICAL_MIN_HITS && maxY > minY {
            height := maxY - minY + 1
            if height >= CEREBRA_FISH_VERTICAL_MIN_HEIGHT {
                score := (hits * 4) + height
                if score > bestScore {
                    bestScore := score
                    bestX := x
                }
            }
        }
        x += 1
    }

    if bestX = 0
        return false

    xFish := bestX
    return true
}

findCerebraPinkFishX(x1, y1, x2, y2, &xFish) {
    global CEREBRA_FISH_COLORS, CEREBRA_FISH_COLOR_VARIATION, CEREBRA_FISH_MIN_COLUMN_HITS, CEREBRA_FISH_MIN_SEGMENT_WIDTH, CEREBRA_FISH_MAX_SEGMENT_WIDTH, CEREBRA_FISH_MIN_HEIGHT

    width := x2 - x1 + 1
    if width <= 0
        return false

    colHits := []
    colMinY := []
    colMaxY := []

    Loop width {
        colHits.Push(0)
        colMinY.Push(y2 + 1)
        colMaxY.Push(y1 - 1)
    }

    x := x1
    while x <= x2 {
        idx := x - x1 + 1
        y := y1
        while y <= y2 {
            color := PixelGetColor(x, y, "RGB")
            if isColorInPalette(color, CEREBRA_FISH_COLORS, CEREBRA_FISH_COLOR_VARIATION) {
                colHits[idx] := colHits[idx] + 1
                if y < colMinY[idx]
                    colMinY[idx] := y
                if y > colMaxY[idx]
                    colMaxY[idx] := y
            }
            y += 2
        }
        x += 1
    }

    bestSegment := false
    bestScore := -999999
    segmentStart := 0

    Loop width {
        idx := A_Index
        isActive := colHits[idx] >= CEREBRA_FISH_MIN_COLUMN_HITS

        if isActive {
            if segmentStart = 0
                segmentStart := idx
            continue
        }

        if segmentStart > 0 {
            evaluateCerebraFishSegment(segmentStart, idx - 1, x1, colHits, colMinY, colMaxY, &bestSegment, &bestScore)
            segmentStart := 0
        }
    }

    if segmentStart > 0
        evaluateCerebraFishSegment(segmentStart, width, x1, colHits, colMinY, colMaxY, &bestSegment, &bestScore)

    if !IsObject(bestSegment)
        return false

    xFish := Round((bestSegment.x1 + bestSegment.x2) / 2)
    return true
}

evaluateCerebraFishSegment(startIdx, endIdx, baseX, colHits, colMinY, colMaxY, &bestSegment, &bestScore) {
    global CEREBRA_FISH_MIN_SEGMENT_WIDTH, CEREBRA_FISH_MAX_SEGMENT_WIDTH, CEREBRA_FISH_MIN_HEIGHT

    segmentWidth := endIdx - startIdx + 1
    if segmentWidth < CEREBRA_FISH_MIN_SEGMENT_WIDTH || segmentWidth > CEREBRA_FISH_MAX_SEGMENT_WIDTH
        return

    minY := 99999
    maxY := -1
    hitSum := 0
    idx := startIdx
    while idx <= endIdx {
        hitSum += colHits[idx]
        if colMinY[idx] < minY
            minY := colMinY[idx]
        if colMaxY[idx] > maxY
            maxY := colMaxY[idx]
        idx += 1
    }

    if maxY <= minY
        return

    segmentHeight := maxY - minY + 1
    if segmentHeight < CEREBRA_FISH_MIN_HEIGHT
        return

    score := (hitSum * 5) + (segmentHeight * 3) - (Abs(segmentWidth - 8) * 4)
    if !IsObject(bestSegment) || score > bestScore {
        xLeft := baseX + startIdx - 1
        xRight := baseX + endIdx - 1
        bestSegment := {
            x1: xLeft,
            x2: xRight,
            y1: minY,
            y2: maxY,
            width: segmentWidth,
            height: segmentHeight,
            pixelCount: hitSum
        }
        bestScore := score
    }
}

findWhiteCrossX(x1, y1, x2, y2, targetWhite, variation, &xFish) {
    y := y1
    while y <= y2 {
        x := x1
        while x <= x2 {
            if isWhiteCrossAt(x, y, targetWhite, variation) {
                xFish := x
                return true
            }
            x += 2
        }
        y += 2
    }
    return false
}

isWhiteCrossAt(x, y, targetWhite, variation) {
    center := PixelGetColor(x, y, "RGB")
    if !areColorsSimilar(center, targetWhite, variation)
        return false

    hasHorizontal := (areColorsSimilar(PixelGetColor(x - 2, y, "RGB"), targetWhite, variation) && areColorsSimilar(PixelGetColor(x + 2, y, "RGB"), targetWhite, variation))
        || (areColorsSimilar(PixelGetColor(x - 3, y, "RGB"), targetWhite, variation) && areColorsSimilar(PixelGetColor(x + 3, y, "RGB"), targetWhite, variation))
    hasVertical := (areColorsSimilar(PixelGetColor(x, y - 2, "RGB"), targetWhite, variation) && areColorsSimilar(PixelGetColor(x, y + 2, "RGB"), targetWhite, variation))
        || (areColorsSimilar(PixelGetColor(x, y - 3, "RGB"), targetWhite, variation) && areColorsSimilar(PixelGetColor(x, y + 3, "RGB"), targetWhite, variation))

    if !hasHorizontal || !hasVertical
        return false
    return true
}

getControlBarProperties() {
    global CEREBRA_BAR_SCAN_AREA, CATCH_BAR
    search := CATCH_BAR

    if isCerebraRodSelected() {
        search := CEREBRA_BAR_SCAN_AREA
        if findCerebraBarXFast(search, &barX)
            return {isWhite: true, x: barX}
        if findCerebraBarXFast(CATCH_BAR, &barX)
            return {isWhite: true, x: barX}
        return {isWhite: false, x: 0}
    }

    if PixelSearch(&X, &Y, search.x1, search.y1, search.x2, search.y2, "0xffffff", 1)
        return {isWhite: true, x: X}
    return {isWhite: false, x: 0}
}

findCerebraBarXFast(searchArea, &barX) {
    global CONTROL_BAR_WIDTH, CONTROL_BAR_HALF_WIDTH, CEREBRA_DEFAULT_BAR_WIDTH, CEREBRA_LAST_BAR_BOUNDS, CEREBRA_PRIMARY_PINK, CEREBRA_PRIMARY_PINK_VARIATION, CEREBRA_BAR_SIDE_PADDING

    expectedWidth := CONTROL_BAR_WIDTH > 40 ? CONTROL_BAR_WIDTH : CEREBRA_DEFAULT_BAR_WIDTH
    x1 := searchArea.x1
    x2 := searchArea.x2
    if x2 <= x1
        return false

    baseY := Round((searchArea.y1 + searchArea.y2) / 2)
    preferredCenter := 0
    if IsObject(CEREBRA_LAST_BAR_BOUNDS)
        preferredCenter := Round((CEREBRA_LAST_BAR_BOUNDS.x1 + CEREBRA_LAST_BAR_BOUNDS.x2) / 2)

    whiteY1 := searchArea.y1
    whiteY2 := searchArea.y2
    if findCerebraWhiteEdgePairQuick(x1, whiteY1, x2, whiteY2, preferredCenter, expectedWidth, &leftMarkerX, &rightMarkerX) {
        centerX := Round((leftMarkerX + rightMarkerX) / 2)
        inferredWidth := (rightMarkerX - leftMarkerX + 1) + (CEREBRA_BAR_SIDE_PADDING * 2)
        width := Round(clampValue(inferredWidth, 55, 220))
        if IsObject(CEREBRA_LAST_BAR_BOUNDS) {
            prevWidth := CEREBRA_LAST_BAR_BOUNDS.width
            prevCenter := Round((CEREBRA_LAST_BAR_BOUNDS.x1 + CEREBRA_LAST_BAR_BOUNDS.x2) / 2)
            width := Round((prevWidth * 0.65) + (width * 0.35))
            if Abs(centerX - prevCenter) > 45
                centerX := Round((prevCenter * 0.70) + (centerX * 0.30))
        }
        barLeft := Round(clampValue(centerX - (width / 2), x1, x2))
        barRight := Round(clampValue(barLeft + width - 1, barLeft + 1, x2))
        width := barRight - barLeft + 1
        if width >= 55 && width <= 220 {
            CONTROL_BAR_WIDTH := width
            CONTROL_BAR_HALF_WIDTH := Round(width / 2)
            barX := barLeft
            y1 := Max(0, baseY - 6)
            y2 := baseY + 6
            CEREBRA_LAST_BAR_BOUNDS := {x1: barLeft, y1: y1, x2: barRight, y2: y2, width: width, height: (y2 - y1 + 1), pixelCount: width}
            return true
        }
    }

    yOffsets := [0, -1, 1, -2, 2]
    for _, yOff in yOffsets {
        rowY := baseY + yOff
        if !PixelSearch(&hitX, &hitY, x1, rowY, x2, rowY, CEREBRA_PRIMARY_PINK, CEREBRA_PRIMARY_PINK_VARIATION + 12)
            continue

        left := hitX
        while left > x1 {
            c := PixelGetColor(left - 1, rowY, "RGB")
            if !(isCerebraPrimaryPinkColor(c) || isCerebraMarkerPinkColor(c))
                break
            left -= 1
        }

        right := hitX
        while right < x2 {
            c := PixelGetColor(right + 1, rowY, "RGB")
            if !(isCerebraPrimaryPinkColor(c) || isCerebraMarkerPinkColor(c))
                break
            right += 1
        }

        width := right - left + 1
        if width < 55 || width > 220
            continue
        if expectedWidth > 0 && Abs(width - expectedWidth) > 130 && IsObject(CEREBRA_LAST_BAR_BOUNDS)
            continue

        CONTROL_BAR_WIDTH := width
        CONTROL_BAR_HALF_WIDTH := Round(width / 2)
        barX := left
        y1 := Max(0, rowY - 6)
        y2 := rowY + 6
        CEREBRA_LAST_BAR_BOUNDS := {x1: left, y1: y1, x2: right, y2: y2, width: width, height: (y2 - y1 + 1), pixelCount: width}
        return true
    }

    return false
}

findCerebraWhiteEdgePairQuick(x1, y1, x2, y2, preferredCenter, expectedWidth, &leftX, &rightX) {
    global CEREBRA_BAR_WHITE_COLOR, CEREBRA_BAR_WHITE_VARIATION

    if y2 < y1
        return false

    midX := preferredCenter > 0 ? preferredCenter : Round((x1 + x2) / 2)
    midX := Round(clampValue(midX, x1 + 30, x2 - 30))
    variation := CEREBRA_BAR_WHITE_VARIATION + 18
    bestLeft := 0
    bestRight := 0
    bestScore := 999999

    y := y1
    while y <= y2 {
        foundLeft := PixelSearch(&lx, &ly, x1, y, midX - 12, y, CEREBRA_BAR_WHITE_COLOR, variation)
        foundRight := PixelSearch(&rx, &ry, midX + 12, y, x2, y, CEREBRA_BAR_WHITE_COLOR, variation)
        if foundLeft && foundRight && rx > lx {
            width := rx - lx
            if width >= 50 && width <= 210 {
                centerX := Round((lx + rx) / 2)
                score := Abs(width - expectedWidth)
                if preferredCenter > 0
                    score += Abs(centerX - preferredCenter) * 2

                ; Prefer white markers that sit inside the pink control body.
                if isCerebraMarkerPinkColor(PixelGetColor(lx + 6, y, "RGB"))
                    score -= 10
                else
                    score += 10
                if isCerebraMarkerPinkColor(PixelGetColor(rx - 6, y, "RGB"))
                    score -= 10
                else
                    score += 10

                centerColor := PixelGetColor(centerX, y, "RGB")
                if isCerebraPrimaryPinkColor(centerColor) || isCerebraBrightWhiteColor(centerColor)
                    score -= 6
                else
                    score += 6

                if bestLeft = 0 || score < bestScore {
                    bestLeft := lx
                    bestRight := rx
                    bestScore := score
                }
            }
        }
        y += 2
    }

    if bestLeft = 0 || bestRight = 0
        return false

    leftX := bestLeft
    rightX := bestRight
    return true
}

considerCerebraFastSegment(startX, endX, width, expectedWidth, preferredCenter, &bestStart, &bestEnd, &bestScore) {
    if width < 55 || width > 220
        return

    centerX := Round((startX + endX) / 2)
    score := Abs(width - expectedWidth) * 5
    if preferredCenter > 0
        score += Abs(centerX - preferredCenter) * 2

    if bestStart = 0 || score < bestScore {
        bestStart := startX
        bestEnd := endX
        bestScore := score
    }
}

isCerebraRodSelected() {
    global SELECTED_ROD_NAME
    if isCerebraRodName(SELECTED_ROD_NAME)
        return true

    stats := getSelectedRodStats()
    if IsObject(stats) {
        name := ""
        try name := stats.name
        if isCerebraRodName(name)
            return true
    }

    return false
}

isCerebraRodName(name) {
    normalized := StrLower(Trim("" name))
    normalized := RegExReplace(normalized, "\s+", " ")
    return normalized = "cerebra" || normalized = "cerebra rod"
}

findCerebraBarX(searchArea, &barX) {
    global CONTROL_BAR_WIDTH, CONTROL_BAR_HALF_WIDTH, CEREBRA_DEFAULT_BAR_WIDTH, CEREBRA_LAST_BAR_BOUNDS, CEREBRA_LAST_TRACK_BOUNDS, CEREBRA_SEARCH_EDGE_PADDING, CEREBRA_BAR_Y_OFFSET_TOP, CEREBRA_BAR_Y_OFFSET_BOTTOM, CEREBRA_BAR_FOCUS_EXPAND_X, CEREBRA_BAR_FOCUS_EXPAND_Y, CEREBRA_BAR_SCAN_X_PADDING, CEREBRA_BAR_BLUE_Y_OFFSET_TOP, CEREBRA_BAR_BLUE_Y_OFFSET_BOTTOM, CEREBRA_BAR_SIDE_PADDING, CEREBRA_BAR_MIN_RUN_WIDTH, CEREBRA_BAR_MAX_RUN_WIDTH

    expectedWidth := CONTROL_BAR_WIDTH > 40 ? CONTROL_BAR_WIDTH : CEREBRA_DEFAULT_BAR_WIDTH

    ; Primary Cerebra model: pink body defines width, white interior defines center.
    if scanCerebraBarFromPinkAndWhite(searchArea, expectedWidth, &bounds) {
        applyCerebraBarBounds(bounds, &barX)
        return true
    }

    if detectCerebraTrackBounds(searchArea, &trackBounds) {
        CEREBRA_LAST_TRACK_BOUNDS := trackBounds
        if scanCerebraBarByBorder(trackBounds, expectedWidth, &bounds) {
            applyCerebraBarBounds(bounds, &barX)
            return true
        }
    }

    if IsObject(CEREBRA_LAST_TRACK_BOUNDS) {
        if scanCerebraBarByBorder(CEREBRA_LAST_TRACK_BOUNDS, expectedWidth, &bounds) {
            applyCerebraBarBounds(bounds, &barX)
            return true
        }
    }

    ; Legacy side-marker fallback.
    blueX1 := Max(0, searchArea.x1 - CEREBRA_BAR_SCAN_X_PADDING)
    blueX2 := searchArea.x2 + CEREBRA_BAR_SCAN_X_PADDING
    blueY1 := searchArea.y1 + CEREBRA_BAR_BLUE_Y_OFFSET_TOP
    blueY2 := Min(searchArea.y2, searchArea.y1 + CEREBRA_BAR_BLUE_Y_OFFSET_BOTTOM)
    if blueY2 < blueY1
        blueY2 := blueY1

    if findCerebraWhiteSidePair(blueX1, blueY1, blueX2, blueY2, expectedWidth, &leftMarkerX, &rightMarkerX) {
        barLeft := Round(clampValue(leftMarkerX - CEREBRA_BAR_SIDE_PADDING, blueX1, blueX2))
        barRight := Round(clampValue(rightMarkerX + CEREBRA_BAR_SIDE_PADDING, barLeft + 1, blueX2))
        barWidth := barRight - barLeft + 1
        if barWidth >= CEREBRA_BAR_MIN_RUN_WIDTH && barWidth <= CEREBRA_BAR_MAX_RUN_WIDTH {
            bounds := {
                x1: barLeft,
                y1: blueY1,
                x2: barRight,
                y2: blueY2,
                width: barWidth,
                height: (blueY2 - blueY1 + 1),
                pixelCount: 1
            }
            applyCerebraBarBounds(bounds, &barX)
            return true
        }
    }

    ; Final fallback to previous palette scan.
    fullX1 := searchArea.x1 + CEREBRA_SEARCH_EDGE_PADDING
    fullX2 := searchArea.x2 - CEREBRA_SEARCH_EDGE_PADDING
    if fullX2 <= fullX1 {
        fullX1 := searchArea.x1
        fullX2 := searchArea.x2
    }

    fullY1 := Max(0, searchArea.y1 - CEREBRA_BAR_Y_OFFSET_TOP)
    fullY2 := Max(fullY1, searchArea.y2 + CEREBRA_BAR_Y_OFFSET_BOTTOM)

    if IsObject(CEREBRA_LAST_BAR_BOUNDS) {
        focus := expandCerebraBounds(CEREBRA_LAST_BAR_BOUNDS, CEREBRA_BAR_FOCUS_EXPAND_X, CEREBRA_BAR_FOCUS_EXPAND_Y, fullX1, fullY1, fullX2, fullY2)
        if scanCerebraBarBounds(focus.x1, focus.y1, focus.x2, focus.y2, expectedWidth, &bounds) {
            applyCerebraBarBounds(bounds, &barX)
            return true
        }
    }

    if scanCerebraBarBounds(fullX1, fullY1, fullX2, fullY2, expectedWidth, &bounds) {
        applyCerebraBarBounds(bounds, &barX)
        return true
    }

    return false
}

scanCerebraBarFromPinkAndWhite(searchArea, expectedWidth, &bounds) {
    global CEREBRA_LAST_BAR_BOUNDS, CEREBRA_BAR_SCAN_X_PADDING, CEREBRA_BAR_SCAN_TOP_OFFSET, CEREBRA_BAR_SCAN_BOTTOM_OFFSET, CEREBRA_BAR_PINK_COLUMN_MIN_HITS, CEREBRA_BAR_COLORS, CEREBRA_BAR_COLOR_VARIATION, CEREBRA_FISH_WHITE, CEREBRA_WHITE_CORE_VARIATION, CEREBRA_BAR_MIN_RUN_WIDTH, CEREBRA_BAR_MAX_RUN_WIDTH

    if detectCerebraTrackBounds(searchArea, &trackBounds) {
        x1 := trackBounds.x1 + 20
        x2 := trackBounds.x2 - 20
        yCenter := trackBounds.y
    } else {
        x1 := Max(0, searchArea.x1 - CEREBRA_BAR_SCAN_X_PADDING)
        x2 := searchArea.x2 + CEREBRA_BAR_SCAN_X_PADDING
        yCenter := Round((searchArea.y1 + searchArea.y2) / 2)
    }
    if x2 <= x1
        return false

    y1 := Max(0, yCenter - CEREBRA_BAR_SCAN_TOP_OFFSET)
    y2 := yCenter + CEREBRA_BAR_SCAN_BOTTOM_OFFSET
    if y2 < y1
        return false

    width := x2 - x1 + 1
    pinkHits := []
    whiteHits := []
    Loop width {
        pinkHits.Push(0)
        whiteHits.Push(0)
    }

    x := x1
    while x <= x2 {
        idx := x - x1 + 1
        y := y1
        while y <= y2 {
            color := PixelGetColor(x, y, "RGB")
            if isColorInPalette(color, CEREBRA_BAR_COLORS, CEREBRA_BAR_COLOR_VARIATION)
                pinkHits[idx] := pinkHits[idx] + 1

            if areColorsSimilar(color, CEREBRA_FISH_WHITE, CEREBRA_WHITE_CORE_VARIATION) || isCerebraBrightWhiteColor(color)
                whiteHits[idx] := whiteHits[idx] + 1
            y += 1
        }
        x += 1
    }

    preferredCenter := 0
    if IsObject(CEREBRA_LAST_BAR_BOUNDS)
        preferredCenter := Round((CEREBRA_LAST_BAR_BOUNDS.x1 + CEREBRA_LAST_BAR_BOUNDS.x2) / 2)

    bestSegment := false
    bestScore := 999999
    segmentStart := 0

    Loop width {
        idx := A_Index
        isActive := pinkHits[idx] >= CEREBRA_BAR_PINK_COLUMN_MIN_HITS
        if isActive {
            if segmentStart = 0
                segmentStart := idx
            continue
        }

        if segmentStart > 0 {
            evaluateCerebraPinkWhiteSegment(segmentStart, idx - 1, x1, pinkHits, whiteHits, expectedWidth, preferredCenter, &bestSegment, &bestScore)
            segmentStart := 0
        }
    }

    if segmentStart > 0
        evaluateCerebraPinkWhiteSegment(segmentStart, width, x1, pinkHits, whiteHits, expectedWidth, preferredCenter, &bestSegment, &bestScore)

    if !IsObject(bestSegment)
        return false

    halfWidth := bestSegment.width / 2
    barLeft := Round(clampValue(bestSegment.centerX - halfWidth, x1, x2))
    barRight := Round(clampValue(barLeft + bestSegment.width - 1, barLeft + 1, x2))
    barWidth := barRight - barLeft + 1
    if barWidth < CEREBRA_BAR_MIN_RUN_WIDTH || barWidth > CEREBRA_BAR_MAX_RUN_WIDTH
        return false

    bounds := {
        x1: barLeft,
        y1: y1,
        x2: barRight,
        y2: y2,
        width: barWidth,
        height: (y2 - y1 + 1),
        pixelCount: bestSegment.pinkSum + bestSegment.whiteSum
    }
    return true
}

evaluateCerebraPinkWhiteSegment(startIdx, endIdx, baseX, pinkHits, whiteHits, expectedWidth, preferredCenter, &bestSegment, &bestScore) {
    global CEREBRA_BAR_MIN_RUN_WIDTH, CEREBRA_BAR_MAX_RUN_WIDTH, CEREBRA_BAR_WHITE_CORE_MIN_HITS

    segmentWidth := endIdx - startIdx + 1
    if segmentWidth < CEREBRA_BAR_MIN_RUN_WIDTH || segmentWidth > CEREBRA_BAR_MAX_RUN_WIDTH
        return

    pinkSum := 0
    whiteSum := 0
    weightedWhiteX := 0

    idx := startIdx
    while idx <= endIdx {
        pinkSum += pinkHits[idx]
        whiteSum += whiteHits[idx]
        if whiteHits[idx] > 0
            weightedWhiteX += (baseX + idx - 1) * whiteHits[idx]
        idx += 1
    }

    if pinkSum <= 0 || whiteSum < CEREBRA_BAR_WHITE_CORE_MIN_HITS
        return

    xLeft := baseX + startIdx - 1
    xRight := baseX + endIdx - 1
    centerX := whiteSum > 0 ? Round(weightedWhiteX / whiteSum) : Round((xLeft + xRight) / 2)

    score := (Abs(segmentWidth - expectedWidth) * 6) - (pinkSum * 2) - (whiteSum * 5)
    if preferredCenter > 0
        score += Abs(centerX - preferredCenter) * 2

    if !IsObject(bestSegment) || score < bestScore {
        bestSegment := {
            x1: xLeft,
            x2: xRight,
            width: segmentWidth,
            centerX: centerX,
            pinkSum: pinkSum,
            whiteSum: whiteSum
        }
        bestScore := score
    }
}

detectCerebraTrackBounds(searchArea, &bounds) {
    global CEREBRA_TRACK_X_PADDING, CEREBRA_TRACK_Y_OFFSET_TOP, CEREBRA_TRACK_Y_OFFSET_BOTTOM

    x1 := Max(0, searchArea.x1 - CEREBRA_TRACK_X_PADDING)
    x2 := searchArea.x2 + CEREBRA_TRACK_X_PADDING
    y1 := Max(0, searchArea.y1 - CEREBRA_TRACK_Y_OFFSET_TOP)
    y2 := searchArea.y2 + CEREBRA_TRACK_Y_OFFSET_BOTTOM

    if x2 <= x1 || y2 < y1
        return false

    bestWidth := 0
    bestStart := 0
    bestEnd := 0
    bestY := y1

    y := y1
    while y <= y2 {
        runStart := 0
        x := x1
        while x <= x2 {
            color := PixelGetColor(x, y, "RGB")
            if isCerebraTrackColor(color) {
                if runStart = 0
                    runStart := x
            } else if runStart > 0 {
                maybeAcceptCerebraTrackRun(runStart, x - 1, y, x1, y1, x2, y2, &bestWidth, &bestStart, &bestEnd, &bestY)
                runStart := 0
            }
            x += 1
        }

        if runStart > 0 {
            maybeAcceptCerebraTrackRun(runStart, x2, y, x1, y1, x2, y2, &bestWidth, &bestStart, &bestEnd, &bestY)
        }
        y += 1
    }

    if bestWidth <= 0
        return false

    bounds := {
        x1: bestStart,
        x2: bestEnd,
        y: bestY,
        width: bestWidth
    }
    return true
}

maybeAcceptCerebraTrackRun(runStartX, runEndX, runY, searchX1, searchY1, searchX2, searchY2, &bestWidth, &bestStart, &bestEnd, &bestY) {
    global CEREBRA_TRACK_MIN_RUN_WIDTH

    runWidth := runEndX - runStartX + 1
    if runWidth < CEREBRA_TRACK_MIN_RUN_WIDTH
        return
    if !hasCerebraBoundaryPairNearRun(runStartX, runEndX, runY, searchX1, searchY1, searchX2, searchY2)
        return

    if runWidth > bestWidth {
        bestWidth := runWidth
        bestStart := runStartX
        bestEnd := runEndX
        bestY := runY
    }
}

hasCerebraBoundaryPairNearRun(runStartX, runEndX, runY, searchX1, searchY1, searchX2, searchY2) {
    if !hasCerebraBoundaryPairInArea(runStartX, runY, searchX1, searchY1, searchX2, searchY2)
        return false
    if !hasCerebraBoundaryPairInArea(runEndX, runY, searchX1, searchY1, searchX2, searchY2)
        return false
    return true
}

hasCerebraBoundaryPairInArea(centerX, centerY, searchX1, searchY1, searchX2, searchY2) {
    global CEREBRA_BOUNDARY_SCAN_X_RADIUS, CEREBRA_BOUNDARY_SCAN_Y_RADIUS, CEREBRA_BOUNDARY_MIN_PAIR_HITS

    areaX1 := Max(searchX1, centerX - CEREBRA_BOUNDARY_SCAN_X_RADIUS)
    areaX2 := Min(searchX2, centerX + CEREBRA_BOUNDARY_SCAN_X_RADIUS)
    areaY1 := Max(searchY1, centerY - CEREBRA_BOUNDARY_SCAN_Y_RADIUS)
    areaY2 := Min(searchY2, centerY + CEREBRA_BOUNDARY_SCAN_Y_RADIUS)
    if areaX2 < areaX1 || areaY2 < areaY1
        return false

    pairHits := 0
    y := areaY1
    while y <= areaY2 {
        x := areaX1
        while x <= areaX2 {
            color := PixelGetColor(x, y, "RGB")
            if hasCerebraBoundaryAdjacentPairAt(x, y, color, areaX1, areaY1, areaX2, areaY2) {
                pairHits += 1
                if pairHits >= CEREBRA_BOUNDARY_MIN_PAIR_HITS
                    return true
            }
            x += 1
        }
        y += 1
    }

    return false
}

hasCerebraBoundaryAdjacentPairAt(x, y, color, limitX1, limitY1, limitX2, limitY2) {
    global CEREBRA_BOUNDARY_ADJACENT_DISTANCE

    sourceIsA := isCerebraBoundaryColorA(color)
    sourceIsB := isCerebraBoundaryColorB(color)
    if !sourceIsA && !sourceIsB
        return false

    scanX1 := Max(limitX1, x - CEREBRA_BOUNDARY_ADJACENT_DISTANCE)
    scanX2 := Min(limitX2, x + CEREBRA_BOUNDARY_ADJACENT_DISTANCE)
    scanY1 := Max(limitY1, y - CEREBRA_BOUNDARY_ADJACENT_DISTANCE)
    scanY2 := Min(limitY2, y + CEREBRA_BOUNDARY_ADJACENT_DISTANCE)

    ny := scanY1
    while ny <= scanY2 {
        nx := scanX1
        while nx <= scanX2 {
            if nx != x || ny != y {
                neighborColor := PixelGetColor(nx, ny, "RGB")
                if sourceIsA && isCerebraBoundaryColorB(neighborColor)
                    return true
                if sourceIsB && isCerebraBoundaryColorA(neighborColor)
                    return true
            }
            nx += 1
        }
        ny += 1
    }

    return false
}

scanCerebraBarByBorder(trackBounds, expectedWidth, &bounds) {
    global CATCH_BAR, CEREBRA_LAST_BAR_BOUNDS, CEREBRA_BAR_BORDER_TOP_OFFSET, CEREBRA_BAR_BORDER_BOTTOM_OFFSET, CEREBRA_BAR_MIN_BORDER_HITS

    x1 := trackBounds.x1 + 22
    x2 := trackBounds.x2 - 22
    if x2 <= x1
        return false

    topY1 := Max(0, CATCH_BAR.y1 - CEREBRA_BAR_BORDER_TOP_OFFSET)
    topY2 := topY1 + 3
    botY1 := Max(topY2 + 1, CATCH_BAR.y2 - CEREBRA_BAR_BORDER_BOTTOM_OFFSET)
    botY2 := botY1 + 3

    width := x2 - x1 + 1
    colStrength := []
    colActive := []
    Loop width {
        colStrength.Push(0)
        colActive.Push(false)
    }

    x := x1
    while x <= x2 {
        idx := x - x1 + 1
        topHits := 0
        y := topY1
        while y <= topY2 {
            if isCerebraMarkerPinkColor(PixelGetColor(x, y, "RGB"))
                topHits += 1
            y += 1
        }

        botHits := 0
        y := botY1
        while y <= botY2 {
            if isCerebraMarkerPinkColor(PixelGetColor(x, y, "RGB"))
                botHits += 1
            y += 1
        }

        colStrength[idx] := topHits + botHits
        if topHits >= CEREBRA_BAR_MIN_BORDER_HITS && botHits >= CEREBRA_BAR_MIN_BORDER_HITS
            colActive[idx] := true
        x += 1
    }

    bestSegment := false
    bestScore := 999999
    segmentStart := 0
    preferredCenter := 0
    if IsObject(CEREBRA_LAST_BAR_BOUNDS)
        preferredCenter := Round((CEREBRA_LAST_BAR_BOUNDS.x1 + CEREBRA_LAST_BAR_BOUNDS.x2) / 2)

    Loop width {
        idx := A_Index
        isActive := colActive[idx]

        if isActive {
            if segmentStart = 0
                segmentStart := idx
            continue
        }

        if segmentStart > 0 {
            evaluateCerebraBorderSegment(segmentStart, idx - 1, x1, topY1, botY2, colStrength, expectedWidth, preferredCenter, &bestSegment, &bestScore)
            segmentStart := 0
        }
    }

    if segmentStart > 0
        evaluateCerebraBorderSegment(segmentStart, width, x1, topY1, botY2, colStrength, expectedWidth, preferredCenter, &bestSegment, &bestScore)

    if !IsObject(bestSegment)
        return false

    bounds := bestSegment
    return true
}

evaluateCerebraBorderSegment(startIdx, endIdx, baseX, y1, y2, colStrength, expectedWidth, preferredCenter, &bestSegment, &bestScore) {
    global CEREBRA_BAR_MIN_RUN_WIDTH, CEREBRA_BAR_MAX_RUN_WIDTH

    segmentWidth := endIdx - startIdx + 1
    if segmentWidth < CEREBRA_BAR_MIN_RUN_WIDTH || segmentWidth > CEREBRA_BAR_MAX_RUN_WIDTH
        return

    strength := 0
    idx := startIdx
    while idx <= endIdx {
        strength += colStrength[idx]
        idx += 1
    }

    xLeft := baseX + startIdx - 1
    xRight := baseX + endIdx - 1
    centerX := Round((xLeft + xRight) / 2)

    score := (Abs(segmentWidth - expectedWidth) * 5) - (strength * 3)
    if preferredCenter > 0
        score += Abs(centerX - preferredCenter) * 2

    if !IsObject(bestSegment) || score < bestScore {
        bestSegment := {
            x1: xLeft,
            y1: y1,
            x2: xRight,
            y2: y2,
            width: segmentWidth,
            height: (y2 - y1 + 1),
            pixelCount: strength
        }
        bestScore := score
    }
}

isCerebraPrimaryPinkColor(color) {
    global CEREBRA_PRIMARY_PINK, CEREBRA_PRIMARY_PINK_VARIATION
    return areColorsSimilar(color, CEREBRA_PRIMARY_PINK, CEREBRA_PRIMARY_PINK_VARIATION)
}

isCerebraTrackColor(color) {
    if isCerebraPrimaryPinkColor(color)
        return true

    r := (color >> 16) & 0xFF
    g := (color >> 8) & 0xFF
    b := color & 0xFF

    if r < 150 || b < 110
        return false
    if (r + b) < 300
        return false
    if r <= g + 8
        return false
    if b <= g + 2
        return false
    return true
}

isCerebraMarkerPinkColor(color) {
    if isCerebraPrimaryPinkColor(color)
        return true

    r := (color >> 16) & 0xFF
    g := (color >> 8) & 0xFF
    b := color & 0xFF

    if r < 165 || b < 120
        return false
    if r <= g + 20
        return false
    if b <= g + 5
        return false
    return true
}

isCerebraBrightWhiteColor(color) {
    r := (color >> 16) & 0xFF
    g := (color >> 8) & 0xFF
    b := color & 0xFF

    if r < 220 || g < 185 || b < 220
        return false
    if Abs(r - b) > 36
        return false
    return true
}

isCerebraBoundaryColorA(color) {
    global CEREBRA_BOUNDARY_COLOR_A, CEREBRA_BOUNDARY_COLOR_A_VARIATION
    return areColorsSimilar(color, CEREBRA_BOUNDARY_COLOR_A, CEREBRA_BOUNDARY_COLOR_A_VARIATION) || isCerebraMarkerPinkColor(color)
}

isCerebraBoundaryColorB(color) {
    global CEREBRA_BOUNDARY_COLOR_B, CEREBRA_BOUNDARY_COLOR_B_VARIATION
    return areColorsSimilar(color, CEREBRA_BOUNDARY_COLOR_B, CEREBRA_BOUNDARY_COLOR_B_VARIATION) || isCerebraBrightWhiteColor(color)
}

findCerebraWhiteSidePair(x1, y1, x2, y2, expectedWidth, &leftX, &rightX) {
    global CEREBRA_BAR_WHITE_MIN_COLUMN_HITS, CEREBRA_BAR_WHITE_MIN_PAIR_DISTANCE, CEREBRA_BAR_WHITE_MAX_PAIR_DISTANCE

    width := x2 - x1 + 1
    if width <= 0
        return false

    colHits := []
    Loop width
        colHits.Push(0)

    x := x1
    while x <= x2 {
        idx := x - x1 + 1
        y := y1
        while y <= y2 {
            color := PixelGetColor(x, y, "RGB")
            if hasCerebraBoundaryAdjacentPairAt(x, y, color, x1, y1, x2, y2)
                colHits[idx] := colHits[idx] + 1
            y += 1
        }
        x += 1
    }

    segments := []
    segmentStart := 0
    Loop width {
        idx := A_Index
        isActive := colHits[idx] >= CEREBRA_BAR_WHITE_MIN_COLUMN_HITS
        if isActive {
            if segmentStart = 0
                segmentStart := idx
            continue
        }

        if segmentStart > 0 {
            pushCerebraWhiteSegment(segments, segmentStart, idx - 1, x1, colHits)
            segmentStart := 0
        }
    }

    if segmentStart > 0
        pushCerebraWhiteSegment(segments, segmentStart, width, x1, colHits)

    if segments.Length < 2
        return false

    bestScore := 999999
    bestLeft := false
    bestRight := false

    i := 1
    while i <= segments.Length {
        leftSeg := segments[i]
        j := i + 1
        while j <= segments.Length {
            rightSeg := segments[j]
            pairDistance := rightSeg.centerX - leftSeg.centerX
            if pairDistance >= CEREBRA_BAR_WHITE_MIN_PAIR_DISTANCE && pairDistance <= CEREBRA_BAR_WHITE_MAX_PAIR_DISTANCE {
                score := (Abs(pairDistance - expectedWidth) * 5) - leftSeg.pixelCount - rightSeg.pixelCount
                if !IsObject(bestLeft) || score < bestScore {
                    bestLeft := leftSeg
                    bestRight := rightSeg
                    bestScore := score
                }
            }
            j += 1
        }
        i += 1
    }

    if !IsObject(bestLeft)
        return false

    leftX := bestLeft.centerX
    rightX := bestRight.centerX
    return true
}

pushCerebraWhiteSegment(segments, startIdx, endIdx, baseX, colHits) {
    global CEREBRA_BAR_WHITE_MIN_SEGMENT_WIDTH

    segmentWidth := endIdx - startIdx + 1
    if segmentWidth < CEREBRA_BAR_WHITE_MIN_SEGMENT_WIDTH
        return

    hitSum := 0
    idx := startIdx
    while idx <= endIdx {
        hitSum += colHits[idx]
        idx += 1
    }

    xLeft := baseX + startIdx - 1
    xRight := baseX + endIdx - 1
    segments.Push({
        x1: xLeft,
        x2: xRight,
        centerX: Round((xLeft + xRight) / 2),
        width: segmentWidth,
        pixelCount: hitSum
    })
}

scanCerebraBarBounds(x1, y1, x2, y2, expectedWidth, &bounds) {
    global CEREBRA_BAR_COLORS, CEREBRA_BAR_COLOR_VARIATION, CEREBRA_BAR_MIN_PIXEL_COUNT, CEREBRA_BAR_MIN_RUN_WIDTH, CEREBRA_BAR_MAX_RUN_WIDTH, CEREBRA_BAR_MIN_COLUMN_HITS, CEREBRA_BAR_MIN_HEIGHT

    width := x2 - x1 + 1
    if width <= 0
        return false

    colHits := []
    colMinY := []
    colMaxY := []

    Loop width {
        colHits.Push(0)
        colMinY.Push(y2 + 1)
        colMaxY.Push(y1 - 1)
    }

    x := x1
    while x <= x2 {
        idx := x - x1 + 1
        y := y1
        while y <= y2 {
            color := PixelGetColor(x, y, "RGB")
            if isColorInPalette(color, CEREBRA_BAR_COLORS, CEREBRA_BAR_COLOR_VARIATION) {
                colHits[idx] := colHits[idx] + 1
                if y < colMinY[idx]
                    colMinY[idx] := y
                if y > colMaxY[idx]
                    colMaxY[idx] := y
            }
            y += 1
        }
        x += 1
    }

    bestSegment := false
    bestScore := 999999
    segmentStart := 0

    Loop width {
        idx := A_Index
        isActive := colHits[idx] >= CEREBRA_BAR_MIN_COLUMN_HITS

        if isActive {
            if segmentStart = 0
                segmentStart := idx
            continue
        }

        if segmentStart > 0 {
            evaluateCerebraSegment(segmentStart, idx - 1, x1, colHits, colMinY, colMaxY, expectedWidth, &bestSegment, &bestScore)
            segmentStart := 0
        }
    }

    if segmentStart > 0
        evaluateCerebraSegment(segmentStart, width, x1, colHits, colMinY, colMaxY, expectedWidth, &bestSegment, &bestScore)

    if !IsObject(bestSegment)
        return false
    if bestSegment.pixelCount < CEREBRA_BAR_MIN_PIXEL_COUNT
        return false
    if bestSegment.height < CEREBRA_BAR_MIN_HEIGHT
        return false

    bounds := bestSegment
    return true
}

evaluateCerebraSegment(startIdx, endIdx, baseX, colHits, colMinY, colMaxY, expectedWidth, &bestSegment, &bestScore) {
    global CEREBRA_BAR_MIN_RUN_WIDTH, CEREBRA_BAR_MAX_RUN_WIDTH

    segmentWidth := endIdx - startIdx + 1
    if segmentWidth < CEREBRA_BAR_MIN_RUN_WIDTH || segmentWidth > CEREBRA_BAR_MAX_RUN_WIDTH
        return

    minY := 99999
    maxY := -1
    hitSum := 0
    idx := startIdx
    while idx <= endIdx {
        hitSum += colHits[idx]
        if colMinY[idx] < minY
            minY := colMinY[idx]
        if colMaxY[idx] > maxY
            maxY := colMaxY[idx]
        idx += 1
    }

    if maxY <= minY
        return

    score := (Abs(segmentWidth - expectedWidth) * 4) - hitSum
    if !IsObject(bestSegment) || score < bestScore {
        x1 := baseX + startIdx - 1
        x2 := baseX + endIdx - 1
        bestSegment := {
            x1: x1,
            y1: minY,
            x2: x2,
            y2: maxY,
            width: segmentWidth,
            height: (maxY - minY + 1),
            pixelCount: hitSum
        }
        bestScore := score
    }
}

applyCerebraBarBounds(bounds, &barX) {
    global CONTROL_BAR_WIDTH, CONTROL_BAR_HALF_WIDTH, CEREBRA_LAST_BAR_BOUNDS

    CONTROL_BAR_WIDTH := bounds.width
    CONTROL_BAR_HALF_WIDTH := Round(bounds.width / 2)
    barX := bounds.x1
    CEREBRA_LAST_BAR_BOUNDS := bounds
}

expandCerebraBounds(bounds, expandX, expandY, limitX1, limitY1, limitX2, limitY2) {
    areaX1 := clampValue(bounds.x1 - expandX, limitX1, limitX2)
    areaY1 := clampValue(bounds.y1 - expandY, limitY1, limitY2)
    areaX2 := clampValue(bounds.x2 + expandX, limitX1, limitX2)
    areaY2 := clampValue(bounds.y2 + expandY, limitY1, limitY2)
    return {x1: areaX1, y1: areaY1, x2: areaX2, y2: areaY2}
}

considerCerebraBarRun(runStartX, runWidth, expectedWidth, &bestStart, &bestWidth, &bestScore) {
    global CEREBRA_BAR_MIN_RUN_WIDTH, CEREBRA_BAR_MAX_RUN_WIDTH
    if runWidth < CEREBRA_BAR_MIN_RUN_WIDTH || runWidth > CEREBRA_BAR_MAX_RUN_WIDTH
        return

    score := Abs(runWidth - expectedWidth)
    if bestStart = 0 || score < bestScore {
        bestStart := runStartX
        bestWidth := runWidth
        bestScore := score
    }
}

isColorInPalette(color, palette, tolerance) {
    for _, targetColor in palette {
        if areColorsSimilar(color, targetColor, tolerance)
            return true
    }
    return false
}

areColorsSimilar(colorA, colorB, tolerance) {
    rA := (colorA >> 16) & 0xFF
    gA := (colorA >> 8) & 0xFF
    bA := colorA & 0xFF

    rB := (colorB >> 16) & 0xFF
    gB := (colorB >> 8) & 0xFF
    bB := colorB & 0xFF

    return Abs(rA - rB) <= tolerance && Abs(gA - gB) <= tolerance && Abs(bA - bB) <= tolerance
}

getTargetMiddleX(xArrow) {
    xMiddle := 0

    if GetKeyState("LButton", "P")
        xMiddle := xArrow - RIGHT_ARROW_TO_MIDDLE_OFFSET
    else
        xMiddle := xArrow + LEFT_ARROW_TO_MIDDLE_OFFSET
    ; Make sure the X coordinate is within the catch bar.
    if xMiddle > CATCH_BAR_ARROW_LINE.x2 || xMiddle < CATCH_BAR_ARROW_LINE.x1
        xMiddle := false
    return xMiddle
}

getArrowOffsets() {
    global
    activateRoblox()
    area := CATCH_BAR_TOP_LINE
    if PixelSearch(&xFish, &Y, area.x1, area.y1, area.x2, area.y2, "0x434b5b", 1) {
        xFishMiddle := xFish + 1
        area := CATCH_BAR_ARROW_LINE
        if PixelSearch(&leftArrowX, &Y, area.x1, area.y1, area.x2, area.y2, "0x88898b", 10) {
            LEFT_ARROW_TO_MIDDLE_OFFSET := xFishMiddle - leftArrowX
            RIGHT_ARROW_TO_MIDDLE_OFFSET := Max(1, LEFT_ARROW_TO_MIDDLE_OFFSET - 10)
            CONTROL_BAR_HALF_WIDTH := LEFT_ARROW_TO_MIDDLE_OFFSET + 9
            CONTROL_BAR_WIDTH := CONTROL_BAR_HALF_WIDTH * 2
            return
        }
    }

    if CONTROL_BAR_WIDTH <= 0 {
        LEFT_ARROW_TO_MIDDLE_OFFSET := 15
        RIGHT_ARROW_TO_MIDDLE_OFFSET := 15
        CONTROL_BAR_HALF_WIDTH := 15
        CONTROL_BAR_WIDTH := 30
    }
}


createCatchBarPin() {
    WinGetClientPos &winX0, &winY0, , , "ahk_exe RobloxPlayerBeta.exe"
    x1 := winX0 + CATCH_BAR.x1
    y1 := ROBLOX_Y + 540
    x2 := winX0 + CATCH_BAR.x2
    y2 := ROBLOX_Y + 555
    return Pin(x1, y1, x2, y2, 60000, "b1 flash0 ca000c8")
}

createMiddlePin() {
    WinGetClientPos &winX0, &winY0, , , "ahk_exe RobloxPlayerBeta.exe"
    x1 := winX0 + CATCH_BAR.x1 + ((CATCH_BAR.x2 - CATCH_BAR.x1) / 2)
    y1 := winY0 + CATCH_BAR.y1 - 25
    y2 := winY0 + CATCH_BAR.y2 + 25
    return Pin(x1, y1, x1, y2, 60000, "b1 flash0 cff00ff")
}

createFishPin(xFish) {
    x1 := ROBLOX_X + xFish
    y1 := ROBLOX_Y + 540
    x2 := ROBLOX_X + xFish + 3
    y2 := ROBLOX_Y + 555
    return Pin(x1, y1, x2, y2, 60000, "b1 flash0 c00ffdd")
}

createControlBarPin(xControlBar) {
    x1 := ROBLOX_X + xControlBar
    y1 := ROBLOX_Y + 540
    x2 := ROBLOX_X + xControlBar + CONTROL_BAR_WIDTH
    y2 := ROBLOX_Y + 555
    return Pin(x1, y1, x2, y2, 60000, "b1 flash0 cffffff")
}

;createTargetBarPin() {
;    WinGetClientPos &winX0, &winY0, , , "ahk_exe RobloxPlayerBeta.exe"
;    x1 := winX0 + CATCH_BAR.x1
;    y1 := winY0 + CATCH_BAR.y1
;    x2 := winX0 + CATCH_BAR.x2
;    y2 := winY0 + CATCH_BAR.y2
;    return Pin(x1, y1, x2, y2, 0, "b1 flash0 ca000c8")    
;}
