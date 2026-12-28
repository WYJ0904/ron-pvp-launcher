local function valid(object)
    return object and object:IsValid()
end

local function report(message)
    print("[RoN launcher QA] " .. message .. "\n")
end

local function listLobbyObjects()
    local game = StaticFindObject("/Script/ReadyOrNot.Default__ReadyOrNotFunctionLibrary")
    local classes = { "CoffeeVendingMachine", "BP_CoffeeVendingMachine_C", "W_MissionBuilderMainMenuOverlay_C" }
    report("Lobby snapshot: unlocked=" .. tostring(game:IsSecretPvPUnlocked()) .. ", CMB=" .. tostring(game:IsCMBOperational()))
    for _, class in ipairs(classes) do
        local matches = FindAllOf(class) or {}
        report(class .. " count=" .. #matches)
        for _, object in ipairs(matches) do
            if valid(object) then
                local world = object:GetWorld()
                report(object:GetFullName() .. " world=" .. (valid(world) and world:GetFullName() or "invalid"))
            end
        end
    end
end

local function tryLaunch(attempt)
    local system = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary")
    if not valid(system) or not system:GetProjectSavedDirectory():ToString():find("sandbox-profile", 1, true) then return end
    local menu = FindFirstOf("W_MainMenu_V3_C")
    if valid(menu) and menu:IsActivated() and menu:IsNetworkConnected()
        and menu:EOSLoginComplete() and menu:EOSLoginSuccessful() then
        local list = menu.VB_bigbuttons
        if valid(list) then
            local button = list:GetChildAt(list:GetChildrenCount() - 1)
            if valid(button) and valid(button.MenuText) and button.MenuText:GetText():ToString() == "PVP" then
                local game = StaticFindObject("/Script/ReadyOrNot.Default__ReadyOrNotFunctionLibrary")
                report("Before activation: IsSecretPvPUnlocked = " .. tostring(game:IsSecretPvPUnlocked()))
                report("Sending the native button delegate on the isolated profile")
                button.OnButtonBaseClicked:Broadcast(button)
                ExecuteInGameThreadWithDelay(31000, listLobbyObjects)
                return
            end
        end
    end
    if attempt < 80 then ExecuteInGameThreadWithDelay(500, function() tryLaunch(attempt + 1) end) end
end

ExecuteInGameThreadWithDelay(1000, function() tryLaunch(1) end)
