-- Absolute Accurate Kerfur-O Orange++, runtime half.
--
-- The pak holds the robot itself: orange body, red face, deeper meow, doubled
-- speed, and it cannot be broken. This file adds the few things that only exist
-- on a live robot: the angry expression, faster turning and a metal hit sound.
-- Without it the robot still works, it just loses those three.
--
-- No RegisterHook here. On this UE4SS build, hooking a function that blueprints
-- call can crash the game.
local UEHelpers = require("UEHelpers")

local ROW = "kerfurO_o"
local TABLE = "/Game/main/datatables/list_props.list_props"
local CLASS = "/Game/objects/kerfurOmega_o.kerfurOmega_o_C"
local METAL = "/Game/materials/phys/device.device"
local TURN_RATE = 720.0 -- degrees per second, twice what other Kerfur-Os do
local INTERVAL = 2 -- seconds

local function log(text) print("[AAKO] " .. text .. "\n") end

local function valid(object) return object ~= nil and object:IsValid() end

--- LoadAsset cannot find a mod's assets, because it asks a registry that was
--- cooked with the game. This is the way BPModLoaderMod does it.
local function load(path)
    local object = StaticFindObject(path)
    if valid(object) then return object end
    local helpers = StaticFindObject("/Script/AssetRegistry.Default__AssetRegistryHelpers")
    object = helpers:GetAsset({ ObjectPath = UEHelpers.FindOrAddFName(path) })
    return valid(object) and object or nil
end

local tweaks = {
    ["angry face"] = function(robot)
        if not valid(robot.face) then return end
        local animation = robot.face.face:GetAnimInstance()
        if valid(animation) then animation.angy = 1.0 end
    end,

    ["turn rate"] = function(robot)
        robot.CharacterMovement.RotationRate.Yaw = TURN_RATE
    end,

    ["hit sound"] = function(robot)
        -- The game picks a hit sound by physical material and Kerfur-O's
        -- collision has none, which is why the others are silent when hit.
        local metal = load(METAL)
        for _, shape in ipairs({ robot.hitbox, robot.CapsuleComponent }) do
            local current = valid(shape) and shape.BodyInstance.PhysMaterialOverride
            if current and (not valid(current) or current:GetAddress() ~= metal:GetAddress()) then
                shape:SetPhysMaterialOverride(metal)
            end
        end
    end,
}

local robots, faceless, failed = {}, {}, {}

local function change(robot)
    for name, tweak in pairs(tweaks) do
        local ok, err = pcall(tweak, robot)
        if not ok and not failed[name] then
            failed[name] = true
            log(name .. " could not be set: " .. tostring(err))
        end
    end
end

local function update()
    local alive = {}
    for _, robot in ipairs(robots) do
        if valid(robot) then
            alive[#alive + 1] = robot
            change(robot)
        end
    end
    robots = alive
end

--- The face is an actor of its own that appears a few frames after the robot.
--- Looking for it on every frame until then keeps the friendly face from being
--- seen, update() alone could be up to INTERVAL late.
local function awaitFaces()
    local waiting = {}
    for _, robot in ipairs(faceless) do
        if valid(robot) then
            if valid(robot.face) then change(robot) else waiting[#waiting + 1] = robot end
        end
    end
    faceless = waiting
end

local function welcome(robot)
    robots[#robots + 1] = robot
    faceless[#faceless + 1] = robot
end

local watching, complained = false, false

--- Watch for new robots. This has to wait until the game's prop list holds the
--- robot: that is what keeps its class in memory for the rest of the session.
local function watch()
    if watching then return end
    local props = load(TABLE)
    if not props or props:FindRow(ROW) == nil then
        if not complained then
            complained = true
            log("Kerfur-O orange++ is not in the game's prop list. Install or enable FusionFix, it puts it there.")
        end
        return
    end
    if not load(CLASS) then
        log("AAKO_P.pak is not loaded, reinstall the mod")
        return
    end
    NotifyOnNewObject(CLASS, welcome)
    watching = true
    log("ready")
end

-- The robots of the old map are gone once a new one loads.
RegisterLoadMapPreHook(function() robots, faceless = {}, {} end)

RegisterInitGameStatePostHook(function()
    local ok, err = pcall(watch)
    if not ok then log("startup failed: " .. tostring(err)) end
end)

-- One loop that starts here and never ends, on purpose: the loader keeps the loops
-- of all mods in one list. Starting one later, while another mod's loop spawns a
-- robot, can end the game.
local due = 0
LoopInGameThreadAfterFrames(1, function()
    if #faceless > 0 then awaitFaces() end
    if #robots == 0 or os.clock() < due then return end
    due = os.clock() + INTERVAL
    update()
end)
