local STATE_KEY = 'arc_headlook'
local HEAD_BONE = 31086
local UPDATE_INTERVAL = 150
local LOOK_PRIORITY = 4
-- Fast turn rate | widest yaw limit | widest pitch limit | keep looking while not in FOV
local LOOK_FLAGS = 2 | 16 | 32 | 2048

-- Look left/right, look up/down, attack, aim, melee attacks
local BLOCKED_CONTROLS = { 1, 2, 24, 25, 140, 141, 142, 257 }

local isHolding = false
local isLocked = false
local isRunning = false
local mouseDirection = 1
local yaw, pitch = 0.0, 0.0

local function clamp(value, limit)
    return math.max(-limit, math.min(limit, value))
end

local function applyHeadLook(ped, lookYaw, lookPitch)
    local yawRad, pitchRad = math.rad(lookYaw), math.rad(lookPitch)
    local target = GetOffsetFromEntityInWorldCoords(ped,
        math.sin(yawRad) * math.cos(pitchRad) * 5.0,
        math.cos(yawRad) * math.cos(pitchRad) * 5.0,
        math.sin(pitchRad) * 5.0)

    -- Aim from the head instead of the ped's origin
    local head = GetPedBoneCoords(ped, HEAD_BONE, 0.0, 0.0, 0.0)
    target = target + (head - GetEntityCoords(ped))

    TaskLookAtCoord(ped, target.x, target.y, target.z, 1000, LOOK_FLAGS, LOOK_PRIORITY)
end

local function readInput()
    for i = 1, #BLOCKED_CONTROLS do
        DisableControlAction(0, BLOCKED_CONTROLS[i], true)
    end
    DisableControlAction(0, Config.lockControl, true)

    yaw = clamp(yaw + GetDisabledControlNormal(0, 1) * Config.sensitivity * mouseDirection, Config.maxYaw)
    pitch = clamp(pitch - GetDisabledControlNormal(0, 2) * Config.sensitivity, Config.maxPitch)

    if IsDisabledControlJustPressed(0, Config.lockControl) then
        isLocked = not isLocked
        if Config.lockSound then
            PlaySoundFrontend(-1, 'SELECT', 'HUD_FRONTEND_DEFAULT_SOUNDSET', true)
        end
    end
end

local function runHeadLook()
    local lastUpdate = 0
    local sentYaw, sentPitch

    while isHolding or isLocked do
        local ped = PlayerPedId()

        if IsEntityDead(ped) then
            isHolding, isLocked = false, false
            break
        end

        if isHolding then readInput() end

        local now = GetGameTimer()
        if now - lastUpdate >= UPDATE_INTERVAL then
            lastUpdate = now
            applyHeadLook(ped, yaw, pitch)

            -- Only send data to other players when the direction changed
            if yaw ~= sentYaw or pitch ~= sentPitch then
                sentYaw, sentPitch = yaw, pitch
                LocalPlayer.state:set(STATE_KEY, { yaw = yaw, pitch = pitch }, true)
            end
        end

        -- Mouse input needs every frame, a locked head does not
        Wait(isHolding and 0 or 50)
    end

    TaskClearLookAt(PlayerPedId())
    LocalPlayer.state:set(STATE_KEY, nil, true)
    yaw, pitch = 0.0, 0.0
    isRunning = false
end

RegisterCommand('+arc_headlook', function()
    if isHolding then return end

    -- Pressing the key again releases a locked head. Angles are kept so it can be adjusted and re-locked.
    isHolding = true
    isLocked = false

    -- Left and right look mirrored when the camera is in front of the ped
    mouseDirection = math.abs(GetGameplayCamRelativeHeading()) > 90.0 and -1 or 1

    if not isRunning then
        isRunning = true
        CreateThread(runHeadLook)
    end
end, false)

RegisterCommand('-arc_headlook', function()
    isHolding = false
end, false)

RegisterKeyMapping('+arc_headlook', Config.keyDescription, 'keyboard', Config.key)

-- Apply other players' head direction on this client
local activeLooks = {}

CreateThread(function()
    while true do
        local anyActive = false

        for _, player in ipairs(GetActivePlayers()) do
            if player ~= PlayerId() then
                local serverId = GetPlayerServerId(player)
                local ped = GetPlayerPed(player)
                local look = Player(serverId).state[STATE_KEY]

                if look and DoesEntityExist(ped) then
                    applyHeadLook(ped, look.yaw, look.pitch)
                    activeLooks[serverId] = true
                    anyActive = true
                elseif activeLooks[serverId] then
                    TaskClearLookAt(ped)
                    activeLooks[serverId] = nil
                end
            end
        end

        Wait(anyActive and UPDATE_INTERVAL or 500)
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() or not isRunning then return end
    TaskClearLookAt(PlayerPedId())
    LocalPlayer.state:set(STATE_KEY, nil, true)
end)
