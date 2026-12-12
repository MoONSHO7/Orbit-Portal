local _, addon = ...

-- [ CONSTANTS ] -------------------------------------------------------------------------------------------------------
local FADE_SLIDER_MAX = 100
local FADE_DEFAULT = 20

local math_abs = math.abs
local math_min = math.min
local math_max = math.max
local math_sin = math.sin
local math_cos = math.cos
local math_pi = math.pi
local math_ceil = math.ceil
local HALF_PI = math_pi / 2
local TWO_PI = math_pi * 2

local Layout = {}
addon.PortalLayout = Layout

-- [ HELPERS ] ---------------------------------------------------------------------------------------------------------
function Layout.NormalizeMaxVisible(maxVisible, totalItems)
    if maxVisible % 2 == 0 then
        maxVisible = maxVisible - 1
    end
    return math_max(3, math_min(maxVisible, totalItems or maxVisible))
end

local function Reaches(low, high, angle)
    return angle + math_ceil((low - angle) / TWO_PI) * TWO_PI <= high
end

-- The sine's extremes over [low, high], so the frame holds the whole arc and not only its icons.
local function SinRange(low, high)
    local a, b = math_sin(low), math_sin(high)
    return Reaches(low, high, -HALF_PI) and -1 or math_min(a, b), Reaches(low, high, HALF_PI) and 1 or math_max(a, b)
end

local function Arc(maxVisible, iconSize, spacing, compactness, turn)
    local sweep = compactness * TWO_PI * (maxVisible - 1) / maxVisible
    local first = turn - sweep / 2
    return (maxVisible - 1) * (iconSize + spacing) / sweep, first, first + sweep
end

function Layout.CalculatePosition(displayIndex, maxVisible, iconSize, spacing, compactness, turn)
    if compactness <= 0.001 or maxVisible < 2 then
        return displayIndex * (iconSize + spacing) + iconSize / 2, 0
    end
    local radius, first, last = Arc(maxVisible, iconSize, spacing, compactness, turn)
    local theta = first + displayIndex / (maxVisible - 1) * (last - first)
    local axialLow = SinRange(first, last)
    local perpLow = SinRange(first + HALF_PI, last + HALF_PI)
    return radius * (math_sin(theta) - axialLow) + iconSize / 2, radius * (math_cos(theta) - perpLow)
end

function Layout.CalculatePerpExtent(maxVisible, iconSize, spacing, compactness, turn)
    if compactness <= 0.001 or maxVisible < 2 then
        return 0
    end
    local radius, first, last = Arc(maxVisible, iconSize, spacing, compactness, turn)
    local low, high = SinRange(first + HALF_PI, last + HALF_PI)
    return radius * (high - low)
end

function Layout.CalculateAxialExtent(maxVisible, iconSize, spacing, compactness, turn)
    if compactness <= 0.001 or maxVisible < 2 then
        return (maxVisible - 1) * (iconSize + spacing) + iconSize
    end
    local radius, first, last = Arc(maxVisible, iconSize, spacing, compactness, turn)
    local low, high = SinRange(first, last)
    return radius * (high - low) + iconSize
end

function Layout.ResolveFadeAmount(fadeAmount)
    if fadeAmount == true then
        return FADE_DEFAULT
    end
    if not fadeAmount then
        return 0
    end
    return fadeAmount
end

function Layout.FadeAlphaForIndex(iconIndex, maxVisible, fadeAmount)
    if not fadeAmount or fadeAmount <= 0 then
        return 1
    end
    local visualCenterIndex = (maxVisible + 1) / 2
    local distFromVisualCenter = math_abs((iconIndex + 1) - visualCenterIndex)
    return math_max(0, 1 - distFromVisualCenter * (fadeAmount / FADE_SLIDER_MAX))
end
