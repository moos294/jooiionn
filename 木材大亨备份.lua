-- ==================== 核心报错捕获悬浮窗 ====================
local ShowError
pcall(function()
    local gui = Instance.new("ScreenGui")
    gui.Name = "ErrorLogger"
    gui.DisplayOrder = 9999999
    gui.IgnoreGuiInset = true
    gui.Parent = game:GetService("CoreGui")

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 460, 0, 200)
    frame.Position = UDim2.new(0.5, -230, 0.5, -100)
    frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    frame.BorderSizePixel = 0
    frame.Visible = false
    frame.Parent = gui
    
    local corner = Instance.new("UICorner", frame)
    corner.CornerRadius = UDim.new(0, 8)
    local stroke = Instance.new("UIStroke", frame)
    stroke.Color = Color3.fromRGB(255, 50, 50)
    stroke.Thickness = 2

    local title = Instance.new("TextLabel", frame)
    title.Size = UDim2.new(1, 0, 0, 30)
    title.BackgroundTransparency = 1
    title.Text = "⚠️ 脚本运行报错（请截图或复制发给作者）"
    title.TextColor3 = Color3.fromRGB(255, 60, 60)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 15

    local textBox = Instance.new("TextBox", frame)
    textBox.Size = UDim2.new(1, -20, 1, -90)
    textBox.Position = UDim2.new(0, 10, 0, 30)
    textBox.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    textBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    textBox.Font = Enum.Font.Code
    textBox.TextSize = 12
    textBox.TextXAlignment = Enum.TextXAlignment.Left
    textBox.TextYAlignment = Enum.TextYAlignment.Top
    textBox.TextWrapped = true
    textBox.MultiLine = true
    textBox.ClearTextOnFocus = false
    textBox.Text = ""

    local copyBtn = Instance.new("TextButton", frame)
    copyBtn.Size = UDim2.new(0, 210, 0, 35)
    copyBtn.Position = UDim2.new(0, 10, 1, -45)
    copyBtn.BackgroundColor3 = Color3.fromRGB(50, 180, 50)
    copyBtn.Text = "一键复制"
    copyBtn.TextColor3 = Color3.new(1,1,1)
    copyBtn.Font = Enum.Font.GothamBold
    copyBtn.TextSize = 14
    local c1 = Instance.new("UICorner", copyBtn)
    c1.CornerRadius = UDim.new(0, 6)

    local closeBtn = Instance.new("TextButton", frame)
    closeBtn.Size = UDim2.new(0, 210, 0, 35)
    closeBtn.Position = UDim2.new(1, -220, 1, -45)
    closeBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
    closeBtn.Text = "关闭悬浮窗"
    closeBtn.TextColor3 = Color3.new(1,1,1)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 14
    local c2 = Instance.new("UICorner", closeBtn)
    c2.CornerRadius = UDim.new(0, 6)

    copyBtn.MouseButton1Click:Connect(function()
        if setclipboard then
            setclipboard(textBox.Text)
            copyBtn.Text = "✅ 已复制"
            task.wait(1)
            copyBtn.Text = "一键复制"
        else
            copyBtn.Text = "❌ 手机不支持复制，请截图"
        end
    end)
    closeBtn.MouseButton1Click:Connect(function() frame.Visible = false end)

    ShowError = function(errMsg)
        frame.Visible = true
        textBox.Text = tostring(errMsg)
    end
end)

-- ==================== 开始执行钓鱼脚本 ====================
local success, err = xpcall(function()
    local UI = loadstring(game:HttpGet("https://raw.githubusercontent.com/moos294/ghghjj/refs/heads/main/UI.lua?t=" .. tostring(os.time())))()
    local Window = UI.Window
    Window:SetTitle("封存重型钓鱼")
    UI.SetSubtitle("v0.1 · 封存重型钓鱼")
    local Players, Workspace, ReplicatedStorage, RunService = game:GetService("Players"), game:GetService("Workspace"), game:GetService("ReplicatedStorage"), game:GetService("RunService")
    local UserInputService, TweenService, HttpService, TeleportService, Lighting = game:GetService("UserInputService"), game:GetService("TweenService"), game:GetService("HttpService"), game:GetService("TeleportService"), game:GetService("Lighting")
    local LocalPlayer, Camera = Players.LocalPlayer, Workspace.CurrentCamera
    local Events = ReplicatedStorage:WaitForChild("Events")

    local isAntiAfkActive = false
    task.spawn(function()
        pcall(function()
            for _, conn in pairs(getconnections(LocalPlayer.Idled)) do
                conn:Disable()
                conn:Disconnect()
            end
            isAntiAfkActive = true
        end)
    end)

    local Config = {
        AutoCast = false, CastDelay = 1.0, AnchorBar = true, AutoSlam = true, AutoCharge = true, AutoSkills = false, SkillSequence = {"Z"},
        AutoEquipBestBait = false, AutoEquipBestRod = false, AutoEquipBestOrb = false,
        Loadout1_Rod = "Wooden Rod", Loadout1_Bait = "Basic Bait", Loadout2_Rod = "Wooden Rod", Loadout2_Bait = "Basic Bait",
        AutoSell = false, SellInterval = 30, AutoFavouriteFish = false, FavouriteFishName = "Colossal Tigerfish", MaterialFarming = false,
        OctoAutoMinigame = false, AutoPrayGodSpirit = false,
        AutoTicketQuest = false, TicketDifficulty = "Easy", AutoClaimDaily = false,
        AutoCraftBait = false, CraftBaitName = "Nameless Bait", CraftAmount = 1,
        AutoBuyBait = false, BuyBaitName = "Ancestral Bait", BuyBaitAmount = 5, BuyBaitDelay = 1.0,
        AutoGacha = false, GachaBanner = "Taiji Banner", GachaPullsPerAction = 1,
        WalkSpeedEnabled = false, WalkSpeedValue = 16, Noclip = false, WalkOnWater = false,
        ESP_GodSpirit = false, ESP_SecretRod = false, ESP_Boats = false, ESP_Maoshan = false, ESP_Taoist = false, ESP_Boss = false, ESP_Players = false,
        FishRedRing = true, NoFog = false, Fullbright = false, PerformanceMode = false, HideGameUI = false
    }

    local RodOrder = {"Wooden Rod","Bamboo Rod","Iron Hook Rod","Steel Rod","Enchanted Steel Rod","Alloy Rod","Emerald Rod","Bloodfire Rod","Shadow Rod","Triple Steel Rod","Golden Rod","Grandmaster Steel Rod","Grandmaster Golden Rod","Steel Spine Rod","Inferno Rod","Golden Spine Rod","Platinum Spine Rod","Diamond Spine Rod","Gravisteel Rod","Auric Gravity Rod","Inferno Gravity Rod","Cryo Gravity Rod","Thunder Thorn Rod","Starlight Rod"}
    local allRods = {}
    for i, name in ipairs(RodOrder) do allRods[i] = { name = name, power = i } end

    local RodMap = {["木制鱼竿"]="Wooden Rod",["竹制鱼竿"]="Bamboo Rod",["铁钩鱼竿"]="Iron Hook Rod",["钢制鱼竿"]="Steel Rod",["附魔钢制"]="Enchanted Steel Rod",["合金鱼竿"]="Alloy Rod",["翡翠鱼竿"]="Emerald Rod",["血火鱼竿"]="Bloodfire Rod",["暗影鱼竿"]="Shadow Rod",["三重钢制"]="Triple Steel Rod",["黄金鱼竿"]="Golden Rod",["大师钢制"]="Grandmaster Steel Rod",["大师黄金"]="Grandmaster Golden Rod",["钢脊鱼竿"]="Steel Spine Rod",["炼狱鱼竿"]="Inferno Rod",["金脊鱼竿"]="Golden Spine Rod",["铂金脊鱼竿"]="Platinum Spine Rod",["钻石脊鱼竿"]="Diamond Spine Rod",["重力钢鱼竿"]="Gravisteel Rod",["金色重力"]="Auric Gravity Rod",["炼狱重力"]="Inferno Gravity Rod",["冰晶重力"]="Cryo Gravity Rod",["雷棘鱼竿"]="Thunder Thorn Rod",["星光鱼竿"]="Starlight Rod"}
    local BaitMap = {["基础鱼饵"]="Basic Bait",["粗制鱼饵"]="Crude Mash Bait",["腐化精华"]="Corrupted Essence Bait",["精英鱼饵"]="Elite Bait",["先祖鱼饵"]="Ancestral Bait",["无名鱼饵"]="Nameless Bait",["冰霜鱼饵"]="Frost Bait",["彩虹鱼饵"]="Rainbow Bait"}
    local FishMap = {["巨型虎鱼"]="Colossal Tigerfish",["穿天龟"]="Heavenpiercer Turtle",["黄金守护鱼"]="Golden Guardian Fish",["深红电鳗"]="Crimson Electric Eel",["冰霜王鱼"]="Frost Kingfish",["升华鲈鱼"]="Ascended Perch"}
    local function GetEnglish(map, cn) return map[cn] or cn end

    local craftMaterialFish = {["Mountain Fish"]=true, ["Catfish"]=true, ["Crimson Catfish"]=true, ["Scarlet Fish"]=true, ["Elder Scarlet Fish"]=true, ["Octoparasitic Fish"]=true, ["Tiger Mirefish"]=true, ["Mirage Lanternfish"]=true, ["Golden Guardian Fish"]=true, ["Frost Kingfish"]=true, ["Frost Queenfish"]=true, ["Rainbow Dragonfish"]=true, ["Sanguine Fish"]=true}

    if hookmetamethod and newcclosure then
        local fmRemote = Events and Events:FindFirstChild("FishingMinigame")
        local oldNamecall
        oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if (self == fmRemote or (typeof(self) == "Instance" and self.Name == "FishingMinigame")) and method == "FireServer" and not checkcaller() then
                if Config.AnchorBar then
                    local args = {...}
                    if tostring(args[1]):find("Out of bar") then return oldNamecall(self, "In bar", unpack(args, 2)) end
                end
            end
            return oldNamecall(self, ...)
        end))
    end

    local espFolder = Instance.new("Folder", Workspace); espFolder.Name = "FengCunESP"
    local activeESP = {}
    local function AddESP(instance, name, category, color, icon)
        if not instance or instance:FindFirstChild("ESP_GUI") then return end
        local part = instance:IsA("BasePart") and instance or instance:FindFirstChildWhichIsA("BasePart")
        if not part then return end
        local bb = Instance.new("BillboardGui", instance); bb.Name = "ESP_GUI"; bb.Size = UDim2.new(0, 150, 0, 24); bb.AlwaysOnTop = true; bb.Adornee = part
        local f = Instance.new("Frame", bb); f.Size = UDim2.new(1,0,1,0); f.BackgroundTransparency = 0.2; f.BackgroundColor3 = Color3.fromRGB(15,12,22)
        local l = Instance.new("TextLabel", f); l.Size = UDim2.new(1,0,1,0); l.BackgroundTransparency = 1; l.Text = (icon or "").." "..name; l.TextColor3 = color; l.TextStrokeTransparency = 0; l.TextSize = 12
        table.insert(activeESP, {gui = bb, inst = instance, cat = category})
    end

    local waterPlatform = Instance.new("Part", Workspace); waterPlatform.Size = Vector3.new(60, 2, 60); waterPlatform.Anchored = true; waterPlatform.CanCollide = false; waterPlatform.Transparency = 1
    local lastCastTime, lastSellTime, lastProgTime, lastSkillTime, lastEquipTime, lastGodTime, lastQuestTime, lastGachaTime, lastCraftTime, lastBuyTime, lastProtectTime, lastDailyTime, lastOctoTime = 0,0,0,0,0,0,0,0,0,0,0,0,0
    local currentSkillIndex = 1

    local function TriggerPrompt(prompt)
        if fireproximityprompt then fireproximityprompt(prompt) else pcall(function() prompt:InputHoldBegin() task.wait(prompt.HoldDuration + 0.05) prompt:InputHoldEnd() end) end
    end

    local function TeleportTo(pos)
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then root.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0)) end
    end

    RunService.RenderStepped:Connect(function()
        if Config.AnchorBar then
            pcall(function()
                local pg = LocalPlayer:FindFirstChild("PlayerGui")
                if pg and pg:FindFirstChild("MainGui") and pg.MainGui:FindFirstChild("Fishing") and pg.MainGui.Fishing.Visible then
                    local fUI = pg.MainGui.Fishing; local barFrame = fUI:FindFirstChild("BarFrame")
                    if barFrame and barFrame:FindFirstChild("Bar") then
                        barFrame.Bar.Position = UDim2.new(0.5,0,0.5,0)
                    end
                end
            end)
        end
    end)

    RunService.Heartbeat:Connect(function()
        pcall(function()
            local char = LocalPlayer.Character; local root = char and char:FindFirstChild("HumanoidRootPart"); local hum = char and char:FindFirstChildOfClass("Humanoid")
            if not root or not hum then return end
            local now = os.clock(); local pg = LocalPlayer.PlayerGui; local pData = ReplicatedStorage:FindFirstChild("Data") and ReplicatedStorage.Data:FindFirstChild(LocalPlayer.UserId)

            if Config.WalkSpeedEnabled then hum.WalkSpeed = Config.WalkSpeedValue end
            if Config.Noclip then for _, v in ipairs(char:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = false end end end
            if Config.WalkOnWater then waterPlatform.CFrame = CFrame.new(root.Position.X, 0, root.Position.Z); waterPlatform.CanCollide = (root.Position.Y >= -1) else waterPlatform.CanCollide = false end

            local isFishing = char:GetAttribute("Fishing") == true
            local isMinigame = char:GetAttribute("Minigame") == true or (pg and pg:FindFirstChild("MainGui") and pg.MainGui:FindFirstChild("Fishing") and pg.MainGui.Fishing.Visible)
            local isCD = char:GetAttribute("CDForTheNextThrow") == true
            local isSwimming = char:GetAttribute("Swimming") == true

            if isMinigame then
                local fUI = pg and pg:FindFirstChild("MainGui") and pg.MainGui:FindFirstChild("Fishing")
                if fUI and fUI.Visible and Config.AnchorBar then
                    if fUI:FindFirstChild("PerfectButton") and fUI.PerfectButton.Visible then Events.Slam:FireServer() end
                    if fUI:FindFirstChild("Charge") and fUI.Charge.Visible then Events.Charge:FireServer() end
                end
                if Config.AnchorBar and (now - lastProgTime >= 0.08) then Events.UpdateFishProgression:FireServer(); lastProgTime = now end

                if Config.AutoSkills and #Config.SkillSequence > 0 and (now - lastSkillTime >= 1.0) then
                    local sk = Config.SkillSequence[currentSkillIndex]
                    if sk then
                        Events.UseSkill:FireServer(sk)
                        Events.TriggerMinigameSkill:FireServer(sk)
                        currentSkillIndex = currentSkillIndex + 1
                        if currentSkillIndex > #Config.SkillSequence then currentSkillIndex = 1 end
                    end
                    lastSkillTime = now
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
                    Events.Fishing:FireServer(root.CFrame); lastCastTime = now
                end
                if Config.AutoSell and (now - lastSellTime >= Config.SellInterval) then Events.SellFish:FireServer("All"); lastSellTime = now end
            end

            if (now - lastEquipTime >= 5.0) and pData then
                lastEquipTime = now
                if Config.AutoEquipBestBait and pData:FindFirstChild("Bait") and Events:FindFirstChild("EquipBait") then
                    local best, bl = nil, -1
                    for b, l in pairs({["Ancestral Bait"]=50, ["Elite Bait"]=30, ["Corrupted Essence Bait"]=18, ["Crude Mash Bait"]=8, ["Basic Bait"]=3}) do
                        local val = pData.Bait:FindFirstChild(b)
                        if val and val.Value > 0 and l > bl then bl = l; best = b end
                    end
                    if best and pData.EquippedBait.Value ~= best then Events.EquipBait:InvokeServer(best) end
                end
                if Config.AutoEquipBestRod and pData:FindFirstChild("FishingRodInventory") and Events:FindFirstChild("EquipFishingRod") then
                    local best, bp = nil, -1
                    for _, r in ipairs(allRods) do
                        local f = pData.FishingRodInventory:FindFirstChild(r.name)
                        if f and f:FindFirstChild("Owned") and f.Owned.Value and r.power > bp then bp = r.power; best = r.name end
                    end
                    if best and pData.FishingRod.Value ~= best then Events.EquipFishingRod:InvokeServer(best) end
                end
                if Config.AutoEquipBestOrb and pData:FindFirstChild("Orb") and Events:FindFirstChild("EquipOrb") then
                    local orbs = pData.Orb:GetChildren(); if #orbs > 0 then Events.EquipOrb:InvokeServer(orbs[#orbs].Name) end
                end
            end

            if Config.AutoPrayGodSpirit and (now - lastGodTime >= 3.0) and Workspace:FindFirstChild("NPC") then
                local sp = Workspace.NPC:FindFirstChild("Spirit") or Workspace.NPC:FindFirstChild("God")
                if sp then for _, d in ipairs(sp:GetDescendants()) do if d:IsA("ProximityPrompt") then TriggerPrompt(d); lastGodTime = now end end end
            end
if Config.AutoTicketQuest and (now - lastQuestTime >= 3.0) then 
    pcall(function()
        local npc = workspace:FindFirstChild("NPC")
        local func = npc and npc:FindFirstChild("Function")
        local questGiver = func and func:FindFirstChild("Ticket Quest Giver")
        
        if questGiver then
            local isHard = (Config.TicketDifficulty == "Hard")
            local args = {
                "Ticket Quest Giver",
                isHard and 2 or 1, 
                isHard and "HardAcceptQuest" or "EasyAcceptQuest",
                {
                    questGiver,
                    "Ticket Quest"
                }
            }
            Events.ChooseDialogueOption:FireServer(unpack(args))
        end
    end)
    lastQuestTime = now 
end
if Config.AutoClaimDaily and (now - lastDailyTime >= 2.0) then for i=1,7 do Events.DailyReward:FireServer(i) end lastDailyTime = now end
            if Config.AutoGacha and (now - lastGachaTime >= 1.5) then Events.Gacha:FireServer(Config.GachaBanner, Config.GachaPullsPerAction); lastGachaTime = now end
            if Config.AutoCraftBait and (now - lastCraftTime >= 2.0) then Events.CraftBait:FireServer(Config.CraftBaitName, Config.CraftAmount); lastCraftTime = now end
            if Config.AutoBuyBait and (now - lastBuyTime >= Config.BuyBaitDelay) then Events.BuyBait:FireServer(Config.BuyBaitName, Config.BuyBaitAmount); lastBuyTime = now end
            if Config.OctoAutoMinigame and (now - lastOctoTime >= 0.15) then Events.RhythmHit:FireServer(true, 100); lastOctoTime = now end

            if Config.Fullbright then Lighting.Brightness = 2.5; Lighting.ClockTime = 14; Lighting.FogEnd = 1000000; Lighting.GlobalShadows = false end
            if Config.NoFog then Lighting.FogEnd = 1000000; Lighting.FogStart = 1000000; local a = Lighting:FindFirstChildWhichIsA("Atmosphere"); if a then a.Density = 0; a.Haze = 0; a.Glare = 0 end; for _, d in ipairs(Camera:GetDescendants()) do if d:IsA("ParticleEmitter") then d.Enabled = false end end end
            if Config.PerformanceMode then Lighting.GlobalShadows = false end
            if Config.HideGameUI then if pg:FindFirstChild("MainGui") then pg.MainGui.Enabled = false end if pg:FindFirstChild("Fisher_GUI") then pg.Fisher_GUI.Enabled = false end end

            for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer and p.Character and Config.ESP_Players then AddESP(p.Character, p.DisplayName, "Players", Color3.fromRGB(168, 85, 247), "👤") end end
            if Config.ESP_Boss and Workspace:FindFirstChild("BossSetUp") then for _, b in ipairs(Workspace.BossSetUp:GetChildren()) do AddESP(b, "Boss", "Boss", Color3.fromRGB(248, 113, 113), "👹") end end
            if Config.ESP_GodSpirit and Workspace:FindFirstChild("NPC") then local sp = Workspace.NPC:FindFirstChild("Spirit") or Workspace.NPC:FindFirstChild("God"); if sp then AddESP(sp, "神灵", "GodSpirit", Color3.fromRGB(52, 211, 153), "⛩️") end end
            if Config.ESP_SecretRod and Workspace:FindFirstChild("SecretRod") then for _, r in ipairs(Workspace.SecretRod:GetChildren()) do AddESP(r, r.Name, "SecretRod", Color3.fromRGB(250, 204, 21), "🌟") end end
            if Config.ESP_Boats and Workspace:FindFirstChild("Boat") then for _, b in ipairs(Workspace.Boat:GetChildren()) do AddESP(b, b.Name, "Boats", Color3.fromRGB(96, 165, 250), "⛵") end end
            if Config.ESP_Maoshan and Workspace:FindFirstChild("NPC") then 
    local funcFolder = Workspace.NPC:FindFirstChild("Function")
    if funcFolder then
        local maoshan = funcFolder:FindFirstChild("Maoshan")
        if maoshan then
            AddESP(maoshan, "茅山", "Maoshan", Color3.fromRGB(216, 160, 255), "✨")
        end
    end
end
            if Config.ESP_Taoist and Workspace:FindFirstChild("NPC") then 
    local funcFolder = Workspace.NPC:FindFirstChild("Function")
    if funcFolder then
        local taoist = funcFolder:FindFirstChild("Taoist")
        if taoist then
            AddESP(taoist, "小道士", "Taoist", Color3.fromRGB(251, 146, 60), "📜")
        end
    end
end

            for i = #activeESP, 1, -1 do
                local data = activeESP[i]
                if not data.gui or not data.gui.Parent or not Config["ESP_" .. data.cat] then
                    if data.gui and data.gui.Parent then data.gui:Destroy() end
                    table.remove(activeESP, i)
                end
            end
        end)
    end)
    
    local T_Fish = Window:Tab({ Title = "钓鱼与装备" })
    local T_Boss = Window:Tab({ Title = "神灵与Boss" })
    local T_BossGame = Window:Tab({ Title = "Boss小游戏" })
    local T_Quest = Window:Tab({ Title = "商店与任务" })
    local T_TP = Window:Tab({ Title = "全图传送" })
    local T_NPC = Window:Tab({ Title = "NPC传送" })
    local T_Vis = Window:Tab({ Title = "视觉与移动" })

    T_Vis:Section({ Title = "系统防护 (纯被动)" })
    local antiAfkPara = T_Vis:Paragraph({ Title = "反挂机状态:", Desc = "检测中..." })
    task.spawn(function()
        while task.wait(1) do
            pcall(function()
                if isAntiAfkActive then
                    antiAfkPara:SetDesc("🟢 已成功切断挂机检测 (无法关闭)")
                else
                    antiAfkPara:SetDesc("🔴 切断失败 (可能被游戏保护)")
                end
            end)
        end
    end)

    T_Fish:Section({ Title = "核心自动化" })
    T_Fish:Toggle({ Title = "自动抛竿", Default = Config.AutoCast, Callback = function(v) Config.AutoCast = v end })
    T_Fish:Slider({ Title = "抛竿延迟", Min = 0.5, Max = 5.0, Default = 1.0, Callback = function(v) Config.CastDelay = v end })
    T_Fish:Toggle({ Title = "完美锚定条 (防断线)", Default = Config.AnchorBar, Callback = function(v) Config.AnchorBar = v end })
    T_Fish:Toggle({ Title = "自动猛击", Default = Config.AutoSlam, Callback = function(v) Config.AutoSlam = v end })
    T_Fish:Toggle({ Title = "自动充能", Default = Config.AutoCharge, Callback = function(v) Config.AutoCharge = v end })
    T_Fish:Toggle({ Title = "章鱼Boss节奏", Default = Config.OctoAutoMinigame, Callback = function(v) Config.OctoAutoMinigame = v end })

    T_Fish:Section({ Title = "自动技能序列" })
local skPara = T_Fish:Paragraph({ Title = "当前序列", Desc = "Z" })

local function UpdateSkillDisplay()
    if #Config.SkillSequence == 0 then
        skPara:SetDesc("空")
    else
        local text = Config.SkillSequence[1]
        for i = 2, #Config.SkillSequence do
            text = text .. " -> " .. Config.SkillSequence[i]
        end
        skPara:SetDesc(text)
    end
end

T_Fish:Button({ Title = "清空", Callback = function()
    Config.SkillSequence = {}
    currentSkillIndex = 1
    UpdateSkillDisplay()
end })

T_Fish:Toggle({ Title = "开启自动放技能", Default = Config.AutoSkills, Callback = function(v) Config.AutoSkills = v end })

local function AddSk(s)
    if table.find(Config.SkillSequence, s) then
        return
    end
    table.insert(Config.SkillSequence, s)
    UpdateSkillDisplay()
end

T_Fish:Button({ Title = "加 Z", Callback = function() AddSk("Z") end })
T_Fish:Button({ Title = "加 X", Callback = function() AddSk("X") end })
T_Fish:Button({ Title = "加 C", Callback = function() AddSk("C") end })
T_Fish:Button({ Title = "加 V", Callback = function() AddSk("V") end })

    T_Fish:Section({ Title = "经济与智能装备" })
    T_Fish:Toggle({ Title = "自动卖鱼", Default = Config.AutoSell, Callback = function(v) Config.AutoSell = v end })
    T_Fish:Slider({ Title = "卖鱼间隔", Min = 10, Max = 300, Default = 30, Callback = function(v) Config.SellInterval = v end })
    T_Fish:Toggle({ Title = "自动收藏保护", Default = Config.AutoFavouriteFish, Callback = function(v) Config.AutoFavouriteFish = v end })
    T_Fish:Dropdown({ Title = "收藏鱼种", Values = {"巨型虎鱼","穿天龟","黄金守护鱼","深红电鳗","冰霜王鱼","升华鲈鱼"}, Value = "巨型虎鱼", Callback = function(v) Config.FavouriteFishName = GetEnglish(FishMap, v) end })
    T_Fish:Toggle({ Title = "材料收集模式", Default = Config.MaterialFarming, Callback = function(v) Config.MaterialFarming = v end })
    T_Fish:Toggle({ Title = "自动最佳鱼饵", Default = Config.AutoEquipBestBait, Callback = function(v) Config.AutoEquipBestBait = v end })
    T_Fish:Toggle({ Title = "自动最佳鱼竿", Default = Config.AutoEquipBestRod, Callback = function(v) Config.AutoEquipBestRod = v end })
    T_Fish:Toggle({ Title = "自动最佳宝珠", Default = Config.AutoEquipBestOrb, Callback = function(v) Config.AutoEquipBestOrb = v end })
    T_Fish:Dropdown({ Title = "方案1鱼竿", Values = {"木制鱼竿","竹制鱼竿","铁钩鱼竿","钢制鱼竿","附魔钢制","合金鱼竿","翡翠鱼竿","血火鱼竿","暗影鱼竿","三重钢制","黄金鱼竿","大师钢制","大师黄金","钢脊鱼竿","炼狱鱼竿","金脊鱼竿","铂金脊鱼竿","钻石脊鱼竿","重力钢鱼竿","金色重力","炼狱重力","冰晶重力","雷棘鱼竿","星光鱼竿"}, Value = "木制鱼竿", Callback = function(v) Config.Loadout1_Rod = GetEnglish(RodMap, v) end })
    T_Fish:Dropdown({ Title = "方案1鱼饵", Values = {"基础鱼饵","粗制鱼饵","腐化精华","精英鱼饵","先祖鱼饵","无名鱼饵"}, Value = "基础鱼饵", Callback = function(v) Config.Loadout1_Bait = GetEnglish(BaitMap, v) end })
    T_Fish:Button({ Title = "装备方案1", Callback = function() Events.EquipFishingRod:InvokeServer(Config.Loadout1_Rod); Events.EquipBait:InvokeServer(Config.Loadout1_Bait) end })

    T_Boss:Section({ Title = "神灵" })
    T_Boss:Toggle({ Title = "自动祈祷", Default = Config.AutoPrayGodSpirit, Callback = function(v) Config.AutoPrayGodSpirit = v end })
    T_Boss:Button({ Title = "前往祭坛", Callback = function() TeleportTo(Vector3.new(1245.7, 19.3, -133.4)) end })
    T_Boss:Button({ Title = "跳服找神灵", Callback = function() pcall(function() local d = HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Desc&limit=100")); for _,s in ipairs(d.data) do if s.playing < s.maxPlayers and s.id ~= game.JobId then TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer) break end end end) end })
    T_Boss:Section({ Title = "Boss" })
    T_Boss:Button({ Title = "章鱼Boss", Callback = function() TeleportTo(Vector3.new(1608.2, 5.0, -218.3)) end })
    T_Boss:Button({ Title = "渔夫之地", Callback = function() TeleportTo(Vector3.new(112.5, -330.0, -30.8)) end })
    T_Boss:Button({ Title = "Enzo", Callback = function() TeleportTo(Vector3.new(-115.3, 9.2, 1349.5)) end })

    T_Quest:Section({ Title = "任务与奖励" })
    T_Quest:Toggle({ Title = "自动票据", Default = Config.AutoTicketQuest, Callback = function(v) Config.AutoTicketQuest = v end })
    T_Quest:Dropdown({ Title = "难度", Values = {"简单", "困难"}, Value = "简单", Callback = function(v) Config.TicketDifficulty = (v == "简单" and "Easy" or "Hard") end })
    T_Quest:Toggle({ Title = "自动每日", Default = Config.AutoClaimDaily, Callback = function(v) Config.AutoClaimDaily = v end })
    T_Quest:Button({ Title = "一键兑换码", Callback = function() for _, c in ipairs({"33MVisits","32MVisits","31MVisits","30MVisits","Taiji","49KLikes","48KLikes","47KLikes","46KLikes","13KActives","HWF","RELEASE"}) do Events.RedeemCode:FireServer(c) task.wait(0.2) end end })
    T_Quest:Section({ Title = "商店与扭蛋" })
    T_Quest:Toggle({ Title = "自动扭蛋", Default = Config.AutoGacha, Callback = function(v) Config.AutoGacha = v end })
    T_Quest:Dropdown({ Title = "制作鱼饵", Values = {"无名鱼饵", "冰霜鱼饵", "彩虹鱼饵"}, Value = "无名鱼饵", Callback = function(v) Config.CraftBaitName = GetEnglish(BaitMap, v) end })
    T_Quest:Toggle({ Title = "自动制作", Default = Config.AutoCraftBait, Callback = function(v) Config.AutoCraftBait = v end })
    T_Quest:Dropdown({ Title = "购买鱼饵", Values = {"先祖鱼饵","精英鱼饵","腐化精华","粗制鱼饵","基础鱼饵"}, Value = "先祖鱼饵", Callback = function(v) Config.BuyBaitName = GetEnglish(BaitMap, v) end })
    T_Quest:Toggle({ Title = "自动购买", Default = Config.AutoBuyBait, Callback = function(v) Config.AutoBuyBait = v end })

    T_TP:Section({ Title = "海岛传送" })
for _, v in ipairs({
    {"[1] 起始岛", Vector3.new(-200.7, 11.1, 35.9)},
    {"[2] 竹岛", Vector3.new(-1223, 7.3, -24.1)},
    {"[3] 辐射岛", Vector3.new(65.5, 8.8, 1181.3)},
    {"[4] 主权岛", Vector3.new(-1276.4, 8.8, 1239.7)},
    {"[5] 鲈鱼岛", Vector3.new(-62, 11.9, -1321.4)},
    {"[6] 冰霜岛", Vector3.new(-1366, 11.9, -1495.4)},
    {"[7] 椰子岛", Vector3.new(1493.6, 9.1, -1430.6)},
    {"[8] 琥珀岛", Vector3.new(1259.4, 9.1, 1401.5)},
    {"[9] 战场岛", Vector3.new(1393.5, 11.3, 169.6)},
    {"[10] 迷雾岛", Vector3.new(2660.2, 8.8, -86.7)},
    {"[11] 世界岛", Vector3.new(-2408.7, 7.6, -205.2)},
    {"[12] 天气岛", Vector3.new(-2899.4, 6.8, 1234.5)},
    {"[13] 神秘珊瑚岛", Vector3.new(-2602.2, 9.3, -1287.9)}
}) do
    T_TP:Button({ Title = v[1], Callback = function() TeleportTo(v[2]) end })
end

    T_Vis:Section({ Title = "透视功能" })
    T_Vis:Toggle({ Title = "神灵透视", Default = Config.ESP_GodSpirit, Callback = function(v) Config.ESP_GodSpirit = v end })
    T_Vis:Toggle({ Title = "秘密鱼竿透视", Default = Config.ESP_SecretRod, Callback = function(v) Config.ESP_SecretRod = v end })
    T_Vis:Toggle({ Title = "船只透视", Default = Config.ESP_Boats, Callback = function(v) Config.ESP_Boats = v end })
    T_Vis:Toggle({ Title = "茅山透视", Default = Config.ESP_Maoshan, Callback = function(v) Config.ESP_Maoshan = v end })
    T_Vis:Toggle({ Title = "道士透视", Default = Config.ESP_Taoist, Callback = function(v) Config.ESP_Taoist = v end })
    T_Vis:Toggle({ Title = "Boss透视", Default = Config.ESP_Boss, Callback = function(v) Config.ESP_Boss = v end })
    T_Vis:Toggle({ Title = "玩家透视", Default = Config.ESP_Players, Callback = function(v) Config.ESP_Players = v end })

    T_Vis:Section({ Title = "环境与画面" })
    T_Vis:Toggle({ Title = "全亮无雾", Default = Config.Fullbright, Callback = function(v) Config.Fullbright = v end })
    T_Vis:Toggle({ Title = "无雾天气", Default = Config.NoFog, Callback = function(v) Config.NoFog = v end })
    T_Vis:Toggle({ Title = "低画质性能", Default = Config.PerformanceMode, Callback = function(v) Config.PerformanceMode = v end })
    T_Vis:Toggle({ Title = "隐藏游戏UI", Default = Config.HideGameUI, Callback = function(v) Config.HideGameUI = v end })

    T_Vis:Section({ Title = "玩家功能" })
    local plrDrop
    local function RebuildPlayerDrop()
        if plrDrop and plrDrop.Row and plrDrop.Row.Parent then plrDrop.Row:Destroy() end
        local l = {}
        for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer then table.insert(l, p.Name) end end
        if #l == 0 then table.insert(l, "无其他玩家") end
        plrDrop = T_Vis:Dropdown({ Title = "选择玩家", Values = l, Value = "", Callback = function(v) Config.TargetPlayer = v end })
    end
    RebuildPlayerDrop()
    T_Vis:Button({ Title = "手动刷新", Callback = function() RebuildPlayerDrop() end })
    T_Vis:Button({ Title = "传送到玩家", Callback = function()
        local name = Config.TargetPlayer
        if not name then return end
        local t = Players:FindFirstChild(name)
        if t and t.Character and t.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CFrame = t.Character.HumanoidRootPart.CFrame + Vector3.new(0,3,0)
        end
    end })

    T_Vis:Section({ Title = "移动" })
    T_Vis:Toggle({ Title = "加速", Default = Config.WalkSpeedEnabled, Callback = function(v) Config.WalkSpeedEnabled = v end })
    T_Vis:Slider({ Title = "速度", Min = 16, Max = 120, Default = 16, Callback = function(v) Config.WalkSpeedValue = v end })
    T_Vis:Button({ Title = "开启远程飞行", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/385j8888/ZOUMAGUIX/refs/heads/main/%E9%A3%9E%E8%A1%8C%E8%84%9A%E6%9C%ACV3(%E5%85%A8%E6%B8%B8%E6%88%8F%E9%80%9A%E7%94%A8).txt"))() end })
    T_Vis:Toggle({ Title = "穿墙", Default = Config.Noclip, Callback = function(v) Config.Noclip = v end })
    T_Vis:Toggle({ Title = "水上行走", Default = Config.WalkOnWater, Callback = function(v) Config.WalkOnWater = v end })
    local AutoDragonGame = false
T_BossGame:Toggle({ Title = "自动龙钓海小游戏", Default = false, Callback = function(v) AutoDragonGame = v end })

local lastDragonHit = 0
RunService.Heartbeat:Connect(function()
    if not AutoDragonGame then return end
    local now = os.clock()
    if now - lastDragonHit < 0.1 then return end

    pcall(function()
        local pg = LocalPlayer.PlayerGui
        for _, gui in ipairs(pg:GetChildren()) do
            if gui.Enabled then
                for _, v in ipairs(gui:GetDescendants()) do
                    if v:IsA("TextButton") or v:IsA("ImageButton") then
                        local isWhite = false
                        if v.BackgroundColor3.R > 0.7 and v.BackgroundColor3.G > 0.7 and v.BackgroundColor3.B > 0.7 then
                            isWhite = true
                        elseif v.ImageColor3.R > 0.7 and v.ImageColor3.G > 0.7 and v.ImageColor3.B > 0.7 then
                            isWhite = true
                        elseif v.Name:lower():find("white") then
                            isWhite = true
                        end

                        if isWhite then
                            local indexStr = v.Name:match("%d+")
                            local indexNum = tonumber(indexStr) or v.LayoutOrder
                            
                            if indexNum and indexNum > 0 then
                                game:GetService("ReplicatedStorage"):WaitForChild("Events"):WaitForChild("BossPhase2Action"):FireServer({Index = indexNum, Hit = true})
                                lastDragonHit = now
                                break
                            end
                        end
                    end
                end
            end
        end
    end)
end)
    local function SafeTeleport(npcModel, npcName)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then 
        Notify({ Title = "传送失败", Content = "你的角色未加载", Duration = 3 })
        return 
    end
    
    if npcModel then
        local nRoot = npcModel:FindFirstChild("HumanoidRootPart") or npcModel:FindFirstChildWhichIsA("BasePart")
        if nRoot then
            root.CFrame = nRoot.CFrame + Vector3.new(0, 3, 0)
            Notify({ Title = "传送成功", Content = "已传送至 " .. npcName .. " 身边", Duration = 2 })
        else
            Notify({ Title = "传送失败", Content = "找到了 " .. npcName .. "，但未加载出实体", Duration = 3 })
        end
    else
        Notify({ Title = "传送失败", Content = "当前地图没有刷新 " .. npcName, Duration = 3 })
    end
end

T_NPC:Section({ Title = "常用 NPC" })
T_NPC:Button({ Title = "传送至 卖鱼商人 (娜娜)", Callback = function()
    SafeTeleport(workspace:FindFirstChild("NPC") and workspace.NPC:FindFirstChild("SellFish") and workspace.NPC.SellFish:FindFirstChild("Nana"), "卖鱼商人")
end })
T_NPC:Button({ Title = "传送至 表哥 (出生点)", Callback = function()
    SafeTeleport(workspace:FindFirstChild("NPC") and workspace.NPC:FindFirstChild("SetSpawn") and workspace.NPC.SetSpawn:FindFirstChild("Biao Ge"), "表哥")
end })

T_NPC:Section({ Title = "随机任务 NPC" })
T_NPC:Button({ Title = "传送至 小道士", Callback = function()
    SafeTeleport(workspace:FindFirstChild("NPC") and workspace.NPC:FindFirstChild("Function") and workspace.NPC.Function:FindFirstChild("Taoist"), "小道士")
end })
T_NPC:Button({ Title = "传送至 茅山", Callback = function()
    SafeTeleport(workspace:FindFirstChild("NPC") and workspace.NPC:FindFirstChild("Function") and workspace.NPC.Function:FindFirstChild("Maoshan"), "茅山")
end })
T_NPC:Button({ Title = "传送至 票据任务发布者", Callback = function()
    SafeTeleport(workspace:FindFirstChild("NPC") and workspace.NPC:FindFirstChild("Function") and workspace.NPC.Function:FindFirstChild("Ticket Quest Giver"), "票据任务发布者")
end })

T_NPC:Section({ Title = "Boss 传送" })
T_NPC:Button({ Title = "传送至 Enzo", Callback = function()
    SafeTeleport(workspace:FindFirstChild("NPC") and workspace.NPC:FindFirstChild("Boss") and workspace.NPC.Boss:FindFirstChild("Enzo"), "Enzo")
end })
T_NPC:Button({ Title = "传送至 龙钓海", Callback = function()
    SafeTeleport(workspace:FindFirstChild("NPC") and workspace.NPC:FindFirstChild("Boss") and workspace.NPC.Boss:FindFirstChild("Long Diaohai"), "龙钓海")
end })

T_NPC:Section({ Title = "船只 传送" })
T_NPC:Button({ Title = "传送至 船长", Callback = function()
    SafeTeleport(workspace:FindFirstChild("NPC") and workspace.NPC:FindFirstChild("SpawnBoat") and workspace.NPC.SpawnBoat:FindFirstChild("Captain"), "船长")
end })

-- 自动生成 初心号 1 到 11
for i = 1, 11 do
    T_NPC:Button({ Title = "传送至 初心号 " .. i, Callback = function()
        SafeTeleport(workspace:FindFirstChild("NPC") and workspace.NPC:FindFirstChild("SpawnBoat") and workspace.NPC.SpawnBoat:FindFirstChild("Chu Xin " .. i), "初心号 " .. i)
    end })
end
end, function(e)
    return e .. "\n" .. debug.traceback()
end)
if not success then
    if ShowError then
        ShowError(err)
    else
        error(err)
    end
end