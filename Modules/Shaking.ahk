#Requires AutoHotkey v2.0

UI_CATCH_BAR_PIXEL := {x: 399, y: 505, colour: "0x434b5b"}
CEREBRA_CATCH_BAR_SEARCH := {x1: 248, y1: 500, x2: 568, y2: 560}
CEREBRA_CATCH_BAR_COLORS := ["0xff16a7", "0xff2dbd", "0xff54ca", "0xff7ed8", "0xf8a6e4", "0xff4ec7", "0xff9ce6"]
CEREBRA_CATCH_BAR_COLOR_VARIATION := 68
CEREBRA_SHAKE_NO_IMAGE_FRAMES := 18
CEREBRA_SHAKE_FALLBACK_CLICK_INTERVAL := 6
CEREBRA_FORCE_ADVANCE_NO_IMAGE_FRAMES := 8
CEREBRA_FORCE_ADVANCE_MAX_FRAMES := 14
FAST_LURE_SKIP_THRESHOLD := 100
FAST_LURE_FORCE_ADVANCE_FRAMES := 4
FAST_LURE_NO_IMAGE_ADVANCE_FRAMES := 2

SHAKE_AREA := {x1: 20, y1: 40, x2: 780, y2: 580}

SHAKE_IMAGE := 'Assets\Shake.png'

MAX_SHAKES := 50


autoShake() {
    updateStatus("Shaking.")

    activateRoblox()

    shakePin := createShakeAreaPin()
    cerebraMode := isCerebraRodSelected()
    fastLureMode := isFastLureSpeedRod()

    ; High-lure rods (including Cerebra) frequently skip visible shake almost instantly.
    ; Short-circuit here to avoid getting stuck in heavy shake detection loops.
    if fastLureMode || cerebraMode {
        updateStatus("Shaking: fast skip")
        Loop 2 {
            if ImageSearch(&X, &Y, SHAKE_AREA.x1, SHAKE_AREA.y1, SHAKE_AREA.x2, SHAKE_AREA.y2, "*40 *TransFF0000 " SHAKE_IMAGE)
                SendEvent "{Click, " X ", " Y "}"
            Sleep 20
        }
        Sleep 160
        shakePin.Destroy()
        updateStatus("")
        return true
    }

    lastShake := {x: 0, y: 0}
    success := false
    shakeClicks := 0
    noShakeFrames := 0

    Loop MAX_SHAKES {

        updateStatus("Shaking: " A_Index "/" MAX_SHAKES)

        activateRoblox()

        if ImageSearch(&X, &Y, SHAKE_AREA.x1, SHAKE_AREA.y1, SHAKE_AREA.x2, SHAKE_AREA.y2, "*40 *TransFF0000 " SHAKE_IMAGE) {
            ;if X != lastShake.x && Y != lastShake.y {
                SendEvent "{Click, " X ", " Y "}"
                lastShake := {x: X, y: Y}
                shakeClicks += 1
                noShakeFrames := 0
                MouseMove SHAKE_AREA.x2, SHAKE_AREA.y2
                loop 5 {
                    if !ImageSearch(&X, &Y, SHAKE_AREA.x1, SHAKE_AREA.y1, SHAKE_AREA.x2, SHAKE_AREA.y2, "*40 *TransFF0000 " SHAKE_IMAGE)
                        break
                    Sleep 10
                }
            ;}
        } else if cerebraMode || fastLureMode {
            noShakeFrames += 1
            if cerebraMode && Mod(noShakeFrames, CEREBRA_SHAKE_FALLBACK_CLICK_INTERVAL) = 0 {
                fallbackX := Round((SHAKE_AREA.x1 + SHAKE_AREA.x2) / 2)
                fallbackY := Round((SHAKE_AREA.y1 + SHAKE_AREA.y2) / 2)
                SendEvent "{Click, " fallbackX ", " fallbackY "}"
            }
        }
        Sleep 10

        if isCatchBarDisplayed() {
            updateStatus("")
            success := true
            break
        }
        if fastLureMode {
            ; Rods with >=100% lure speed usually skip shake almost immediately.
            if noShakeFrames >= FAST_LURE_NO_IMAGE_ADVANCE_FRAMES || A_Index >= FAST_LURE_FORCE_ADVANCE_FRAMES {
                updateStatus("")
                success := true
                break
            }
        }
        if cerebraMode {
            if isCerebraCatchBarDisplayedByColor() {
                updateStatus("")
                success := true
                break
            }
            ; Failsafe: avoid getting stuck at 1/50 when image matching misses Cerebra UI state.
            if noShakeFrames >= CEREBRA_FORCE_ADVANCE_NO_IMAGE_FRAMES || A_Index >= CEREBRA_FORCE_ADVANCE_MAX_FRAMES {
                updateStatus("")
                success := true
                break
            }
        }
        if cerebraMode && noShakeFrames >= CEREBRA_SHAKE_NO_IMAGE_FRAMES {
            if shakeClicks > 0 || isCerebraCatchBarDisplayedByColor() {
                updateStatus("")
                success := true
                break
            }
            noShakeFrames := 0
        }

    }
    
    shakePin.Destroy()

    updateStatus("")
    return success

}

isFastLureSpeedRod() {
    global FAST_LURE_SKIP_THRESHOLD
    lure := getSelectedLureSpeedPercent()
    return lure >= FAST_LURE_SKIP_THRESHOLD
}

getSelectedLureSpeedPercent() {
    stats := getSelectedRodStats()
    if !IsObject(stats)
        return 0
    if !stats.HasOwnProp("lure")
        return 0

    lureRaw := stats.lure
    try return Number(lureRaw)

    text := Trim("" lureRaw)
    if RegExMatch(text, "([+\-]?\d+(?:\.\d+)?)", &match)
        return Number(match[1])
    return 0
}

isCatchBarDisplayed() {
    global CATCH_BAR, CATCH_BAR_TOP_LINE
    pixel := UI_CATCH_BAR_PIXEL
    activateRoblox()
    if PixelSearch(&X, &Y, pixel.x, pixel.y, pixel.x, pixel.y, pixel.colour, 2)
        return true
    if isCerebraRodSelected() {
        if isCerebraCatchBarDisplayedByColor()
            return true
        if findFishIndicatorX(CATCH_BAR_TOP_LINE, &fishX)
            return true
    }
    return false
}

isCerebraCatchBarDisplayedByColor() {
    global CATCH_BAR, CONTROL_BAR_WIDTH, CEREBRA_DEFAULT_BAR_WIDTH, CEREBRA_CATCH_BAR_SEARCH

    if hasCerebraPrimaryPinkRun(&primaryRun) && primaryRun >= 180
        return true

    if detectCerebraTrackBounds(CEREBRA_CATCH_BAR_SEARCH, &trackBounds)
        return true
    expectedWidth := CONTROL_BAR_WIDTH > 40 ? CONTROL_BAR_WIDTH : CEREBRA_DEFAULT_BAR_WIDTH
    if scanCerebraBarFromPinkAndWhite(CEREBRA_CATCH_BAR_SEARCH, expectedWidth, &barBounds)
        return true
    if isCerebraCatchBarDisplayedByGeometry()
        return true

    samplePoints := [
        {x: 248, y: 533}, ; left boundary
        {x: 568, y: 533}, ; right boundary
        {x: 406, y: 527}, ; strip top
        {x: 406, y: 539}, ; strip mid
        {x: 330, y: 533}, ; control bar zone left
        {x: 486, y: 533}  ; control bar zone right
    ]

    leftRibbon := isCerebraPinkPixel(samplePoints[1].x, samplePoints[1].y)
    rightRibbon := isCerebraPinkPixel(samplePoints[2].x, samplePoints[2].y)
    stripTop := isCerebraPinkPixel(samplePoints[3].x, samplePoints[3].y)
    stripMid := isCerebraPinkPixel(samplePoints[4].x, samplePoints[4].y)
    controlLeft := isCerebraPinkPixel(samplePoints[5].x, samplePoints[5].y)
    controlRight := isCerebraPinkPixel(samplePoints[6].x, samplePoints[6].y)

    if leftRibbon && rightRibbon && (stripTop || stripMid)
        return true
    if (stripTop || stripMid) && (controlLeft || controlRight) && (leftRibbon || rightRibbon)
        return true

    pinkCount := 0
    y := CEREBRA_CATCH_BAR_SEARCH.y1
    while y <= CEREBRA_CATCH_BAR_SEARCH.y2 {
        x := CEREBRA_CATCH_BAR_SEARCH.x1
        while x <= CEREBRA_CATCH_BAR_SEARCH.x2 {
            if isCerebraPinkPixel(x, y)
                pinkCount += 1
            x += 18
        }
        y += 4
    }
    return pinkCount >= 12
}

hasCerebraPrimaryPinkRun(&bestRun) {
    global CEREBRA_CATCH_BAR_SEARCH

    bestRun := 0
    y := CEREBRA_CATCH_BAR_SEARCH.y1
    while y <= CEREBRA_CATCH_BAR_SEARCH.y2 {
        run := 0
        x := CEREBRA_CATCH_BAR_SEARCH.x1
        while x <= CEREBRA_CATCH_BAR_SEARCH.x2 {
            color := PixelGetColor(x, y, "RGB")
            if isCerebraPrimaryPinkColor(color) || isCerebraPinkPixel(x, y) {
                run += 1
                if run > bestRun
                    bestRun := run
            } else {
                run := 0
            }
            x += 1
        }
        y += 2
    }
    return bestRun > 0
}

isCerebraPinkPixel(x, y) {
    global CEREBRA_CATCH_BAR_COLORS, CEREBRA_CATCH_BAR_COLOR_VARIATION

    color := PixelGetColor(x, y, "RGB")
    for _, target in CEREBRA_CATCH_BAR_COLORS {
        if areColorsSimilar(color, target, CEREBRA_CATCH_BAR_COLOR_VARIATION)
            return true
    }
    return false
}

isCerebraCatchBarDisplayedByGeometry() {
    global CEREBRA_CATCH_BAR_SEARCH

    bestRun := 0
    y := CEREBRA_CATCH_BAR_SEARCH.y1
    while y <= CEREBRA_CATCH_BAR_SEARCH.y2 {
        run := 0
        x := CEREBRA_CATCH_BAR_SEARCH.x1
        while x <= CEREBRA_CATCH_BAR_SEARCH.x2 {
            color := PixelGetColor(x, y, "RGB")
            if isCerebraTrackColor(color) || isCerebraPinkPixel(x, y) {
                run += 1
                if run > bestRun
                    bestRun := run
            } else {
                run := 0
            }
            x += 1
        }
        y += 2
    }

    if bestRun < 160
        return false

    markerY1 := Max(0, CEREBRA_CATCH_BAR_SEARCH.y1 - 120)
    markerY2 := Max(markerY1, CEREBRA_CATCH_BAR_SEARCH.y1 - 10)
    if findCerebraFishMarkerX(CEREBRA_CATCH_BAR_SEARCH.x1, markerY1, CEREBRA_CATCH_BAR_SEARCH.x2, markerY2, &markerX)
        return true

    return bestRun >= 240
}

createShakeAreaPin() {
    WinGetClientPos &winX0, &winY0, , , "ahk_exe RobloxPlayerBeta.exe"
    x1 := winX0 + SHAKE_AREA.x1
    y1 := winY0 + SHAKE_AREA.y1
    x2 := winX0 + SHAKE_AREA.x2
    y2 := winY0 + SHAKE_AREA.y2
    return Pin(x1, y1, x2, y2, 60000, "b1 flash0 c3cff00")
}
