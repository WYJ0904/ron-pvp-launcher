local launcherMenu = {}

local menuClass = "/Game/Blueprints/Widgets/Menus/W_MainMenu_V3.W_MainMenu_V3_C"
local clickEvent = "CloseAccordions"
local widgetLibrary = "/Script/UMG.Default__WidgetBlueprintLibrary"

local function valid(object)
    return object and object:IsValid()
end

local function sameObject(first, second)
    return valid(first) and valid(second) and first:GetAddress() == second:GetAddress()
end

local function log(message)
    print("[RoN PVP Launcher] " .. message .. "\n")
end

function launcherMenu.start(openPvp)
    assert(type(openPvp) == "function", "A PvP opening callback is required")

    local menus = {}
    local pending = {}
    local hooked = false
    local scheduleInjection

    local function hookMenu()
        if hooked then return end
        RegisterHook(menuClass .. ":" .. clickEvent, function(context, clickedButton)
            local menu = context:get()
            if not valid(menu) then return end
            local record = menus[menu:GetAddress()]
            if not record or not sameObject(clickedButton:get(), record.button) or record.opening then return end

            record.opening = true
            ExecuteInGameThreadWithDelay(1, function()
                local ok, err = pcall(function()
                    if valid(menu) and valid(record.button) then openPvp(menu) end
                end)
                record.opening = false
                if not ok then log("Could not open PvP: " .. tostring(err)) end
            end)
        end)
        RegisterHook(menuClass .. ":BP_OnActivated", function(context)
            scheduleInjection(context:get())
        end)
        hooked = true
    end

    local function inject(menu)
        hookMenu()
        local address = menu:GetAddress()
        local current = menus[address]
        local multiplayer = menu.MultiPlayerButton
        local container = menu.VB_bigbuttons
        local player = menu:GetOwningPlayer()
        if not (valid(multiplayer) and valid(container) and valid(player)) then return false end
        if not sameObject(multiplayer:GetParent(), container) then return false end

        if current and valid(current.button) and sameObject(current.button:GetParent(), container) then
            current.button.MenuText:SetText(FText("PVP"))
            return true
        end

        local sourceSlot = multiplayer.Slot
        local library = StaticFindObject(widgetLibrary)
        if not (valid(sourceSlot) and valid(library)) then return false end

        local button = library:Create(menu, multiplayer:GetClass(), player)
        if not valid(button) then error("The native menu button could not be created", 0) end

        local ok, err = pcall(function()
            if valid(multiplayer.Style) then button:SetStyle(multiplayer.Style) end
            button.FontStyleDefault = multiplayer.FontStyleDefault
            button.FontStyleHovered = multiplayer.FontStyleHovered
            button:SetIsFocusable(true)

            -- The existing Multiplayer and Mission Editor accordion rows keep their slots.
            local slot = container:AddChildToVerticalBox(button)
            if not valid(slot) then error("The native menu panel rejected the new button", 0) end
            slot:SetPadding(sourceSlot.Padding)
            slot:SetSize(sourceSlot.Size)
            slot:SetHorizontalAlignment(sourceSlot.HorizontalAlignment)
            slot:SetVerticalAlignment(sourceSlot.VerticalAlignment)

            button.MenuText:SetText(FText("PVP"))
            button.OnButtonBaseClicked:Add(menu, clickEvent)
            for oldAddress, record in pairs(menus) do
                if not valid(record.button) then menus[oldAddress] = nil end
            end
            menus[address] = { button = button, opening = false }
        end)
        if not ok then
            if sameObject(button:GetParent(), container) then container:RemoveChild(button) end
            error(err, 0)
        end
        log("Native PVP button added")
        return true
    end

    scheduleInjection = function(menu)
        if not valid(menu) or menu:GetFName():ToString():match("^Default__") then return end
        local address = menu:GetAddress()
        if pending[address] then return end
        pending[address] = true

        local function tryInjection(attempt)
            if not valid(menu) then
                pending[address] = nil
                menus[address] = nil
                return
            end
            local ok, result = pcall(inject, menu)
            if ok and result then
                pending[address] = nil
            elseif ok and attempt < 12 then
                ExecuteInGameThreadWithDelay(125, function() tryInjection(attempt + 1) end)
            else
                pending[address] = nil
                log("Could not add PVP button: " .. tostring(ok and "menu widget was not ready" or result))
            end
        end

        ExecuteInGameThreadWithDelay(1, function() tryInjection(1) end)
    end

    NotifyOnNewObject(menuClass, scheduleInjection)
    ExecuteInGameThreadWithDelay(1, function()
        for _, menu in ipairs(FindAllOf("W_MainMenu_V3_C") or {}) do
            scheduleInjection(menu)
        end
    end)
end

return launcherMenu
