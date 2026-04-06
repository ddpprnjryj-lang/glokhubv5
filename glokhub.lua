-- Glok Hub (Delta Mobile) FIXED

repeat task.wait() until game:IsLoaded()

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

-- SETTINGS
_G.autoFarm = false
_G.finderMenu = false
_G.espPlayers = false
_G.espBrainrot = false
_G.xray = false

local basePosition = nil

-- ALWAYS GET UPDATED CHARACTER
local function getHRP()
    local char = player.Character or player.CharacterAdded:Wait()
    return char:WaitForChild("HumanoidRootPart")
end

-- NOTIFY + BELL
local function notify(msg)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "Glok Hub",
            Text = msg,
            Duration = 5
        })
    end)

    local sound = Instance.new("Sound")
    sound.SoundId = "rbxassetid://9118823104"
    sound.Volume = 5
    sound.Parent = workspace
    sound:Play()
    game.Debris:AddItem(sound, 3)
end

-- STEP TELEPORT (ANTI SNAP)
local function stepTeleport(destination)
    local hrp = getHRP()
    local distance = (hrp.Position - destination).Magnitude
    local steps = math.clamp(math.floor(distance / 6), 5, 100)

    for i = 1, steps do
        local newPos = hrp.Position:Lerp(destination, i / steps)
        hrp.CFrame = CFrame.new(newPos + Vector3.new(0,3,0))
        task.wait(0.03)
    end

    hrp.CFrame = CFrame.new(destination + Vector3.new(0,3,0))
end

-- SET BASE
function setBase()
    local hrp = getHRP()
    basePosition = hrp.Position
    notify("Base Saved")
end

-- PARSE MONEY
local function parseMoney(str)
    if not str then return 0 end
    str = string.lower(str)

    if str:find("b") then return tonumber(str:gsub("b",""))*1e9 end
    if str:find("m") then return tonumber(str:gsub("m",""))*1e6 end
    if str:find("k") then return tonumber(str:gsub("k",""))*1e3 end

    return tonumber(str) or 0
end

-- AUTO GRAB
local function grabBrainrot(model)
    if not basePosition then
        notify("Set Base First!")
        return
    end

    local target = model:FindFirstChild("HumanoidRootPart")
    if target then
        stepTeleport(target.Position)
        task.wait(0.4)

        for _, v in pairs(model:GetDescendants()) do
            if v:IsA("ProximityPrompt") then
                fireproximityprompt(v)
            end
        end

        task.wait(0.4)
        stepTeleport(basePosition)
    end
end

-- CLEAN OLD GUI
pcall(function()
    game.CoreGui:FindFirstChild("GlokHubUI"):Destroy()
end)

-- GUI
local gui = Instance.new("ScreenGui", game.CoreGui)
gui.Name = "GlokHubUI"

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0,220,0,300)
frame.Position = UDim2.new(0,50,0,100)
frame.BackgroundColor3 = Color3.fromRGB(0,0,0)
frame.Active = true
frame.Draggable = true

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1,0,0,30)
title.Text = "GLOK HUB"
title.TextColor3 = Color3.new(1,1,1)
title.BackgroundColor3 = Color3.fromRGB(20,20,20)

-- BUTTON MAKER
local function createButton(text, yPos, callback)
    local button = Instance.new("TextButton", frame)
    button.Size = UDim2.new(1,-20,0,30)
    button.Position = UDim2.new(0,10,0,yPos)
    button.Text = text.." : OFF"
    button.TextColor3 = Color3.new(1,1,1)
    button.BackgroundColor3 = Color3.fromRGB(30,30,30)

    local state = false

    button.MouseButton1Click:Connect(function()
        state = not state

        if state then
            button.Text = text.." : ON"
            button.BackgroundColor3 = Color3.fromRGB(0,170,0)
        else
            button.Text = text.." : OFF"
            button.BackgroundColor3 = Color3.fromRGB(30,30,30)
        end

        callback(state)
    end)
end

-- BUTTONS
createButton("Set Base", 40, function()
    setBase()
end)

createButton("Auto Farm", 80, function(v)
    _G.autoFarm = v
end)

createButton("Brainrot Finder", 120, function(v)
    _G.finderMenu = v
    notify("Finder Menu coming next")
end)

createButton("ESP Players", 160, function(v)
    _G.espPlayers = v
end)

createButton("ESP Brainrot", 200, function(v)
    _G.espBrainrot = v
end)

createButton("X-Ray", 240, function(v)
    _G.xray = v
end)

-- AUTO FARM LOOP (OPTIMIZED)
task.spawn(function()
    while task.wait(3) do
        if _G.autoFarm then
            for _, v in pairs(workspace:GetDescendants()) do
                if v:IsA("TextLabel") and v.Text and v.Text:find("/sec") then
                    local money = parseMoney(v.Text)

                    if money >= 100000000 then
                        local model = v:FindFirstAncestorOfClass("Model")
                        if model then
                            notify("100M+ Found: "..v.Text)
                            grabBrainrot(model)
                            task.wait(2)
                        end
                    end
                end
            end
        end
    end
end)
