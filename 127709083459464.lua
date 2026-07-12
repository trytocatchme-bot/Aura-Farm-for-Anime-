local Fluent = loadstring(game:HttpGet("https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"))()

-- Inizializzazione della Finestra Principale
local Window = Fluent:CreateWindow({
    Title = "Ultimate Game Automation",
    SubTitle = "by Gemini",
    TabWidth = 160,
    Size = UDim2.fromOffset(580, 440),
    Acrylic = true,
    Theme = "Dark",
    MinimizeKey = Enum.KeyCode.LeftControl
})

-- Creazione dei Tab
local DashTab = Window:AddTab({ Title = "Automazione Dash", Icon = "play" })
local MoneyTab = Window:AddTab({ Title = "Farm Soldi", Icon = "dollar-sign" })

-- Servizi e Remote
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DashEvent = ReplicatedStorage:WaitForChild("DashEvent")
local ApplyMutation = ReplicatedStorage:WaitForChild("ApplyMutation")
local GetQTERolls = ReplicatedStorage:WaitForChild("GetQTERolls")
local ChaseResult = ReplicatedStorage:WaitForChild("Events"):WaitForChild("ChaseResult")
local TrainAuraEvent = ReplicatedStorage:WaitForChild("Events"):WaitForChild("TrainAuraEvent")

-- Stato globale per i Loop
local AutoCollectEnabled = false
local AutoAuraEnabled = false

------------------------------------------------------------------------
-- TAB 1: AUTOMAZIONE DASH
------------------------------------------------------------------------
DashTab:AddParagraph({
    Title = "Configurazione Sequenza",
    Content = "Scegli i parametri sbloccati sul tuo profilo e lancia la catena con delay a 0.5s."
})

local MutationDropdown = DashTab:AddDropdown("MutationSelect", {
    Title = "Seleziona Mutazione",
    Values = {"Candy", "Cosmic", "Diamond", "Eclipse", "Gold", "Normal", "Omega", "Singularity", "Solar"},
    Current = "Normal",
    Multi = false,
    Callback = function(Value) end
})

local LuckyDropdown = DashTab:AddDropdown("LuckyBlockSelect", {
    Title = "Seleziona Lucky Block",
    Values = {"Normal", "Rainbow", "Angel", "67", "Planet", "Demon", "King"},
    Current = "Normal",
    Multi = false,
    Callback = function(Value) end
})

DashTab:AddButton({
    Title = "🚀 Esegui Sequenza Automatica",
    Description = "Lancia la sequenza completa nell'ordine corretto (delay 0.5s)",
    Callback = function()
        local selectedMutation = MutationDropdown.Value
        local selectedLucky = LuckyDropdown.Value
        
        local pahr = game.Players.LocalPlayer.Character
        if not (pahr and pahr:FindFirstChild("HumanoidRootPart")) then
            Fluent:Notify({ Title = "Errore", Content = "Personaggio non pronto!", Duration = 3 })
            return
        end
        
        local currentPos = pahr.HumanoidRootPart.Position
        
        task.spawn(function()
            DashEvent:FireServer("StartCharge", currentPos)
            task.wait(0.5)
            
            DashEvent:FireServer(3)
            task.wait(0.5)
            
            pcall(function()
                GetQTERolls:InvokeServer(selectedLucky)
            end)
            task.wait(0.5)
            
            ApplyMutation:FireServer(selectedMutation)
            task.wait(0.5)
            
            DashEvent:FireServer("ReachedEnd")
            task.wait(0.5)
            
            ChaseResult:FireServer(true)
            
            Fluent:Notify({ 
                Title = "Sequenza Completata", 
                Content = "Eseguito con " .. selectedMutation .. " e " .. selectedLucky, 
                Duration = 3 
            })
        end)
    end
})

-- NUOVO: Toggle per lo spam dell'Aura x2
local AuraToggle = DashTab:AddToggle("AutoAuraToggle", {
    Title = "⚡ Auto Aura x2",
    Description = "Spamma l'evento dell'aura ogni 0.1 secondi",
    Default = false,
    Callback = function(Value)
        AutoAuraEnabled = Value
    end
})

-- Loop indipendente per lo spam dell'Aura (0.1 secondi)
task.spawn(function()
    while Window and task.wait(0.1) do
        if AutoAuraEnabled then
            pcall(function()
                TrainAuraEvent:FireServer(true)
            end)
        end
    end
end)

------------------------------------------------------------------------
-- TAB 2: FARM SOLDI (CORREZIONE TOTALE PER TUTTI GLI STAND)
------------------------------------------------------------------------
MoneyTab:AddParagraph({
    Title = "Riscossione Stand Multilivello",
    Content = "Scansiona automaticamente Floor 1, Floor 2 e Floor 3 raccogliendo i soldi da tutti e 30 gli stand."
})

-- Trova il tuo plot basandosi sul tuo UserId specifico
local function getMyPlot()
    local plots = workspace:FindFirstChild("Plots")
    if not plots then return nil end
    
    local userIdStr = tostring(game.Players.LocalPlayer.UserId)
    local exactPlot = plots:FindFirstChild("Base_" .. userIdStr)
    if exactPlot then return exactPlot end
    
    for _, plot in ipairs(plots:GetChildren()) do
        if string.find(plot.Name, "Base_") and (string.find(plot.Name, userIdStr) or plot:FindFirstChild("ModelStands")) then
            return plot
        end
    end
    return nil
end

local function collectAllStands(isLoop)
    local player = game.Players.LocalPlayer
    local character = player.Character or player.CharacterAdded:Wait()
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    
    local myPlot = getMyPlot()
    if not myPlot then return end
    
    local folders = {"ModelStands", "ModelStands_Floor2", "ModelStands_Floor3"}
    
    for _, folderName in ipairs(folders) do
        local floorFolder = myPlot:FindFirstChild(folderName)
        if floorFolder then
            for _, stand in ipairs(floorFolder:GetChildren()) do
                if isLoop and not AutoCollectEnabled then break end
                
                local standClaim = stand:FindFirstChild("StandClaim")
                local hitbox = standClaim and standClaim:FindFirstChild("StandClaimHitbox")
                
                if hitbox and hitbox:FindFirstChild("TouchInterest") then
                    if firetouchinterest then
                        firetouchinterest(rootPart, hitbox, 0)
                        task.wait()
                        firetouchinterest(rootPart, hitbox, 1)
                    else
                        local oldCFrame = hitbox.CFrame
                        hitbox.CFrame = rootPart.CFrame
                        task.wait(0.01)
                        hitbox.CFrame = oldCFrame
                    end
                end
            end
        end
    end
end

-- Pulsante per riscossione manuale istantanea
MoneyTab:AddButton({
    Title = "💰 Riscuoti Ora (3 Piani - 30 Stand)",
    Description = "Raccoglie i soldi all'istante da tutti i piani",
    Callback = function()
        collectAllStands(false) 
        Fluent:Notify({ Title = "Riscossione", Content = "Eseguita la riscossione su tutti i 3 piani!", Duration = 2 })
    end
})

-- Interruttore per il Loop Automatico in background
local AutoToggle = MoneyTab:AddToggle("AutoCollectToggle", {
    Title = "🔄 Auto-Collect Continuo", 
    Default = false,
    Callback = function(Value)
        AutoCollectEnabled = Value
    end
})

-- Loop indipendente ottimizzato per i soldi
task.spawn(function()
    while Window and task.wait(0.5) do
        if AutoCollectEnabled then
            pcall(function()
                collectAllStands(true)
            end)
        end
    end
end)

-- Avvio e notifica finali
Window:SelectTab(1)
Fluent:Notify({
    Title = "Menu Integrato Caricato",
    Content = "Scansione globale attiva su tutti gli stand!",
    Duration = 5
})
