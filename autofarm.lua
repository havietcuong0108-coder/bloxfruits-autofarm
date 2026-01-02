--========================================
-- BLOX FRUITS AUTO FARM FULL
-- Seliware Premium Compatible
-- No HttpGet / No loadstring
--========================================

-- SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")

-- PLAYER
local plr = Players.LocalPlayer
local char = plr.Character or plr.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")
local hum = char:WaitForChild("Humanoid")

-- REMOTES
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CommF = Remotes:WaitForChild("CommF_")

-- SETTINGS
local AutoFarm = true
local AutoStat = true
local AutoSea = true

------------------------------------------------
-- SEA CHECK
------------------------------------------------
local Sea = 1
pcall(function()
    if game.PlaceId == 4442272183 then Sea = 2 end
    if game.PlaceId == 7449423635 then Sea = 3 end
end)

------------------------------------------------
-- UI (MINIMAL)
------------------------------------------------
local gui = Instance.new("ScreenGui", game.CoreGui)
gui.Name = "BF_AutoFarm"

local main = Instance.new("Frame", gui)
main.Size = UDim2.fromScale(0.25,0.3)
main.Position = UDim2.fromScale(0.37,0.32)
main.BackgroundColor3 = Color3.fromRGB(20,20,20)
main.Active = true
main.Draggable = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0,10)

local title = Instance.new("TextLabel", main)
title.Size = UDim2.fromScale(1,0.2)
title.BackgroundTransparency = 1
title.Text = "BLOX FRUITS AUTO FARM"
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextColor3 = Color3.fromRGB(230,230,230)

------------------------------------------------
-- AUTO ATTACK
------------------------------------------------
local function Attack()
    VirtualUser:Button1Down(Vector2.new(0,0))
    task.wait(0.1)
    VirtualUser:Button1Up(Vector2.new(0,0))
end

------------------------------------------------
-- QUEST TABLE (SEA 1 DEMO)
------------------------------------------------
local QuestTable = {
    {Min=1,Max=9,Quest="BanditQuest1",Mob="Bandit"},
    {Min=10,Max=14,Quest="BanditQuest2",Mob="Bandit"},
    {Min=15,Max=29,Quest="MonkeyQuest",Mob="Monkey"},
    {Min=30,Max=39,Quest="BuggyQuest1",Mob="Pirate"},
    {Min=40,Max=59,Quest="BuggyQuest2",Mob="Brute"},
}

local function GetQuest()
    local lv = plr.Data.Level.Value
    for _,q in pairs(QuestTable) do
        if lv >= q.Min and lv <= q.Max then
            return q
        end
    end
end

------------------------------------------------
-- AUTO QUEST
------------------------------------------------
local function AutoQuest()
    local questGui = plr.PlayerGui:FindFirstChild("QuestGui")
    if questGui and questGui.Enabled then return end

    local q = GetQuest()
    if not q then return end

    pcall(function()
        CommF:InvokeServer("AbandonQuest")
        task.wait(0.3)
        CommF:InvokeServer("StartQuest", q.Quest, 1)
    end)
end

------------------------------------------------
-- FIND MOB
------------------------------------------------
local function GetMob(name)
    for _,v in pairs(workspace.Enemies:GetChildren()) do
        if v.Name:find(name)
        and v:FindFirstChild("HumanoidRootPart")
        and v.Humanoid.Health > 0 then
            return v
        end
    end
end

------------------------------------------------
-- AUTO STAT
------------------------------------------------
local function AutoStats()
    if not AutoStat then return end

    pcall(function()
        CommF:InvokeServer("ResetStat")
        task.wait(0.2)

        local points = plr.Data.Points.Value
        for i=1,points do
            CommF:InvokeServer("AddPoint","Melee",1)
            CommF:InvokeServer("AddPoint","Defense",1)
        end
    end)
end

------------------------------------------------
-- AUTO SEA
------------------------------------------------
local function AutoSeaProgress()
    if not AutoSea then return end

    local lv = plr.Data.Level.Value

    -- SEA 1 -> SEA 2
    if Sea == 1 and lv >= 700 then
        CommF:InvokeServer("TravelDressrosa")
    end

    -- SEA 2 -> SEA 3
    if Sea == 2 and lv >= 1500 then
        CommF:InvokeServer("TravelZou")
    end
end

------------------------------------------------
-- MAIN LOOP
------------------------------------------------
RunService.Heartbeat:Connect(function()
    if AutoFarm then
        AutoQuest()
        AutoSeaProgress()

        local q = GetQuest()
        if q then
            local mob = GetMob(q.Mob)
            if mob then
                hrp.CFrame = mob.HumanoidRootPart.CFrame * CFrame.new(0,0,3)
                Attack()
            end
        end
    end
end)

-- AUTO STAT LOOP
task.spawn(function()
    while task.wait(10) do
        AutoStats()
    end
end)
