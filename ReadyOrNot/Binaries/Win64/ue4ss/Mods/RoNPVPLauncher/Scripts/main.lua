local menuInjection = require("ron-pvp-menu")
local ue = require("UEHelpers")

local gameLibraryPath = "/Script/ReadyOrNot.Default__ReadyOrNotFunctionLibrary"
local gameplayStaticsPath = "/Script/Engine.Default__GameplayStatics"
local coffeeClassPath = "/Script/ReadyOrNot.CoffeeVendingMachine"
local modifiersPath = "/Game/Blueprints/Widgets/MissionBuilder/W_MissionBuilderModifiersScreen.W_MissionBuilderModifiersScreen_C"
local headerNavEvent = "BndEvt__W_MissionBuilderScreen_MissionBBuilderPageWrapper_K2Node_ComponentBoundEvent_1_OnNavOptionSelected__DelegateSignature"
local coffeeRecipe = { "Select_Macchiato", "Select_Lungo", "Select_Cortado" }
local editorMultiplayer = "BndEvt__W_MainMenu_V3_MB_MultiplayerButton_K2Node_ComponentBoundEvent_26_CommonButtonBaseClicked__DelegateSignature"
local launch
local modifierHookRegistered = false

local function valid(object)
    return object and object:IsValid()
end

local function sameObject(first, second)
    return valid(first) and valid(second) and first:GetAddress() == second:GetAddress()
end

local function log(message)
    print("[RoN PVP Launcher] " .. message .. "\n")
end

local function navigateToMission(screen, request)
    if launch ~= request or not valid(screen) or not screen:IsActivated() then return end
    local advanced = screen.AdvancedCategoryTab
    local switcher = screen.MissionBuilderSwitcher
    local header = screen.MissionBBuilderPageWrapper
    if not (valid(advanced) and valid(switcher) and valid(header)) then return end

    local tab = FName("advanced")
    screen:ShowPVPUnlockedVisual(true)
    header:SetHeaderNavSelection(tab)
    if not sameObject(switcher:GetActiveWidget(), advanced) then
        screen[headerNavEvent](screen, tab)
    end
    advanced:OnCategoryClicked(4)
    launch = nil
    log("Opened the original Advanced / Mission settings")
end

local function queueNavigation(screen, request)
    if not request or not request.editorWorldAddress or not valid(screen) then return end
    local player = screen:GetOwningPlayer()
    if not valid(player) then return end
    local world = player:GetWorld()
    if not valid(world) or world:GetAddress() ~= request.editorWorldAddress then return end
    ExecuteInGameThreadWithDelay(100, function()
        local ok, err = pcall(navigateToMission, screen, request)
        if not ok then log("Could not select the Mission settings: " .. tostring(err)) end
    end)
end

local function registerModifiersHook()
    if modifierHookRegistered then return end
    local path = modifiersPath .. ":BP_OnActivated"
    if not StaticFindObject(path):IsValid() then return end
    RegisterHook(path, function(context)
        queueNavigation(context:get(), launch)
    end)
    modifierHookRegistered = true
end

local function unlockInLobby(request)
    local game = StaticFindObject(gameLibraryPath)
    local gameplay = StaticFindObject(gameplayStaticsPath)
    local instance = ue.GetGameInstance()
    if not (valid(gameplay) and valid(instance)) then return false, "waiting for the game instance" end
    local player = gameplay:GetPlayerController(instance, 0)
    if not (valid(game) and valid(gameplay) and valid(player) and player:IsLocalPlayerController()) then
        return false, "waiting for the local player controller"
    end
    local world = player:GetWorld()
    if not valid(world) or world:GetAddress() == request.frontEndWorldAddress then
        return false, "waiting for the Mission Editor lobby to load"
    end
    local state = gameplay:GetGameState(player)
    if not valid(state) or not game:IsCMBOperational() or state.bCMBMultiplayerOperational ~= true then
        return false, "waiting for the friends-only Mission Editor to initialize"
    end

    if not game:IsSecretPvPUnlocked() then
        local pawn = player.Pawn
        if not valid(pawn) then return false, "waiting for the host character" end
        local coffeeClass = StaticFindObject(coffeeClassPath)
        local machine = gameplay:GetActorOfClass(player, coffeeClass)
        if not valid(machine) then return false, "waiting for the official HQ coffee machine" end

        local drinks = {}
        for _, name in ipairs(coffeeRecipe) do
            local drink = machine[name]
            if not valid(drink) then return false, "waiting for the coffee selection " .. name end
            drinks[#drinks + 1] = drink
        end
        for _, drink in ipairs(drinks) do
            machine:OnBeverageConsumed(pawn, drink)
        end
        if not game:IsSecretPvPUnlocked() then
            error("The original coffee callbacks did not unlock PvP", 0)
        end
        log("Original coffee sequence unlocked PvP")
    end
    request.editorWorldAddress = world:GetAddress()
    registerModifiersHook()
    for _, screen in ipairs(FindAllOf("W_MissionBuilderModifiersScreen_C") or {}) do
        queueNavigation(screen, request)
    end
    log("Official friends-only Mission Editor ready; PvP is unlocked")
    return true
end

local function waitForLobby(request)
    if launch ~= request then return end
    local ok, ready, stage = pcall(unlockInLobby, request)
    if ok and ready then return end
    if not ok or os.time() >= request.deadline then
        launch = nil
        log(ok and ("The official lobby did not become ready (" .. stage .. ")") or tostring(ready))
        return
    end
    if stage ~= request.stage then
        request.stage = stage
        log(stage)
    end
    ExecuteInGameThreadWithDelay(250, function() waitForLobby(request) end)
end

local function openPvp(menu)
    local multiplayer = menu.MB_MultiplayerButton
    if not valid(multiplayer) or not menu:IsNetworkConnected() or not multiplayer:GetIsEnabled() then
        log("The game's Mission Editor multiplayer entry is unavailable")
        return
    end

    local world = menu:GetWorld()
    if not valid(world) then return end
    local request = { frontEndWorldAddress = world:GetAddress(), deadline = os.time() + 80 }
    launch = request
    registerModifiersHook()
    menu[editorMultiplayer](menu, multiplayer)
    log("Requested the original Mission Editor multiplayer entry")
    ExecuteInGameThreadWithDelay(250, function() waitForLobby(request) end)
end

NotifyOnNewObject(modifiersPath, registerModifiersHook)
menuInjection.start(openPvp)
