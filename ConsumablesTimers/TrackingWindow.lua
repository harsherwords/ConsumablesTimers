local _, addon = ...

local window, scroll, list, emptyText, input, feedback
local trackedHeading, activeHeading, activeEmptyText
local seenHeading, seenEmptyText
local inputCategory
local profileCheck, resetProfiles, profileChoice, profileCaption
local editingSpec, displayedProfile
local defaultWarnings = {}
local defaultInstanceOptions = {}
local pendingCategories = {}
local rows = {}
local categoryHeadings = {}
local trackedRowTops = {}
local rowHeight = 30

local function CreateCategoryDropdown(parent, onChange)
    local dropdown = CreateFrame("DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
    dropdown:SetSize(128, 24)
    dropdown.categoryID = "personal"
    dropdown:SetupMenu(function(owner, root)
        for _, category in ipairs(addon.categories) do
            root:CreateRadio(category.name, function(value) return owner.categoryID == value end, onChange, category.id)
        end
    end)
    return dropdown
end

local function RevealTrackedSpell(id)
    local rowTop = trackedRowTops[id]
    if not rowTop then
        return
    end
    local visibleTop = scroll:GetVerticalScroll()
    local visibleHeight = scroll:GetHeight()
    if rowTop < visibleTop then
        scroll:SetVerticalScroll(rowTop)
    elseif rowTop + rowHeight > visibleTop + visibleHeight then
        scroll:SetVerticalScroll(rowTop + rowHeight - visibleHeight)
    end
end

local function ToggleMissingWarning(check)
    local key = check.warningKey
    addon.SetMissingWarning(key, check:GetChecked(), editingSpec)
    check:SetChecked(addon.ShouldWarnMissing(key, editingSpec))
end

local function ToggleInstanceOnly(check, key)
    addon.SetInstanceOnly(key, check:GetChecked(), editingSpec)
    check:SetChecked(addon.IsInstanceOnly(key, editingSpec))
end

local function CreateRow()
    local row = CreateFrame("Frame", nil, list)
    row:SetHeight(rowHeight)
    row.background = row:CreateTexture(nil, "BACKGROUND")
    row.background:SetAllPoints()

    row.icon = row:CreateTexture(nil, "ARTWORK")
    row.icon:SetPoint("LEFT", 4, 0)
    row.icon:SetSize(22, 22)
    row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

    row.remove = addon.CreateOptionsButton(row, "X", 28)
    row.remove:SetPoint("RIGHT", -4, 0)
    row.remove:SetScript("OnClick", function()
        addon.ConfirmRemoveSpell(row.spellID, editingSpec, function(message) feedback:SetText(message) end)
    end)

    row.add = CreateFrame("Button", nil, row)
    row.add:SetPoint("CENTER", row.remove, "CENTER")
    row.add:SetSize(24, 24)
    row.add:SetNormalTexture("Interface\\RaidFrame\\ReadyCheck-Ready")
    row.add:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    row.add:SetScript("OnClick", function()
        local id = row.spellID
        local changed, message = addon.SetTrackedSpell(id, true, row.category.categoryID, editingSpec)
        if changed then
            pendingCategories[id] = nil
            RevealTrackedSpell(id)
        end
        feedback:SetText(message)
    end)

    row.locations = CreateFrame("DropdownButton", nil, row, "WowStyle1DropdownTemplate")
    row.locations:SetSize(132, 24)
    row.locations:SetPoint("RIGHT", row.remove, "LEFT", -8, 0)
    row.locations:SetDefaultText("Everywhere")
    row.locations:SetSelectionText(function(selections)
        if #selections > 1 then
            return ("%d locations"):format(#selections)
        end
        return selections[1] and MenuUtil.GetElementText(selections[1]) or "Everywhere"
    end)
    row.locations:SetupMenu(function(_, root)
        local function IsSelected(location)
            return addon.IsSpellLocationSelected(row.spellID, location, editingSpec)
        end
        local function SelectLocation(location)
            addon.SetSpellLocation(row.spellID, location, editingSpec)
        end
        root:CreateTitle("Show In")
        root:CreateRadio("Everywhere", IsSelected, SelectLocation, "everywhere")
        root:CreateRadio("Any Instance", IsSelected, SelectLocation, "instances")
        root:CreateDivider()
        for _, location in ipairs(addon.trackingLocations) do
            root:CreateCheckbox(location.name, IsSelected, SelectLocation, location.id)
        end
    end)

    row.warn = addon.CreateOptionsCheckbox(row, "Warn Missing")
    row.warn:SetPoint("RIGHT", row.locations, "LEFT", -100, 0)
    row.warn:SetScript("OnClick", ToggleMissingWarning)

    row.category = CreateCategoryDropdown(row, function(category)
        if addon.IsCombat() then
            return
        end
        local id = row.spellID
        if addon.GetTrackingProfile(editingSpec).spells[id] then
            addon.SetSpellCategory(id, category, editingSpec)
        else
            pendingCategories[id] = category
            row.category.categoryID = category
        end
    end)
    row.category:SetPoint("RIGHT", row.warn, "LEFT", -8, 0)
    row.idText = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    row.idText:SetPoint("RIGHT", row.category, "LEFT", -10, 0)
    row.idText:SetWidth(68)
    row.idText:SetJustifyH("RIGHT")

    row.nameText = row:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    row.nameText:SetPoint("LEFT", row.icon, "RIGHT", 8, 0)
    row.nameText:SetPoint("RIGHT", row.idText, "LEFT", -12, 0)
    row.nameText:SetJustifyH("LEFT")
    row.nameText:SetWordWrap(false)
    return row
end

local function ShowSpellRow(index, top, id, candidate)
    local row = rows[index] or CreateRow()
    rows[index] = row
    local category = candidate and pendingCategories[id] or addon.GetSpellCategory(id, editingSpec)
    if row.spellID ~= id then
        row.category:CloseMenu()
        row.locations:CloseMenu()
    end
    row.spellID = id
    if row.category.categoryID ~= category then
        row.category.categoryID = category
        row.category:GenerateMenu()
    end
    row:ClearAllPoints()
    row:SetPoint("TOPLEFT", 0, -top)
    row:SetPoint("TOPRIGHT", 0, -top)
    row.background:SetColorTexture(0.15, 0.18, 0.22, index % 2 == 0 and 0.45 or 0.20)

    local alpha = candidate and 0.55 or 1
    row.icon:SetTexture(candidate and candidate.icon or addon.GetSpellIcon(id))
    row.icon:SetAlpha(alpha)
    row.nameText:SetText(candidate and candidate.name or C_Spell.GetSpellName(id) or "Unknown spell")
    row.nameText:SetAlpha(alpha)
    row.idText:SetText(tostring(id))
    row.idText:SetAlpha(alpha)
    row.add:SetShown(candidate ~= nil)
    row.remove:SetShown(candidate == nil)
    row.warn.warningKey = id
    row.warn:SetChecked(addon.ShouldWarnMissing(id, editingSpec))
    row.warn:SetShown(candidate == nil)
    row.locations:SetShown(candidate == nil)
    if not candidate then
        row.locations:SignalUpdate()
    end
    row:Show()
end

local function CloseRowMenus()
    for _, row in ipairs(rows) do
        row.category:CloseMenu()
        row.locations:CloseMenu()
    end
end

local function RefreshProfileSelection()
    local perSpec = addon.db.perSpecTracking
    profileCheck:SetChecked(perSpec)
    resetProfiles:SetEnabled(next(addon.db.trackingProfiles) ~= nil)
    if perSpec then
        editingSpec = editingSpec or addon.GetActiveSpec()
        local secondary = addon.HasSecondarySpec()
        if editingSpec == 2 and not secondary then
            editingSpec = 1
        end
        profileCaption:SetText("Editing")
        profileCaption:ClearAllPoints()
        profileCaption:SetPoint("RIGHT", profileChoice, "LEFT", -8, 0)
        profileChoice:SetShown(true)
        local activeSpec = addon.GetActiveSpec()
        if profileChoice.hasSecondary ~= secondary or profileChoice.activeSpec ~= activeSpec then
            profileChoice.hasSecondary, profileChoice.activeSpec = secondary, activeSpec
            profileChoice:GenerateMenu()
        else
            profileChoice:SignalUpdate()
        end
    else
        editingSpec = nil
        profileChoice:CloseMenu()
        profileChoice:Hide()
        profileCaption:SetText("Shared tracking profile")
        profileCaption:ClearAllPoints()
        profileCaption:SetPoint("TOPRIGHT", profileChoice:GetParent(), "TOPRIGHT", -12, -35)
    end

    local profile = addon.GetTrackingProfile(editingSpec)
    if displayedProfile ~= profile then
        displayedProfile = profile
        CloseRowMenus()
        pendingCategories = {}
        scroll:SetVerticalScroll(0)
        feedback:SetText("")
    end
    return profile
end

function addon.RefreshTrackingWindow()
    if not window or not window:IsVisible() or addon.IsCombat() then
        return
    end
    local profile = RefreshProfileSelection()
    for key, check in pairs(defaultWarnings) do
        check:SetChecked(addon.ShouldWarnMissing(key, editingSpec))
        check:SetShown(key ~= "imbue" or addon.HasWeaponImbueTracker())
    end
    for key, check in pairs(defaultInstanceOptions) do
        check:SetChecked(addon.IsInstanceOnly(key, editingSpec))
    end
    local ids = addon.GetTrackedSpellIDs(editingSpec)
    trackedHeading:SetText(("Tracked buffs (%d)"):format(#ids))
    emptyText:SetShown(#ids == 0)
    local grouped = {}
    for _, category in ipairs(addon.categories) do
        grouped[category.id] = {}
    end
    for _, id in ipairs(ids) do
        local group = grouped[addon.GetSpellCategory(id, editingSpec)]
        group[#group + 1] = id
    end
    trackedRowTops = {}
    local top, rowIndex = 25, 0
    for _, category in ipairs(addon.categories) do
        local group = grouped[category.id]
        local heading = categoryHeadings[category.id]
        heading:SetShown(#group > 0)
        if #group > 0 then
            heading:ClearAllPoints()
            heading:SetPoint("TOPLEFT", 7, -top)
            top = top + 21
            for _, id in ipairs(group) do
                rowIndex = rowIndex + 1
                trackedRowTops[id] = top
                ShowSpellRow(rowIndex, top, id)
                top = top + rowHeight
            end
            top = top + 6
        end
    end
    if #ids == 0 then
        top = top + rowHeight
    end
    activeHeading:ClearAllPoints()
    activeHeading:SetPoint("TOPLEFT", 4, -top - 6)
    local activeBuffs = addon.ReadActiveBuffs(profile.spells)
    local activeCount = activeBuffs and #activeBuffs or 0
    activeHeading:SetText(("Active buffs to add (%d)"):format(activeCount))
    local activeTop = top + 29
    activeEmptyText:SetShown(activeCount == 0)
    if activeCount == 0 then
        activeEmptyText:SetText(activeBuffs and "No active buffs to add" or "Active buffs unavailable")
    end
    for index, buff in ipairs(activeBuffs or {}) do
        ShowSpellRow(rowIndex + index, activeTop + (index - 1) * rowHeight, buff.id, buff)
    end
    rowIndex = rowIndex + activeCount

    local seenBuffs = addon.ReadSeenBuffs(profile.spells, activeBuffs)
    local seenTop = activeTop + math.max(1, activeCount) * rowHeight + 29
    seenHeading:ClearAllPoints()
    seenHeading:SetPoint("TOPLEFT", 4, -seenTop + 23)
    seenHeading:SetText(("Seen Buffs (%d)"):format(#seenBuffs))
    seenEmptyText:SetShown(#seenBuffs == 0)
    for index, buff in ipairs(seenBuffs) do
        ShowSpellRow(rowIndex + index, seenTop + (index - 1) * rowHeight, buff.id, buff)
    end
    for index = rowIndex + #seenBuffs + 1, #rows do
        rows[index].category:CloseMenu()
        rows[index].locations:CloseMenu()
        rows[index]:Hide()
    end

    local height = seenTop + math.max(1, #seenBuffs) * rowHeight
    list:SetHeight(height)
    local maxScroll = math.max(0, height - scroll:GetHeight())
    if scroll:GetVerticalScroll() > maxScroll then
        scroll:SetVerticalScroll(maxScroll)
    end
end

local function TrackInput()
    local id = addon.ParseSpellID(input:GetText())
    local changed, message = addon.SetTrackedSpell(id, true, inputCategory.categoryID, editingSpec)
    if changed then
        input:SetText("")
        input:ClearFocus()
        RevealTrackedSpell(id)
    end
    feedback:SetText(message)
end

local function CreateTrackingWindow()
    local windowWidth = 848
    local sectionWidth = windowWidth - 32
    window = addon.CreateOptionsWindow("ConsumablesTimersTracking", "Tracked Spells", windowWidth, 506)

    local config = addon.CreateOptionsButton(window, "Config", 82)
    config:SetPoint("TOPRIGHT", -40, -10)
    config:SetScript("OnClick", addon.OpenOptions)

    local profiles = addon.CreateOptionsSection(window, "Tracking profiles", 16, 43, sectionWidth, 64)
    profileCheck = addon.CreateOptionsCheckbox(profiles, "Track separately by specialization")
    profileCheck:SetPoint("TOPLEFT", 10, -29)
    profileCheck:SetScript("OnClick", function(self)
        if not addon.IsCombat() then
            editingSpec = addon.GetActiveSpec()
            addon.SetPerSpecTracking(self:GetChecked())
        end
        self:SetChecked(addon.db.perSpecTracking)
    end)

    resetProfiles = addon.CreateOptionsButton(profiles, "Reset spec profiles", 134)
    resetProfiles:SetPoint("TOPLEFT", 284, -29)
    resetProfiles:SetScript("OnClick", function()
        addon.ConfirmChange("Replace both specialization tracking profiles with the shared tracking list and its warning and location settings?",
            "Reset profiles", function()
                addon.ResetTrackingProfiles()
                feedback:SetText("Specialization profiles reset to the shared tracking list.")
            end)
    end)

    profileChoice = CreateFrame("DropdownButton", nil, profiles, "WowStyle1DropdownTemplate")
    profileChoice:SetSize(194, 24)
    profileChoice:SetPoint("TOPRIGHT", -12, -29)
    profileChoice:SetDefaultText("Primary spec")
    profileChoice:SetupMenu(function(_, root)
        local activeSpec = addon.GetActiveSpec()
        for spec = 1, addon.HasSecondarySpec() and 2 or 1 do
            local title = spec == 1 and "Primary spec" or "Secondary spec"
            if spec == activeSpec then
                title = title .. " (active)"
            end
            root:CreateRadio(title, function(value) return editingSpec == value end, function(value)
                if not addon.IsCombat() then
                    editingSpec = value
                    addon.RefreshTrackingWindow()
                end
            end, spec)
        end
    end)
    profileCaption = profiles:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    profileCaption:SetPoint("RIGHT", profileChoice, "LEFT", -8, 0)

    local defaults = addon.CreateOptionsSection(window, "Default buffs", 16, 115, sectionWidth, 75)
    local warningHeading = defaults:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    warningHeading:SetPoint("TOPLEFT", 12, -31)
    warningHeading:SetText("Warn Missing")
    local instanceColumn = 456
    local instanceHeading = defaults:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    instanceHeading:SetPoint("TOPLEFT", instanceColumn + 2, -31)
    instanceHeading:SetText("In Instance Only")
    for index, buff in ipairs({ { "wellfed", "Well Fed" }, { "weapon", "Weapon Oil" }, { "imbue", "Weapon Imbue" } }) do
        local key, label = unpack(buff)
        local offset = (index - 1) * 140
        local check = addon.CreateOptionsCheckbox(defaults, label)
        check:SetPoint("TOPLEFT", 10 + offset, -45)
        check.warningKey = key
        check:SetScript("OnClick", ToggleMissingWarning)
        defaultWarnings[key] = check
        if key ~= "imbue" then
            local instanceOnly = addon.CreateOptionsCheckbox(defaults, label)
            instanceOnly:SetPoint("TOPLEFT", instanceColumn + offset, -45)
            instanceOnly:SetScript("OnClick", function(self)
                ToggleInstanceOnly(self, key)
            end)
            defaultInstanceOptions[key] = instanceOnly
        end
    end

    local addSection = addon.CreateOptionsSection(window, "Add tracked buff", 16, 198, sectionWidth, 62)
    local label = addSection:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    label:SetPoint("TOPLEFT", 12, -35)
    label:SetText("Spell ID")

    input = CreateFrame("EditBox", nil, addSection, "InputBoxTemplate")
    input:SetPoint("TOPLEFT", 83, -29)
    input:SetHeight(24)
    input:SetAutoFocus(false)
    input:SetScript("OnEnterPressed", TrackInput)
    input:SetScript("OnEscapePressed", input.ClearFocus)

    local track = addon.CreateOptionsButton(addSection, "Track", 80)
    track:SetPoint("TOPRIGHT", -12, -29)
    track:SetScript("OnClick", TrackInput)
    inputCategory = CreateCategoryDropdown(addSection, function(category)
        if not addon.IsCombat() then
            inputCategory.categoryID = category
        end
    end)
    inputCategory:SetPoint("TOPRIGHT", track, "TOPLEFT", -10, 0)
    input:SetPoint("TOPRIGHT", inputCategory, "TOPLEFT", -12, 0)

    scroll = CreateFrame("ScrollFrame", "ConsumablesTimersTrackingScroll", window, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 16, -269)
    scroll:SetPoint("BOTTOMRIGHT", -30, 37)
    list = CreateFrame("Frame", nil, scroll)
    list:SetSize(windowWidth - 46, rowHeight)
    scroll:SetScrollChild(list)

    trackedHeading = list:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    trackedHeading:SetPoint("TOPLEFT", 4, -3)
    for _, column in ipairs({ { "Spell ID", 442, 68 }, { "Category", 304, 128 }, { "Show In", 40, 132 } }) do
        local title, right, width = unpack(column)
        local heading = list:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        heading:SetPoint("TOPRIGHT", -right, -4)
        heading:SetWidth(width)
        heading:SetJustifyH("CENTER")
        heading:SetText(title)
    end
    for _, category in ipairs(addon.categories) do
        local heading = list:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        heading:SetText(category.name)
        categoryHeadings[category.id] = heading
    end
    emptyText = list:CreateFontString(nil, "ARTWORK", "GameFontDisable")
    emptyText:SetPoint("TOPLEFT", 7, -29)
    emptyText:SetText("None added")

    activeHeading = list:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    activeHeading:SetText("Active buffs")
    activeEmptyText = list:CreateFontString(nil, "ARTWORK", "GameFontDisable")
    activeEmptyText:SetPoint("TOPLEFT", activeHeading, "BOTTOMLEFT", 0, -8)

    seenHeading = list:CreateFontString(nil, "ARTWORK", "GameFontNormal")
    seenHeading:SetText("Seen Buffs")
    seenEmptyText = list:CreateFontString(nil, "ARTWORK", "GameFontDisable")
    seenEmptyText:SetPoint("TOPLEFT", seenHeading, "BOTTOMLEFT", 0, -8)
    seenEmptyText:SetText("No previously seen buffs to add")

    feedback = window:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    feedback:SetPoint("BOTTOMLEFT", 16, 14)
    feedback:SetPoint("BOTTOMRIGHT", -16, 14)
    feedback:SetJustifyH("LEFT")

    window:SetScript("OnEvent", addon.RefreshTrackingWindow)
    window:SetScript("OnShow", function(self)
        editingSpec = addon.GetActiveSpec()
        self:RegisterUnitEvent("UNIT_AURA", "player")
        addon.RefreshTrackingWindow()
    end)
    window:SetScript("OnHide", function(self)
        self:UnregisterEvent("UNIT_AURA")
        addon.CloseConfirmation()
        inputCategory:CloseMenu()
        profileChoice:CloseMenu()
        CloseRowMenus()
        displayedProfile = nil
        pendingCategories = {}
        input:ClearFocus()
    end)
end

function addon.OpenTrackingWindow()
    if addon.IsCombat() then
        return
    end
    addon.CloseOptions()
    if not window then
        CreateTrackingWindow()
    end
    if not window:IsShown() then
        input:SetText("")
        feedback:SetText("")
        window:Show()
        scroll:SetVerticalScroll(0)
    end
end

function addon.CloseTrackingWindow()
    if window then
        window:Hide()
    end
end
