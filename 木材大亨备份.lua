local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local Events = ReplicatedStorage:WaitForChild("Events")

local isRunning = true
local activeConnections = {}

local Config = {
    AutoCast = false, CastDelay = 1.0, CastPower = 100, AnchorBar = true, AutoSlam = true, AutoCharge = true, InstantCatch = true, AutoSkills = false, SelectedSkill = "One-Strike Heaven Gate",
    AutoEquipBestBait = false, AutoEquipBestRod = false, AutoEquipBestOrb = false, Loadout1_Rod = "Wooden Rod", Loadout1_Bait = "Basic Bait", Loadout2_Rod = "Wooden Rod", Loadout2_Bait = "Basic Bait",
    AutoSell = false, SellInterval = 30, AutoFavouriteFish = false, FavouriteFishName = "Colossal Tigerfish", MaterialFarming = false,
    OctoAutoMinigame = false, AutoFarmBoss = false, AutoFarmSecretBoss = false, SelectedBoss = "Enzo",
    AutoGodSpiritCheck = false, AutoPrayGodSpirit = false, AutoServerHopGod = false, AutoServerHopMaoshan = false, AutoServerHopTaoist = false,
    AutoTicketQuest = false, TicketDifficulty = "Easy", AutoClaimDaily = false, DailyClaimDelay = 0.5,
    AutoCraftBait = false, CraftBaitName = "Nameless Bait", CraftAmount = 1, AutoBuyBait = false, BuyBaitName = "Ancestral Bait", BuyBaitAmount = 5, BuyBaitThreshold = 10, BuyBaitDelay = 1.0,
    AutoGacha = false, GachaBanner = "Taiji Banner", GachaPullsPerAction = 1,
    WalkSpeedEnabled = false, WalkSpeedValue = 16, FlyEnabled = false, FlySpeed = 50, InfiniteJump = false, WalkOnWater = false, Noclip = false,
    ESP_GodSpirit = false, ESP_SecretRod = false, ESP_Boats = false, ESP_Maoshan = false, ESP_Taoist = false, ESP_Boss = false, ESP_Players = false, FishRedRing = true, NoFog = false, Fullbright = false, PerformanceMode = false, HideGameUI = false,
    AntiAFK = true, AutoRejoin = false
}

local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    if method == "FireServer" and not checkcaller() then
        if tostring(self):find("FishingMinigame") or (typeof(self) == "Instance" and self.Name == "FishingMinigame") then
            if isRunning and Config.AnchorBar then
                local args = {...}
                local action = tostring(args[1])
                if action == "Out of bar" or action == "Out of bar (overpull)" or action:find("Out of bar") then
                    return oldNamecall(self, "In bar", unpack(args, 2))
                end
            end
        end
    end
    return oldNamecall(self, ...)
end)

local allRods = {
    {name = "Wooden Rod", price = 0, power = 8, luck = 1}, {name = "Bamboo Rod", price = 100, power = 11, luck = 5},
    {name = "Iron Hook Rod", price = 500, power = 13, luck = 10}, {name = "Steel Rod", price = 1000, power = 17, luck = 11},
    {name = "Enchanted Steel Rod", price = 2000, power = 19, luck = 12}, {name = "Alloy Rod", price = 5000, power = 22, luck = 5},
    {name = "Emerald Rod", price = 10000, power = 25, luck = 10}, {name = "Bloodfire Rod", price = 20000, power = 27, luck = 10},
    {name = "Shadow Rod", price = 60000, power = 29, luck = 22}, {name = "Triple Steel Rod", price = 100000, power = 32, luck = 20},
    {name = "Golden Rod", price = 200000, power = 35, luck = 22}, {name = "Grandmaster Steel Rod", price = 250000, power = 37, luck = 10},
    {name = "Grandmaster Golden Rod", price = 1000000, power = 45, luck = 30}, {name = "Steel Spine Rod", price = 1500000, power = 48, luck = 20},
    {name = "Inferno Rod", price = 1500000, power = 48, luck = 18}, {name = "Golden Spine Rod", price = 2000000, power = 51, luck = 21},
    {name = "Platinum Spine Rod", price = 3000000, power = 54, luck = 25}, {name = "Diamond Spine Rod", price = 4000000, power = 56, luck = 25},
    {name = "Gravisteel Rod", price = 5000000, power = 58, luck = 15}, {name = "Auric Gravity Rod", price = 6000000, power = 60, luck = 10},
    {name = "Inferno Gravity Rod", price = 7000000, power = 62, luck = 20}, {name = "Cryo Gravity Rod", price = 8000000, power = 65, luck = 36},
    {name = "Thunder Thorn Rod", price = 10000000, power = 67, luck = 30}, {name = "Starlight Rod", price = 60000000, power = 83, luck = 15}
}
local rodNameList = {}
for _, r in ipairs(allRods) do table.insert(rodNameList, r.name) end
local baitNameList = {"Basic Bait", "Crude Mash Bait", "Corrupted Essence Bait", "Elite Bait", "Ancestral Bait", "Nameless Bait"}
local craftBaits = {"Nameless Bait", "Frost Bait", "Rainbow Bait"}
local buyBaits = {"Ancestral Bait", "Elite Bait", "Corrupted Essence Bait", "Crude Mash Bait", "Basic Bait"}
local fishList = {"Colossal Tigerfish", "Heavenpiercer Turtle", "Golden Guardian Fish", "Crimson Electric Eel", "Frost Kingfish", "Ascended Perch", "Primordial Kunfish Overlord", "Warbringer Shark", "Mountain Fish", "Tiger Mirefish", "Mirage Lanternfish", "Octoparasitic Fish"}
local sageSkills = {"One-Strike Heaven Gate", "Taijiquan Technique", "Infinite Sky Ascension", "Rolling Chaos", "Sever the Gate", "Phoenix Strike Art", "Skyfall Stomp", "Beastbreaker Cleave", "Demonfall Technique", "Dragon Strike"}

local craftMaterialFish = {["Mountain Fish"]=true, ["Catfish"]=true, ["Crimson Catfish"]=true, ["Scarlet Fish"]=true, ["Elder Scarlet Fish"]=true, ["Octoparasitic Fish"]=true, ["Tiger Mirefish"]=true, ["Mirage Lanternfish"]=true, ["Golden Guardian Fish"]=true, ["Frost Kingfish"]=true, ["Frost Queenfish"]=true, ["Rainbow Dragonfish"]=true, ["Sanguine Fish"]=true}

local function TriggerPrompt(prompt)
    if fireproximityprompt then fireproximityprompt(prompt) else pcall(function() prompt:InputHoldBegin() task.wait(prompt.HoldDuration + 0.05) prompt:InputHoldEnd() end) end
end

local espFolder = Instance.new("Folder", Workspace); espFolder.Name = "IdenticalESP"
local activeESP = {}
local function AddESP(instance, name, espCategory, color, icon)
    if not instance or activeESP[instance] then return end
    local part = instance:IsA("BasePart") and instance or instance:FindFirstChildWhichIsA("BasePart")
    if not part then return end
    local bb = Instance.new("BillboardGui", espFolder)
    bb.Name = "ESP_" .. name; bb.Size = UDim2.new(0, 150, 0, 24); bb.StudsOffset = Vector3.new(0, 2.5, 0); bb.AlwaysOnTop = true; bb.Adornee = part
    local f = Instance.new("Frame", bb); f.Size = UDim2.new(1, 0, 1, 0); f.BackgroundColor3 = Color3.fromRGB(15,12,22); f.BackgroundTransparency = 0.2
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 4)
    local s = Instance.new("UIStroke", f); s.Color = color or Color3.fromRGB(168, 85, 247); s.Thickness = 1
    local lbl = Instance.new("TextLabel", f); lbl.Size = UDim2.new(1, 0, 1, 0); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBold; lbl.Text = (icon or "") .. " " .. name; lbl.TextColor3 = color or Color3.new(1,1,1); lbl.TextSize = 10
    activeESP[instance] = {gui = bb, label = lbl, part = part, espCategory = espCategory, name = name, icon = icon or ""}
end

local waterPlatform = Instance.new("Part"); waterPlatform.Name = "IdenticalWaterPlatform"; waterPlatform.Size = Vector3.new(60, 2, 60); waterPlatform.Anchored = true; waterPlatform.CanCollide = false; waterPlatform.Transparency = 1; waterPlatform.Parent = Workspace
local fishRingAnchor = Instance.new("Part"); fishRingAnchor.Name = "FishRingAnchor"; fishRingAnchor.Size = Vector3.new(0.5, 0.5, 0.5); fishRingAnchor.Transparency = 1; fishRingAnchor.CanCollide = false; fishRingAnchor.Anchored = true; fishRingAnchor.Parent = Workspace
local fishRingAdornment = Instance.new("CylinderHandleAdornment"); fishRingAdornment.Adornee = fishRingAnchor; fishRingAdornment.AlwaysOnTop = true; fishRingAdornment.ZIndex = 5; fishRingAdornment.Radius = 6; fishRingAdornment.InnerRadius = 5.2; fishRingAdornment.Height = 0.2; fishRingAdornment.Color3 = Color3.fromRGB(255, 45, 45); fishRingAdornment.Transparency = 0.2; fishRingAdornment.CFrame = CFrame.Angles(math.rad(90), 0, 0); fishRingAdornment.Visible = false; fishRingAdornment.Parent = fishRingAnchor

local lastCastTime, lastSellTime, lastSkillTime, lastGachaTime, lastBaitBuyTime, lastQuestTime, lastGodPrayTime, lastEquipTime, lastProgressionTime, lastProtectTime = 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
local flyBV, flyBG = nil, nil

table.insert(activeConnections, RunService.RenderStepped:Connect(function()
    if not isRunning then return end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    if Config.FlyEnabled then
        if not flyBV then
            flyBV = Instance.new("BodyVelocity"); flyBV.MaxForce = Vector3.new(9e9, 9e9, 9e9); flyBV.Parent = root
            flyBG = Instance.new("BodyGyro"); flyBG.MaxTorque = Vector3.new(9e9, 9e9, 9e9); flyBG.Parent = root
        end
        local camCF = Camera.CFrame
        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - camCF.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - camCF.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then dir = dir - Vector3.new(0, 1, 0) end
        flyBG.CFrame = camCF
        flyBV.Velocity = dir.Unit * Config.FlySpeed
        if dir.Magnitude == 0 then flyBV.Velocity = Vector3.zero end
    else
        if flyBV then flyBV:Destroy(); flyBV = nil end
        if flyBG then flyBG:Destroy(); flyBG = nil end
    end
end))
table.insert(activeConnections, RunService.Heartbeat:Connect(function(dt)
    if not isRunning then return end
    pcall(function()
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end
        local now = tick()
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        local pData = ReplicatedStorage:FindFirstChild("Data") and ReplicatedStorage.Data:FindFirstChild(LocalPlayer.UserId)

        if Config.WalkSpeedEnabled then hum.WalkSpeed = Config.WalkSpeedValue end
        if Config.WalkOnWater then waterPlatform.CFrame = CFrame.new(root.Position.X, 0, root.Position.Z); waterPlatform.CanCollide = (root.Position.Y >= -1) else waterPlatform.CanCollide = false end
        if Config.Noclip then for _, part in ipairs(char:GetDescendants()) do if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end end end

        local isFishing = char:GetAttribute("Fishing") == true
        local isMinigame = char:GetAttribute("Minigame") == true or (pg and pg:FindFirstChild("MainGui") and pg.MainGui:FindFirstChild("Fishing") and pg.MainGui.Fishing.Visible)
        local isCD = char:GetAttribute("CDForTheNextThrow") == true
        local isSwimming = char:GetAttribute("Swimming") == true

        if isMinigame then
            local fUI = pg and pg:FindFirstChild("MainGui") and pg.MainGui:FindFirstChild("Fishing")
            if fUI and fUI.Visible then
                if Config.AnchorBar then
                    local barFrame = fUI:FindFirstChild("BarFrame")
                    if barFrame and barFrame:FindFirstChild("Bar") then barFrame.Bar.Position = UDim2.new(0.5, 0, 0.5, 0) end
                end
                if Config.AutoSlam and fUI:FindFirstChild("PerfectButton") and fUI.PerfectButton.Visible then Events.Slam:FireServer() end
                if Config.AutoCharge and fUI:FindFirstChild("Charge") and fUI.Charge.Visible then Events.Charge:FireServer() end
                if Config.AnchorBar and (now - lastProgressionTime >= 0.08) then Events.UpdateFishProgression:FireServer(); lastProgressionTime = now end
                if Config.AutoSkills and (now - lastSkillTime >= 0.15) then for _, sk in ipairs({"Z", "X", "C", "V"}) do Events.UseSkill:FireServer(sk); Events.TriggerMinigameSkill:FireServer(sk) end; lastSkillTime = now end
            end
        elseif isFishing then
            lastCastTime = now
        else
            if Config.AutoCast and not isCD and not isSwimming and (now - lastCastTime >= Config.CastDelay) then
                if pData and pData:FindFirstChild("InventoryLimit") then
                    local invCount = 0
                    if pData:FindFirstChild("Inventory") then invCount = invCount + #pData.Inventory:GetChildren() end
                    if pData:FindFirstChild("Hotbar") then for _, item in ipairs(pData.Hotbar:GetChildren()) do invCount = invCount + (item:FindFirstChild("Quantity") and item.Quantity.Value or 1) end end
                    if invCount >= pData.InventoryLimit.Value then
                        if Config.AutoSell and (now - lastSellTime >= 5.0) then
                            if (Config.MaterialFarming or Config.AutoFavouriteFish) and pData:FindFirstChild("Inventory") then
                                for _, item in ipairs(pData.Inventory:GetChildren()) do
                                    local isFav = item:FindFirstChild("Favorite") and item.Favorite.Value == true
                                    if not isFav and ((Config.MaterialFarming and craftMaterialFish[item.Name]) or (Config.AutoFavouriteFish and item.Name == Config.FavouriteFishName)) then Events.FavoriteItem:FireServer(item) end
                                end
                            end
                            Events.SellFish:FireServer("All"); lastSellTime = now
                        end
                    end
                end
                if Config.AutoSell and (now - lastSellTime >= Config.SellInterval) then
                    if (Config.MaterialFarming or Config.AutoFavouriteFish) and pData and pData:FindFirstChild("Inventory") then
                        for _, item in ipairs(pData.Inventory:GetChildren()) do
                            local isFav = item:FindFirstChild("Favorite") and item.Favorite.Value == true
                            if not isFav and ((Config.MaterialFarming and craftMaterialFish[item.Name]) or (Config.AutoFavouriteFish and item.Name == Config.FavouriteFishName)) then Events.FavoriteItem:FireServer(item) end
                        end
                    end
                    Events.SellFish:FireServer("All"); lastSellTime = now
                end
                if (Config.MaterialFarming or Config.AutoFavouriteFish) and (now - lastProtectTime >= 1.5) and pData and pData:FindFirstChild("Inventory") then
                    lastProtectTime = now
                    for _, item in ipairs(pData.Inventory:GetChildren()) do
                        local isFav = item:FindFirstChild("Favorite") and item.Favorite.Value == true
                        if not isFav then
                            if (Config.MaterialFarming and craftMaterialFish[item.Name]) or (Config.AutoFavouriteFish and item.Name == Config.FavouriteFishName) then Events.FavoriteItem:FireServer(item) end
                        end
                    end
                end
                if Events and Events:FindFirstChild("Fishing") then Events.Fishing:FireServer(root.CFrame); lastCastTime = now end
            end
        end

        if (now - lastEquipTime >= 5.0) and pData then
            lastEquipTime = now
            if Config.AutoEquipBestBait and pData:FindFirstChild("Bait") and pData:FindFirstChild("EquippedBait") then
                local bestBait, bestLuck = nil, -1
                local baitLuckMap = {["Ancestral Bait"]=50, ["Elite Bait"]=30, ["Corrupted Essence Bait"]=18, ["Crude Mash Bait"]=8, ["Basic Bait"]=3}
                for bName, bLuck in pairs(baitLuckMap) do
                    local bVal = pData.Bait:FindFirstChild(bName)
                    if bVal and bVal.Value > 0 and bLuck > bestLuck then bestLuck = bLuck; bestBait = bName end
                end
                if bestBait and pData.EquippedBait.Value ~= bestBait then Events.EquipBait:InvokeServer(bestBait) end
            end
            if Config.AutoEquipBestRod and pData:FindFirstChild("FishingRodInventory") and pData:FindFirstChild("FishingRod") then
                local bestRod, bestPower = nil, -1
                for _, r in ipairs(allRods) do
                    local rFolder = pData.FishingRodInventory:FindFirstChild(r.name)
                    if rFolder and rFolder:FindFirstChild("Owned") and rFolder.Owned.Value == true and r.power > bestPower then bestPower = r.power; bestRod = r.name end
                end
                if bestRod and pData.FishingRod.Value ~= bestRod then Events.EquipFishingRod:InvokeServer(bestRod) end
            end
            if Config.AutoEquipBestOrb and pData:FindFirstChild("Orb") then
                local orbs = pData.Orb:GetChildren()
                if #orbs > 0 then Events.EquipOrb:InvokeServer(orbs[#orbs].Name) end
            end
        end

        if Config.AutoPrayGodSpirit and (now - lastGodPrayTime >= 3.0) and Workspace:FindFirstChild("NPC") then
            local sp = Workspace.NPC:FindFirstChild("Spirit") or Workspace.NPC:FindFirstChild("God")
            if sp then for _, d in ipairs(sp:GetDescendants()) do if d:IsA("ProximityPrompt") then TriggerPrompt(d); lastGodPrayTime = now end end end
        end
        if Config.AutoTicketQuest and (now - lastQuestTime >= 2.0) then Events.ClaimQuest:FireServer("Ticket", Config.TicketDifficulty); lastQuestTime = now end
        if Config.AutoClaimDaily and (now - lastCastTime >= 2.0) then for day = 1, 7 do Events.DailyReward:FireServer(day) end end
        if Config.AutoGacha and (now - lastGachaTime >= 1.5) then Events.Gacha:FireServer(Config.GachaBanner, Config.GachaPullsPerAction); lastGachaTime = now end
        if Config.AutoCraftBait and (now - lastCastTime >= 2.0) then Events.CraftBait:FireServer(Config.CraftBaitName, Config.CraftAmount) end
        if Config.AutoBuyBait and (now - lastBaitBuyTime >= Config.BuyBaitDelay) then Events.BuyBait:FireServer(Config.BuyBaitName, Config.BuyBaitAmount); lastBaitBuyTime = now end
        if Config.OctoAutoMinigame then Events.RhythmHit:FireServer(true, 100) end

        if Config.Fullbright then Lighting.Brightness = 2.5; Lighting.ClockTime = 14; Lighting.FogEnd = 1000000; Lighting.GlobalShadows = false; Lighting.Ambient = Color3.fromRGB(180, 180, 180); Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180) end
        if Config.NoFog then Lighting.FogEnd = 1000000; Lighting.FogStart = 1000000; local atmo = Lighting:FindFirstChildWhichIsA("Atmosphere"); if atmo then atmo.Density = 0; atmo.Haze = 0; atmo.Glare = 0 end; for _, d in ipairs(Camera:GetDescendants()) do if d:IsA("ParticleEmitter") then d.Enabled = false end end end
        if Config.PerformanceMode then Lighting.GlobalShadows = false end
        if Config.HideGameUI and pg then if pg:FindFirstChild("MainGui") then pg.MainGui.Enabled = false end; if pg:FindFirstChild("Fisher_GUI") then pg.Fisher_GUI.Enabled = false end end

        for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer and p.Character then local hrp = p.Character:FindFirstChild("HumanoidRootPart"); if hrp then AddESP(p.Character, p.DisplayName, "Players", Color3.fromRGB(168, 85, 247), "👤") end end end
        if Workspace:FindFirstChild("SecretRod") then for _, r in ipairs(Workspace.SecretRod:GetChildren()) do AddESP(r, r.Name, "SecretRod", Color3.fromRGB(250, 204, 21), "🌟") end end
        if Workspace:FindFirstChild("NPC") then local sp = Workspace.NPC:FindFirstChild("Spirit") or Workspace.NPC:FindFirstChild("God"); if sp then AddESP(sp, "神灵", "GodSpirit", Color3.fromRGB(52, 211, 153), "⛩️") end end
        if Workspace:FindFirstChild("Boat") then for _, b in ipairs(Workspace.Boat:GetChildren()) do AddESP(b, b.Name, "Boats", Color3.fromRGB(96, 165, 250), "⛵") end end
        if Workspace:FindFirstChild("BossSetUp") then for _, b in ipairs(Workspace.BossSetUp:GetChildren()) do AddESP(b, b.Name, "Boss", Color3.fromRGB(248, 113, 113), "👹") end end
        if Workspace:FindFirstChild("NPC") then for _, n in ipairs(Workspace.NPC:GetChildren()) do if n.Name:find("Taoist") or n.Name:find("Grand Angler") then AddESP(n, n.Name, "Taoist", Color3.fromRGB(251, 146, 60), "📜") elseif n.Name:find("Maoshan") then AddESP(n, n.Name, "Maoshan", Color3.fromRGB(216, 160, 255), "✨") end end end

        local camPos = Camera.CFrame.Position
        for inst, data in pairs(activeESP) do
            if not inst.Parent or not data.part.Parent then data.gui:Destroy(); activeESP[inst] = nil
            else data.gui.Enabled = Config["ESP_" .. data.espCategory] and true or false; if data.gui.Enabled then local dist = math.floor((camPos - data.part.Position).Magnitude); data.label.Text = data.icon .. " " .. data.name .. " [" .. dist .. "米]" end end
        end

        if Config.FishRedRing then
            local fishPos = nil
            for _, d in ipairs(char:GetDescendants()) do if (d:IsA("Beam") or d:IsA("RopeConstraint") or d:IsA("SpringConstraint")) and d.Attachment1 then fishPos = d.Attachment1.WorldPosition break end end
            if not fishPos and Workspace:FindFirstChild("Fishes") then for _, f in ipairs(Workspace.Fishes:GetChildren()) do if f:FindFirstChild(tostring(LocalPlayer.UserId) .. "_PlayerHealth") then if f:FindFirstChild("Model") and f.Model:IsA("Model") then fishPos = f.Model:GetPivot().Position elseif f:FindFirstChild("Buoy") then fishPos = f.Buoy.Position end break end end end
            local fUI = pg and pg:FindFirstChild("MainGui") and pg.MainGui:FindFirstChild("Fishing")
            if (char:GetAttribute("Fishing") == true or char:GetAttribute("Minigame") == true or (fUI and fUI.Visible)) and fishPos then fishRingAnchor.Position = fishPos; fishRingAdornment.Visible = true else fishRingAdornment.Visible = false end
        else fishRingAdornment.Visible = false end
    end)
end))

local function ServerHop()
    pcall(function()
        local res = game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Desc&limit=100")
        local body = HttpService:JSONDecode(res)
        if body and body.data then
            for _, s in ipairs(body.data) do if s.playing < s.maxPlayers and s.id ~= game.JobId then TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer) return end end
        end
    end)
end

local Window = WindUI:CreateWindow({ Title = "封存重型钓鱼 (全功能版)", Author = "封存", Folder = "FengCunFishing", Size = UDim2.fromOffset(650, 500), Theme = "Dark" })

local TabFishing = Window:Tab({ Title = "钓鱼主控", Icon = "fish" })
local TabBoss = Window:Tab({ Title = "Boss与神灵", Icon = "skull" })
local TabQuests = Window:Tab({ Title = "任务与商店", Icon = "shopping-cart" })
local TabTeleports = Window:Tab({ Title = "全图传送", Icon = "map-pin" })
local TabVisuals = Window:Tab({ Title = "视觉与移动", Icon = "eye" })

TabFishing:Section({ Title = "核心钓鱼自动化" })
TabFishing:Toggle({ Title = "自动抛竿", Default = Config.AutoCast, Callback = function(v) Config.AutoCast = v end })
TabFishing:Slider({ Title = "抛竿延迟", Value = { Min = 0.5, Max = 5.0, Default = 1.0 }, Callback = function(v) Config.CastDelay = v end })
TabFishing:Toggle({ Title = "强制锚定条(完美拉线)", Default = Config.AnchorBar, Callback = function(v) Config.AnchorBar = v end })
TabFishing:Toggle({ Title = "自动猛击暴击", Default = Config.AutoSlam, Callback = function(v) Config.AutoSlam = v end })
TabFishing:Toggle({ Title = "自动充能耐久", Default = Config.AutoCharge, Callback = function(v) Config.AutoCharge = v end })
TabFishing:Toggle({ Title = "自动放技能(ZXCV)", Default = Config.AutoSkills, Callback = function(v) Config.AutoSkills = v end })
TabFishing:Toggle({ Title = "章鱼Boss自动节奏", Default = Config.OctoAutoMinigame, Callback = function(v) Config.OctoAutoMinigame = v end })

TabFishing:Section({ Title = "经济与智能装备" })
TabFishing:Toggle({ Title = "自动卖鱼", Default = Config.AutoSell, Callback = function(v) Config.AutoSell = v end })
TabFishing:Slider({ Title = "卖鱼间隔", Value = { Min = 10, Max = 300, Default = 30 }, Callback = function(v) Config.SellInterval = v end })
TabFishing:Toggle({ Title = "材料收集模式(防误卖)", Default = Config.MaterialFarming, Callback = function(v) Config.MaterialFarming = v end })
TabFishing:Toggle({ Title = "自动装备最佳鱼饵", Default = Config.AutoEquipBestBait, Callback = function(v) Config.AutoEquipBestBait = v end })
TabFishing:Toggle({ Title = "自动装备最佳鱼竿", Default = Config.AutoEquipBestRod, Callback = function(v) Config.AutoEquipBestRod = v end })

TabFishing:Section({ Title = "方案管理" })
local L1Rod = TabFishing:Dropdown({ Title = "方案1：鱼竿", Values = rodNameList, Value = Config.Loadout1_Rod, Callback = function(v) Config.Loadout1_Rod = v end })
local L1Bait = TabFishing:Dropdown({ Title = "方案1：鱼饵", Values = baitNameList, Value = Config.Loadout1_Bait, Callback = function(v) Config.Loadout1_Bait = v end })
TabFishing:Button({ Title = "立即装备方案1", Callback = function()
    local pData = ReplicatedStorage:FindFirstChild("Data") and ReplicatedStorage.Data:FindFirstChild(LocalPlayer.UserId)
    if pData then
        if Events:FindFirstChild("EquipFishingRod") then Events.EquipFishingRod:InvokeServer(Config.Loadout1_Rod) end
        if Events:FindFirstChild("EquipBait") then Events.EquipBait:InvokeServer(Config.Loadout1_Bait) end
        WindUI:Notify({ Title = "装备", Content = "已装备方案1", Duration = 2 })
    end
end })

TabBoss:Section({ Title = "神灵交互" })
TabBoss:Button({ Title = "传送到神灵祭坛", Callback = function()
    local char = LocalPlayer.Character; local root = char and char:FindFirstChild("HumanoidRootPart")
    if root then local sp = (Workspace:FindFirstChild("NPC") and (Workspace.NPC:FindFirstChild("Spirit") or Workspace.NPC:FindFirstChild("God")))
        if sp then root.CFrame = sp:GetPivot() + Vector3.new(0, 3, 5) else root.CFrame = CFrame.new(1245.7, 19.3, -133.4) end end
end })
TabBoss:Toggle({ Title = "自动祈祷神灵", Default = Config.AutoPrayGodSpirit, Callback = function(v) Config.AutoPrayGodSpirit = v end })
TabBoss:Button({ Title = "立即跳服找神灵", Callback = ServerHop })

TabBoss:Section({ Title = "Boss传送" })
TabBoss:Button({ Title = "传送到章鱼Boss浮标", Callback = function() LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(1608.2, 5.0, -218.3) end })
TabBoss:Button({ Title = "传送到渔夫之地", Callback = function() LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(112.5, -330.0, -30.8) end })
TabBoss:Button({ Title = "传送到Enzo竞技场", Callback = function() LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(-115.3, 9.2, 1349.5) end })

TabQuests:Section({ Title = "日常任务" })
TabQuests:Toggle({ Title = "自动票据任务", Default = Config.AutoTicketQuest, Callback = function(v) Config.AutoTicketQuest = v end })
TabQuests:Dropdown({ Title = "难度", Values = {"Easy", "Hard"}, Value = "Easy", Callback = function(v) Config.TicketDifficulty = v end })
TabQuests:Button({ Title = "一键领取每日任务", Callback = function() for i=1,4 do Events.ClaimQuest:FireServer("Daily", i) end end })
TabQuests:Toggle({ Title = "自动领每日奖励(1-7天)", Default = Config.AutoClaimDaily, Callback = function(v) Config.AutoClaimDaily = v end })
TabQuests:Button({ Title = "一键兑换所有代码", Callback = function()
    local codes = {"33MVisits", "32MVisits", "31MVisits", "30MVisits", "Taiji", "49KLikes", "48KLikes", "47KLikes", "46KLikes", "13KActives", "HWF", "RELEASE"}
    for _, c in ipairs(codes) do Events.RedeemCode:FireServer(c) task.wait(0.2) end
end })

TabQuests:Section({ Title = "商店与扭蛋" })
TabQuests:Dropdown({ Title = "制作鱼饵", Values = craftBaits, Value = Config.CraftBaitName, Callback = function(v) Config.CraftBaitName = v end })
TabQuests:Slider({ Title = "制作数量", Value = { Min = 1, Max = 10, Default = 1 }, Callback = function(v) Config.CraftAmount = v end })
TabQuests:Toggle({ Title = "自动制作", Default = Config.AutoCraftBait, Callback = function(v) Config.AutoCraftBait = v end })
TabQuests:Dropdown({ Title = "购买鱼饵", Values = buyBaits, Value = Config.BuyBaitName, Callback = function(v) Config.BuyBaitName = v end })
TabQuests:Toggle({ Title = "自动购买", Default = Config.AutoBuyBait, Callback = function(v) Config.AutoBuyBait = v end })
TabQuests:Toggle({ Title = "自动扭蛋", Default = Config.AutoGacha, Callback = function(v) Config.AutoGacha = v end })

TabTeleports:Section({ Title = "岛屿传送" })
for _, isl in ipairs({
    {name="[1] 起始岛", pos=Vector3.new(-200.7, 11.1, 35.9)}, {name="[2] 竹岛", pos=Vector3.new(-1223.0, 7.3, -24.1)},
    {name="[3] 辐射岛", pos=Vector3.new(65.5, 8.8, 1181.3)}, {name="[4] 主权岛", pos=Vector3.new(-1276.4, 8.8, 1239.7)},
    {name="[5] 鲈鱼岛", pos=Vector3.new(-62.0, 11.9, -1321.4)}, {name="[6] 冰霜岛", pos=Vector3.new(-1366.0, 11.9, -1495.4)},
    {name="[7] 椰子岛", pos=Vector3.new(1493.6, 9.1, -1430.6)}, {name="[8] 琥珀岛", pos=Vector3.new(1259.4, 9.1, 1401.5)},
    {name="[9] 战场岛", pos=Vector3.new(1393.5, 11.3, 169.6)}, {name="[10] 雾峰岛", pos=Vector3.new(2660.2, 8.8, -86.7)}
}) do
    TabTeleports:Button({ Title = isl.name, Callback = function() if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(isl.pos + Vector3.new(0,3,0)) end end })
end

TabTeleports:Section({ Title = "秘密鱼竿传送" })
for _, sr in ipairs({
    {name="锚定鱼竿", pos=Vector3.new(-1208.5, 56.3, 1646.2)}, {name="火焰鲨鱼竿", pos=Vector3.new(-8.4, 53.9, 6.7)},
    {name="海妖鱼竿", pos=Vector3.new(1543.8, 73.4, 1490.9)}, {name="升华竹竿", pos=Vector3.new(-1360.6, 140.6, 31.0)},
    {name="生命绽放鱼竿", pos=Vector3.new(-114.9, 74.9, -1533.2)}, {name="恶魔鱼竿", pos=Vector3.new(1181.9, 82.9, -1243.8)}
}) do
    TabTeleports:Button({ Title = sr.name, Callback = function() if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(sr.pos + Vector3.new(0,3,0)) end end })
end

TabVisuals:Section({ Title = "透视与光照" })
TabVisuals:Toggle({ Title = "神灵ESP", Default = Config.ESP_GodSpirit, Callback = function(v) Config.ESP_GodSpirit = v end })
TabVisuals:Toggle({ Title = "秘密鱼竿ESP", Default = Config.ESP_SecretRod, Callback = function(v) Config.ESP_SecretRod = v end })
TabVisuals:Toggle({ Title = "Boss ESP", Default = Config.ESP_Boss, Callback = function(v) Config.ESP_Boss = v end })
TabVisuals:Toggle({ Title = "玩家ESP", Default = Config.ESP_Players, Callback = function(v) Config.ESP_Players = v end })
TabVisuals:Toggle({ Title = "鱼目标红圈", Default = Config.FishRedRing, Callback = function(v) Config.FishRedRing = v end })
TabVisuals:Toggle({ Title = "全亮无雾", Default = Config.Fullbright, Callback = function(v) Config.Fullbright = v end })

TabVisuals:Section({ Title = "移动与防挂机" })
TabVisuals:Toggle({ Title = "步行加速", Default = Config.WalkSpeedEnabled, Callback = function(v) Config.WalkSpeedEnabled = v end })
TabVisuals:Slider({ Title = "速度值", Value = { Min = 16, Max = 120, Default = 16 }, Callback = function(v) Config.WalkSpeedValue = v end })
TabVisuals:Toggle({ Title = "飞行模式(空格上升)", Default = Config.FlyEnabled, Callback = function(v) Config.FlyEnabled = v end })
TabVisuals:Toggle({ Title = "穿墙", Default = Config.Noclip, Callback = function(v) Config.Noclip = v end })
TabVisuals:Toggle({ Title = "水上行走", Default = Config.WalkOnWater, Callback = function(v) Config.WalkOnWater = v end })