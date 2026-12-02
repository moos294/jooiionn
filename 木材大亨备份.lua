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
    AutoCast = false, CastDelay = 1.0, AnchorBar = true, AutoSlam = true, AutoCharge = true, AutoSkills = false,
    SkillSequence = {"Z"},
    AutoEquipBestBait = false, AutoEquipBestRod = false, AutoEquipBestOrb = false,
    AutoSell = false, SellInterval = 30, AutoFavouriteFish = false, MaterialFarming = false,
    OctoAutoMinigame = false, AutoPrayGodSpirit = false,
    AutoTicketQuest = false, TicketDifficulty = "Easy", AutoClaimDaily = false,
    AutoCraftBait = false, CraftBaitName = "Nameless Bait", CraftAmount = 1,
    AutoBuyBait = false, BuyBaitName = "Ancestral Bait", BuyBaitAmount = 5, BuyBaitDelay = 1.0,
    AutoGacha = false, GachaBanner = "Taiji Banner",
    WalkSpeedEnabled = false, WalkSpeedValue = 16, Noclip = false, WalkOnWater = false,
    ESP_GodSpirit = false, ESP_SecretRod = false, ESP_Boss = false, ESP_Players = false, FishRedRing = true, Fullbright = false
}

local RodMap = {
    ["木制鱼竿"] = "Wooden Rod", ["竹制鱼竿"] = "Bamboo Rod", ["铁钩鱼竿"] = "Iron Hook Rod", ["钢制鱼竿"] = "Steel Rod",
    ["附魔钢制"] = "Enchanted Steel Rod", ["合金鱼竿"] = "Alloy Rod", ["翡翠鱼竿"] = "Emerald Rod", ["血火鱼竿"] = "Bloodfire Rod",
    ["暗影鱼竿"] = "Shadow Rod", ["三重钢制"] = "Triple Steel Rod", ["黄金鱼竿"] = "Golden Rod", ["大师钢制"] = "Grandmaster Steel Rod",
    ["大师黄金"] = "Grandmaster Golden Rod", ["钢脊鱼竿"] = "Steel Spine Rod", ["炼狱鱼竿"] = "Inferno Rod", ["金脊鱼竿"] = "Golden Spine Rod",
    ["铂金脊鱼竿"] = "Platinum Spine Rod", ["钻石脊鱼竿"] = "Diamond Spine Rod", ["重力钢鱼竿"] = "Gravisteel Rod", ["金色重力"] = "Auric Gravity Rod",
    ["炼狱重力"] = "Inferno Gravity Rod", ["冰晶重力"] = "Cryo Gravity Rod", ["雷棘鱼竿"] = "Thunder Thorn Rod", ["星光鱼竿"] = "Starlight Rod"
}

local BaitMap = {
    ["基础鱼饵"] = "Basic Bait", ["粗制鱼饵"] = "Crude Mash Bait", ["腐化精华"] = "Corrupted Essence Bait",
    ["精英鱼饵"] = "Elite Bait", ["先祖鱼饵"] = "Ancestral Bait", ["无名鱼饵"] = "Nameless Bait",
    ["冰霜鱼饵"] = "Frost Bait", ["彩虹鱼饵"] = "Rainbow Bait"
}

local function GetEnglish(map, cn) return map[cn] or cn end

-- 原版 100% 的 Hook 拦截
if hookmetamethod and newcclosure then
    local fmRemote = Events and Events:FindFirstChild("FishingMinigame")
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if (self == fmRemote or (typeof(self) == "Instance" and self.Name == "FishingMinigame")) and method == "FireServer" and not checkcaller() then
            if isRunning and Config and Config.AnchorBar then
                local args = {...}
                local action = tostring(args[1])
                if action == "Out of bar" or action == "Out of bar (overpull)" or action:find("Out of bar") then
                    return oldNamecall(self, "In bar", unpack(args, 2))
                end
            end
        end
        return oldNamecall(self, ...)
    end))
end

local espFolder = Instance.new("Folder", Workspace); espFolder.Name = "FengCunESP"
local activeESP = {}
local function AddESP(instance, name, espCategory, color, icon)
    if not instance or activeESP[instance] then return end
    local part = instance:IsA("BasePart") and instance or instance:FindFirstChildWhichIsA("BasePart")
    if not part then return end
    local bb = Instance.new("BillboardGui", espFolder); bb.Size = UDim2.new(0, 150, 0, 24); bb.AlwaysOnTop = true; bb.Adornee = part
    local lbl = Instance.new("TextLabel", bb); lbl.Size = UDim2.new(1, 0, 1, 0); lbl.BackgroundTransparency = 0.2; lbl.BackgroundColor3 = Color3.fromRGB(15,12,22); lbl.TextColor3 = color or Color3.new(1,1,1); lbl.TextStrokeTransparency = 0; lbl.TextSize = 12
    Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 4)
    activeESP[instance] = {gui = bb, label = lbl, part = part, espCategory = espCategory, name = name, icon = icon or ""}
end

local waterPlatform = Instance.new("Part", Workspace); waterPlatform.Size = Vector3.new(60, 2, 60); waterPlatform.Anchored = true; waterPlatform.CanCollide = false; waterPlatform.Transparency = 1
local lastCastTime, lastSellTime, lastProgTime, lastSkillTime = 0, 0, 0, 0

-- 【原版还原】RenderStepped 极高频锁 UI 渲染
table.insert(activeConnections, RunService.RenderStepped:Connect(function()
    if not isRunning then return end
    pcall(function()
        if Config.AnchorBar then
            local pg = LocalPlayer:FindFirstChild("PlayerGui")
            if pg and pg:FindFirstChild("MainGui") and pg.MainGui:FindFirstChild("Fishing") and pg.MainGui.Fishing.Visible then
                local fUI = pg.MainGui.Fishing
                local barFrame = fUI:FindFirstChild("BarFrame")
                if barFrame and barFrame:FindFirstChild("Bar") then
                    barFrame.Bar.Position = UDim2.new(0.5, 0, 0.5, 0)
                end
                local bossBar = fUI:FindFirstChild("BossFightBar")
                if bossBar and bossBar.Visible and bossBar:FindFirstChild("Bar") and bossBar:FindFirstChild("Hitbox") then
                    bossBar.Bar.Position = bossBar.Hitbox.Position
                end
                local hpPlayer = fUI:FindFirstChild("HPPlayer")
                if hpPlayer and hpPlayer:FindFirstChild("ProgressionBar") then
                    local pBar = hpPlayer.ProgressionBar
                    if pBar:FindFirstChild("Bar") then pBar.Bar.Size = UDim2.new(1, 0, 1, 0) end
                end
                if fUI:FindFirstChild("PerfectButton") and fUI.PerfectButton.Visible then if Events:FindFirstChild("Slam") then Events.Slam:FireServer("Perfect") end end
                if fUI:FindFirstChild("Charge") and fUI.Charge.Visible then if Events:FindFirstChild("Charge") then Events.Charge:FireServer(100) end end
            end
        end
    end)
end))

-- 【原版还原】Heartbeat 核心逻辑（带 TweenPosition）
table.insert(activeConnections, RunService.Heartbeat:Connect(function(dt)
    if not isRunning then return end
    pcall(function()
        local char = LocalPlayer.Character; local root = char and char:FindFirstChild("HumanoidRootPart"); local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not root or not hum then return end
        local now = tick(); local pg = LocalPlayer.PlayerGui; local pData = ReplicatedStorage:FindFirstChild("Data") and ReplicatedStorage.Data:FindFirstChild(LocalPlayer.UserId)
        
        if Config.WalkSpeedEnabled then hum.WalkSpeed = Config.WalkSpeedValue end
        if Config.Noclip then for _, v in ipairs(char:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = false end end end
        if Config.WalkOnWater then waterPlatform.CFrame = CFrame.new(root.Position.X, 0, root.Position.Z); waterPlatform.CanCollide = (root.Position.Y >= -1) else waterPlatform.CanCollide = false end

        local isFishing = char:GetAttribute("Fishing") == true
        local isMinigame = char:GetAttribute("Minigame") == true or (pg and pg:FindFirstChild("MainGui") and pg.MainGui:FindFirstChild("Fishing") and pg.MainGui.Fishing.Visible)
        local isCD = char:GetAttribute("CDForTheNextThrow") == true
        local isSwimming = char:GetAttribute("Swimming") == true

        if isMinigame then
            local fUI = pg and pg:FindFirstChild("MainGui") and pg.MainGui:FindFirstChild("Fishing")
            if fUI and fUI.Visible then
                if Config.AnchorBar then
                    local barFrame = fUI:FindFirstChild("BarFrame")
                    if barFrame and barFrame:FindFirstChild("Bar") then
                        -- 原版最核心的 Tween 强锁
                        barFrame.Bar:TweenPosition(UDim2.new(0.5, 0, 0.5, 0), Enum.EasingDirection.InOut, Enum.EasingStyle.Linear, 0, true)
                        barFrame.Bar.Position = UDim2.new(0.5, 0, 0.5, 0)
                    end
                end
                -- 技能队列去重释放
                if Config.AutoSkills and #Config.SkillSequence > 0 and (now - lastSkillTime >= 0.2) then
                    for _, sk in ipairs(Config.SkillSequence) do
                        if Events:FindFirstChild("UseSkill") then Events.UseSkill:FireServer(sk) end
                        if Events:FindFirstChild("TriggerMinigameSkill") then Events.TriggerMinigameSkill:FireServer(sk) end
                        task.wait(0.05)
                    end
                    lastSkillTime = now
                end
                if Config.AnchorBar and (now - lastProgTime >= 0.08) then
                    if Events and Events:FindFirstChild("UpdateFishProgression") then Events.UpdateFishProgression:FireServer() end
                    lastProgTime = now
                end
            end
        elseif isFishing then
            lastCastTime = now
        else
            if Config.AutoCast and not isCD and not isSwimming and (now - lastCastTime >= Config.CastDelay) then
                Events.Fishing:FireServer(root.CFrame); lastCastTime = now
            end
            if Config.AutoSell and (now - lastSellTime >= Config.SellInterval) then Events.SellFish:FireServer("All"); lastSellTime = now end
        end

        if Config.Fullbright then Lighting.Brightness = 2.5; Lighting.ClockTime = 14; Lighting.FogEnd = 1000000; Lighting.GlobalShadows = false; Lighting.Ambient = Color3.fromRGB(180, 180, 180); Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180) end
        for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer and p.Character then AddESP(p.Character, p.DisplayName, "Players", Color3.fromRGB(168, 85, 247), "👤") end end
        if Workspace:FindFirstChild("BossSetUp") then for _, b in ipairs(Workspace.BossSetUp:GetChildren()) do AddESP(b, "Boss", "Boss", Color3.fromRGB(248, 113, 113), "👹") end end
        if Workspace:FindFirstChild("NPC") then local sp = Workspace.NPC:FindFirstChild("Spirit") or Workspace.NPC:FindFirstChild("God"); if sp then AddESP(sp, "神灵", "GodSpirit", Color3.fromRGB(52, 211, 153), "⛩️") end end
        for inst, data in pairs(activeESP) do if not inst.Parent then data.gui:Destroy(); activeESP[inst] = nil else data.gui.Enabled = Config["ESP_" .. data.espCategory] end end
    end)
end))
local Window = WindUI:CreateWindow({ Title = "封存重型钓鱼", Author = "封存", Folder = "FengCunFishing", Size = UDim2.fromOffset(650, 500), Theme = "Dark" })

local TabFishing = Window:Tab({ Title = "钓鱼主控", Icon = "fish" })
local TabBoss = Window:Tab({ Title = "Boss与神灵", Icon = "skull" })
local TabQuests = Window:Tab({ Title = "任务与商店", Icon = "shopping-cart" })
local TabTeleports = Window:Tab({ Title = "全图传送", Icon = "map-pin" })
local TabVisuals = Window:Tab({ Title = "视觉与移动", Icon = "eye" })

TabFishing:Section({ Title = "核心自动化" })
TabFishing:Toggle({ Title = "自动抛竿", Default = Config.AutoCast, Callback = function(v) Config.AutoCast = v end })
TabFishing:Slider({ Title = "抛竿延迟 (秒)", Value = { Min = 0.5, Max = 5.0, Default = 1.0 }, Callback = function(v) Config.CastDelay = v end })
TabFishing:Toggle({ Title = "强制完美锚定 (防断线)", Default = Config.AnchorBar, Callback = function(v) Config.AnchorBar = v end })
TabFishing:Toggle({ Title = "自动卖鱼", Default = Config.AutoSell, Callback = function(v) Config.AutoSell = v end })

TabFishing:Section({ Title = "自动技能 (点击加入序列)" })
local skillPara = TabFishing:Paragraph({ Title = "当前技能序列", Desc = "Z" })
local function UpdateSkillPara()
    if #Config.SkillSequence == 0 then
        skillPara:SetDesc("空")
    else
        skillPara:SetDesc(table.concat(Config.SkillSequence, " -> "))
    end
end

-- 将“清空”按钮移到段落旁边（通过Paragraph和Button配合）
TabFishing:Button({ Title = "清空序列", Callback = function()
    Config.SkillSequence = {}
    UpdateSkillPara()
end })

TabFishing:Toggle({ Title = "开启自动释放技能", Default = Config.AutoSkills, Callback = function(v) Config.AutoSkills = v end })

-- 去重添加逻辑
local function AddSkill(sk)
    if not table.find(Config.SkillSequence, sk) then
        table.insert(Config.SkillSequence, sk)
        UpdateSkillPara()
        WindUI:Notify({ Title = "技能", Content = "已添加 " .. sk, Duration = 1 })
    else
        WindUI:Notify({ Title = "提示", Content = sk .. " 已在序列中", Duration = 1 })
    end
end

TabFishing:Button({ Title = "添加 Z 技能", Callback = function() AddSkill("Z") end })
TabFishing:Button({ Title = "添加 X 技能", Callback = function() AddSkill("X") end })
TabFishing:Button({ Title = "添加 C 技能", Callback = function() AddSkill("C") end })
TabFishing:Button({ Title = "添加 V 技能", Callback = function() AddSkill("V") end })

TabFishing:Section({ Title = "方案管理" })
local L1Rod = TabFishing:Dropdown({ Title = "方案1：鱼竿", Values = {"木制鱼竿","竹制鱼竿","铁钩鱼竿","钢制鱼竿","附魔钢制","合金鱼竿","翡翠鱼竿","血火鱼竿","暗影鱼竿","三重钢制","黄金鱼竿","大师钢制","大师黄金","钢脊鱼竿","炼狱鱼竿","金脊鱼竿","铂金脊鱼竿","钻石脊鱼竿","重力钢鱼竿","金色重力","炼狱重力","冰晶重力","雷棘鱼竿","星光鱼竿"}, Value = "木制鱼竿", Callback = function(v) Config.Loadout1_Rod = GetEnglish(RodMap, v) end })
local L1Bait = TabFishing:Dropdown({ Title = "方案1：鱼饵", Values = {"基础鱼饵","粗制鱼饵","腐化精华","精英鱼饵","先祖鱼饵","无名鱼饵"}, Value = "基础鱼饵", Callback = function(v) Config.Loadout1_Bait = GetEnglish(BaitMap, v) end })
TabFishing:Button({ Title = "立即装备方案1", Callback = function()
    if Events:FindFirstChild("EquipFishingRod") then Events.EquipFishingRod:InvokeServer(Config.Loadout1_Rod) end
    if Events:FindFirstChild("EquipBait") then Events.EquipBait:InvokeServer(Config.Loadout1_Bait) end
    WindUI:Notify({ Title = "装备", Content = "已尝试装备方案1", Duration = 2 })
end })

TabBoss:Section({ Title = "神灵交互" })
TabBoss:Toggle({ Title = "自动祈祷神灵", Default = Config.AutoPrayGodSpirit, Callback = function(v) Config.AutoPrayGodSpirit = v end })
TabBoss:Button({ Title = "传送到神灵祭坛", Callback = function() local char = LocalPlayer.Character; if char then char.HumanoidRootPart.CFrame = CFrame.new(1245.7, 19.3, -133.4) end end })
TabBoss:Button({ Title = "跳服找神灵", Callback = function() pcall(function() local res = game:HttpGet("https://games.roblox.com/v1/games/"..game.PlaceId.."/servers/Public?sortOrder=Desc&limit=100"); local data = game:GetService("HttpService"):JSONDecode(res); for _,s in ipairs(data.data) do if s.playing < s.maxPlayers and s.id ~= game.JobId then game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer) break end end end) end })

TabBoss:Section({ Title = "Boss传送" })
TabBoss:Button({ Title = "传送到章鱼Boss", Callback = function() LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(1608.2, 5.0, -218.3) end })
TabBoss:Button({ Title = "传送到渔夫之地", Callback = function() LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(112.5, -330.0, -30.8) end })
TabBoss:Button({ Title = "传送到Enzo竞技场", Callback = function() LocalPlayer.Character.HumanoidRootPart.CFrame = CFrame.new(-115.3, 9.2, 1349.5) end })

TabQuests:Section({ Title = "任务与奖励" })
TabQuests:Toggle({ Title = "自动票据任务", Default = Config.AutoTicketQuest, Callback = function(v) Config.AutoTicketQuest = v end })
TabQuests:Dropdown({ Title = "任务难度", Values = {"简单", "困难"}, Value = "简单", Callback = function(v) Config.TicketDifficulty = (v == "简单" and "Easy" or "Hard") end })
TabQuests:Button({ Title = "一键兑换所有代码", Callback = function() local codes = {"33MVisits", "32MVisits", "31MVisits", "30MVisits", "Taiji", "49KLikes", "48KLikes", "47KLikes", "46KLikes", "13KActives", "HWF", "RELEASE"}; for _, c in ipairs(codes) do Events.RedeemCode:FireServer(c) task.wait(0.2) end end })

TabVisuals:Section({ Title = "透视与画面" })
TabVisuals:Toggle({ Title = "神灵透视", Default = Config.ESP_GodSpirit, Callback = function(v) Config.ESP_GodSpirit = v end })
TabVisuals:Toggle({ Title = "Boss透视", Default = Config.ESP_Boss, Callback = function(v) Config.ESP_Boss = v end })
TabVisuals:Toggle({ Title = "玩家透视", Default = Config.ESP_Players, Callback = function(v) Config.ESP_Players = v end })
TabVisuals:Toggle({ Title = "全亮无雾", Default = Config.Fullbright, Callback = function(v) Config.Fullbright = v end })

TabVisuals:Section({ Title = "移动" })
TabVisuals:Toggle({ Title = "步行加速", Default = Config.WalkSpeedEnabled, Callback = function(v) Config.WalkSpeedEnabled = v end })
TabVisuals:Slider({ Title = "速度数值", Value = { Min = 16, Max = 120, Default = 16 }, Callback = function(v) Config.WalkSpeedValue = v end })
TabVisuals:Button({ Title = "开启飞行 (远程加载)", Callback = function()
    loadstring(game:HttpGet("https://raw.githubusercontent.com/385j8888/ZOUMAGUIX/refs/heads/main/%E9%A3%9E%E8%A1%8C%E8%84%9A%E6%9C%ACV3(%E5%85%A8%E6%B8%B8%E6%88%8F%E9%80%9A%E7%94%A8).txt"))()
    WindUI:Notify({ Title = "飞行", Content = "正在加载远程飞行脚本...", Duration = 3 })
end })
TabVisuals:Toggle({ Title = "穿墙模式", Default = Config.Noclip, Callback = function(v) Config.Noclip = v end })
TabVisuals:Toggle({ Title = "水上行走", Default = Config.WalkOnWater, Callback = function(v) Config.WalkOnWater = v end })