-- Script para Buscar Isla Prehistórica en Blox Fruits (Compatible con Delta Executor)
-- Inspirado en mecánicas de Gravity Hub y otros scripts similares.
-- Usa Orion UI para el menú.

-- Cargar librería Orion (asegúrate de que esté disponible en tu executor)
local OrionLib = loadstring(game:HttpGet(('https://raw.githubusercontent.com/shlexware/Orion/main/source')))()

-- Crear ventana del menú
local Window = OrionLib:MakeWindow({Name = "Blox Fruits - Buscador de Isla Prehistórica", HidePremium = false, SaveConfig = true, ConfigFolder = "BloxFruitsConfig"})

-- Variables globales
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoidRootPart = character:HumanoidRootPart
local isSearching = false
local boat = nil
local islandDetected = false

-- Función para comprar barco (asume que tienes suficiente dinero)
local function buyBoat()
    -- Teletransportar a la tienda de barcos (ajusta coordenadas si cambian)
    humanoidRootPart.CFrame = CFrame.new(-1684, 23, 155)  -- Posición aproximada de la tienda en Sea 1
    wait(1)
    -- Simular compra (esto puede variar; en scripts reales, usa fireclickdetector o remote)
    local args = {
        [1] = "BuyBoat",
        [2] = "Dinghy"  -- Tipo de barco básico; cambia si quieres otro
    }
    game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(args))
    wait(2)
    -- Encontrar el barco comprado
    for _, v in pairs(workspace.Boats:GetChildren()) do
        if v.Name == "Dinghy" and v:FindFirstChild("Owner") and v.Owner.Value == player then
            boat = v
            break
        end
    end
    if boat then
        humanoidRootPart.CFrame = boat.HumanoidRootPart.CFrame  -- Entrar al barco
    end
end

-- Función para navegar por Nivel de Peligro 1 (en círculos infinitos)
local function navigateDanger1()
    if not boat then return end
    local TweenService = game:GetService("TweenService")
    while isSearching and boat do
        -- Waypoints para simular navegación infinita (ajusta para Nivel de Peligro 1)
        local waypoints = {
            CFrame.new(1000, 0, 1000),  -- Punto 1
            CFrame.new(-1000, 0, 1000), -- Punto 2
            CFrame.new(-1000, 0, -1000),-- Punto 3
            CFrame.new(1000, 0, -1000)  -- Punto 4
        }
        for _, wp in ipairs(waypoints) do
            if not isSearching then break end
            local tweenInfo = TweenInfo.new(10, Enum.EasingStyle.Linear)  -- 10 segundos por tramo
            local tween = TweenService:Create(boat.HumanoidRootPart, tweenInfo, {CFrame = wp})
            tween:Play()
            tween.Completed:Wait()
            checkForIsland()  -- Verificar isla en cada parada
        end
    end
end

-- Función para detectar Isla Prehistórica (por proximidad a NPCs o posiciones conocidas)
local function checkForIsland()
    -- Buscar NPCs de la isla (ej. "Prehistoric" en workspace.Enemies o similar)
    for _, enemy in pairs(workspace.Enemies:GetChildren()) do
        if enemy.Name:lower():find("prehistoric") and (enemy.HumanoidRootPart.Position - humanoidRootPart.Position).Magnitude < 500 then
            islandDetected = true
            break
        end
    end
    if islandDetected then
        -- Saltar del barco
        humanoidRootPart.CFrame = humanoidRootPart.CFrame + Vector3.new(0, 10, 0)  -- Simular salto
        wait(1)
        -- Teletransportar a la isla (posiciones aproximadas; ajusta si cambian)
        local islandPos = CFrame.new(-5000, 100, -5000)  -- Coordenadas de ejemplo para Isla Prehistórica
        humanoidRootPart.CFrame = islandPos
        OrionLib:MakeNotification({Name = "¡Isla Encontrada!", Content = "Teletransportado a la Isla Prehistórica.", Image = "rbxassetid://4483345998", Time = 5})
        isSearching = false  -- Detener búsqueda
    end
end

-- Función principal para iniciar búsqueda
local function startSearch()
    if isSearching then return end
    isSearching = true
    OrionLib:MakeNotification({Name = "Iniciando Búsqueda", Content = "Comprando barco y navegando...", Image = "rbxassetid://4483345998", Time = 3})
    buyBoat()
    navigateDanger1()
end

-- Función para detener
local function stopSearch()
    isSearching = false
    if boat then
        boat:Destroy()  -- Destruir barco si es necesario
    end
    OrionLib:MakeNotification({Name = "Búsqueda Detenida", Content = "Script pausado.", Image = "rbxassetid://4483345998", Time = 3})
end

-- Crear pestaña en el menú
local Tab = Window:MakeTab({
    Name = "Buscador de Isla",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

-- Toggle para activar/desactivar
Tab:AddToggle({
    Name = "Buscar Isla Prehistórica",
    Default = false,
    Callback = function(Value)
        if Value then
            startSearch()
        else
            stopSearch()
        end
    end
})

-- Inicializar Orion
OrionLib:Init()
