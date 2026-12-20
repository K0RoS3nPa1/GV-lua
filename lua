local Luna = loadstring(game:HttpGet("https://raw.githubusercontent.com/Nebula-Softworks/Luna-Interface-Suite/refs/heads/main/source.lua", true))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

-- verhindert, dass mehrere Kopien des Scripts gleichzeitig laufen
-- (sonst laufen die alten Schleifen weiter und teleportieren noch nach dem alten Ablauf)
local env = (getgenv and getgenv()) or _G

if env.SnowflakeHubCleanup then
    pcall(env.SnowflakeHubCleanup)
end

local connections = {} -- alle Events dieses Scripts, damit sie beim Beenden getrennt werden könnenlocal Luna = loadstring(game:HttpGet("https://raw.githubusercontent.com/Nebula-Softworks/Luna-Interface-Suite/refs/heads/main/source.lua", true))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

-- verhindert, dass mehrere Kopien des Scripts gleichzeitig laufen
-- (sonst laufen die alten Schleifen weiter und teleportieren noch nach dem alten Ablauf)
local env = (getgenv and getgenv()) or _G

if env.SnowflakeHubCleanup then
    pcall(env.SnowflakeHubCleanup)
end

local connections = {} -- alle Events dieses Scripts, damit sie beim Beenden getrennt werden können

local autofarm = false
local presentFarm = false
local snowmanFarm = false
local fishFarm = false
local presentMode = false -- true, solange Geschenke eingesammelt werden (Snowflake-Farm pausiert)
local snowBusy = false -- true, solange der Snowflake-Farm gerade zu einer Snowflake fliegt
local startCFrame = nil -- Position, an der er beim Einschalten des Snowflake-Farms stand
local FLY_SPEED = 60 -- Studs pro Sekunde beim Hochfliegen, nach Bedarf anpassen
local DESCEND_SPEED = 100 -- Studs pro Sekunde beim Runterfliegen, nach Bedarf anpassen
local FLY_HEIGHT = 10 -- so viele Studs über der Snowflake fliegt er an
local WAIT_TIME = 0.3 -- kleine Wartezeit nach jeder Snowflake in Sekunden
local CAMERA_CONTROL = true -- true = das Script dreht die Kamera zur Snowflake, false = deine Kamera bleibt normal
local CAM_DISTANCE = 12 -- Abstand der Kamera hinter dem Charakter
local CAM_HEIGHT = 4 -- Höhe der Kamera über dem Charakter
local CAM_SMOOTH = 0.35 -- wie schnell sich die Kamera dreht (kleiner = weicher, 1 = sofort)
local IGNORE_TIME = 2 -- so viele Sekunden wird eine angeflogene Snowflake ignoriert

local PRESENT_FOLDER = "SantaPresents" -- Ordner in workspace
local PRESENT_PROMPT = "OpenPrompt" -- Name des Prompts (E) im Geschenk
local COLLECT_BAG = true -- true = auch das PresentBag öffnen
local PRESENT_TP_OFFSET = Vector3.new(0, 3, 0) -- so weit über dem Geschenk landet er beim Teleport
local PRESENT_TP_WAIT = 0.6 -- Pause nach dem Teleport, bevor E gedrückt wird (höher = langsamer)
local PRESENT_WAIT = 0.3 -- kleine Wartezeit nach jedem Geschenk in Sekunden
local PRESENT_IGNORE_TIME = 10 -- so lange wird ein schon benutzter Prompt ignoriert
local PRESENT_GRACE_TIME = 2 -- so lange wartet er nach dem letzten Geschenk, ob noch eins erscheint

local RETURN_POSITION = Vector3.new(-187, 6, 125) -- hierhin geht er beim Einschalten und nach den Geschenken (wenn der Snowflake-Farm an ist)
local RETURN_WAIT = 0.3 -- kurze Pause dort, bevor das Jetpack angeht

local SNOWMAN_FOLDER = "PlayerSnowmen" -- Ordner in workspace, in dem alle Schneemänner aller Spieler liegen
local SNOWMAN_NAME = "Snowman" -- Name eines Schneemanns
local SNOWMAN_COOLDOWN = 30 -- so lange wartet er nach einem gebauten Schneemann, bevor er wieder F drückt
local SNOWMAN_RETRY = 2 -- so lange wartet er, wenn kein neuer Schneemann erkannt wurde, bevor er wieder F drückt
local SNOWMAN_DETECT_TIME = 2 -- so lange schaut er nach dem Drücken, ob ein neuer Schneemann erscheint
local SNOWMAN_NEAR = 15 -- ein neuer Schneemann in diesem Umkreis um dich zählt als deiner, wenn kein anderer Spieler näher dran ist
local SNOWMAN_WALK = true -- true = er läuft geradeaus (und dreht sich nach jedem gebauten Schneemann um), false = er dreht sich nur

local FISH_OFFSET = 12 -- Versatz zwischen Fisch und Bereich (aus deinem Fisch-Script)
local FISH_START_THRESHOLD = 16 -- (nur bei FISH_SMOOTH = false) ab diesem Abstand wird die Maustaste gedrückt
local FISH_STOP_THRESHOLD = 4 -- (nur bei FISH_SMOOTH = false) unter diesem Abstand wird sie losgelassen
local FISH_LOOKAHEAD = 0.12 -- (nur bei FISH_SMOOTH = false) so weit schaut er voraus (in Sekunden)
local FISH_UPDATE_INTERVAL = 0.05 -- so oft wird geprüft (in Sekunden)
local FISH_SMOOTH = true -- true = gleichmäßige Steuerung (Maus wird anteilig gedrückt), false = wie im Original (Drücken und Loslassen mit Schwellen)
local FISH_HOVER = 0.5 -- Grundanteil des Drückens, bei dem der Bereich ungefähr schwebt (0 bis 1)
local FISH_KP = 0.03 -- wie stark er auf den Abstand reagiert (höher = härter, kann zittern)
local FISH_KD = 0.004 -- wie stark er auf unterschiedliche Geschwindigkeit reagiert (höher = bremst mehr)
local FISH_VELOCITY_SMOOTH = 0.6 -- Glättung der Geschwindigkeit (0 = keine, näher an 1 = stärker)
local FISH_AUTO_CAST = true -- true = er wirft die Angel selbst aus (Klick vor dem Charakter), false = du wirfst selbst aus
local FISH_CAST_TIMEOUT = 15 -- kommt so lange (in Sekunden, gezählt ab dem Wurf-Sound) kein Minispiel, wirft er neu aus
local FISH_CAST_DELAY = 6 -- so lange wartet er nach einem Minispiel, bevor er neu auswirft (in Sekunden; das Spiel gibt 8 Sekunden zum Weiterangeln, bei 6 sind noch 2 übrig)
local FISH_CAST_HOLD = 0.6 -- so lange hält er die Maustaste beim Auswerfen (in Sekunden, länger = höher stellen)
local FISH_CLICK_AHEAD = true -- true = beim Klick (Modus "virtual") den Punkt vor dem Charakter nehmen
local FISH_CAST_DISTANCE = 10 -- so weit vor dem Charakter (in Studs, in seiner Blickrichtung) wird geklickt
local FISH_CLICK_HEIGHT = -3 -- Höhe des Klickpunkts im Vergleich zur Mitte des Charakters (-3 = etwa der Boden)
local FISH_USE_SPLASH_SOUND = true -- true = an den Sounds erkennen, ob der Wurf gestartet oder fehlgeschlagen ist (braucht getnilinstances im Executor)
local FISH_SPLASH_NAME = "Fishing Splash" -- Sound, der kommt, wenn der Wurf gestartet ist (liegt ohne Parent in nil)
local FISH_FAIL_NAME = "Fishing Cast Fail" -- Sound, der kommt, wenn der Wurf fehlschlägt (liegt ohne Parent in nil)
local FISH_SPLASH_TIMEOUT = 2 -- so lange wartet er nach dem Wurf auf Schnur, Sound oder Minispiel, sonst gilt der Wurf als fehlgeschlagen (in Sekunden; im Spiel kommt das Minispiel 0,5 bis 1 Sekunde nach einem guten Wurf)
local FISH_CAST_RETRY = 0.5 -- so lange wartet er nach einem fehlgeschlagenen Wurf, bevor er neu auswirft (in Sekunden)
local FISH_CLICK_MODE = "virtual" -- "virtual" = Klick an einem Bildschirmpunkt, "real" = Klick dort, wo dein Mauszeiger steht (wie im Original)
local FISH_AREA_PATH = {"Environment", "PointOfInterest", "Fishing", "Untitled"} -- Angelbereich (Pfad ab workspace)
local FISH_CLICK_AT_AREA = true -- true = wenn der Punkt vor dem Charakter nicht im Bild ist, mitten in den Angelbereich klicken
local FISH_CLICK_X = 0.95 -- letzter Ersatz (fester Punkt): 0 = ganz links, 1 = ganz rechts
local FISH_CLICK_Y = 0.5 -- letzter Ersatz (fester Punkt): 0 = ganz oben, 1 = ganz unten
local FISH_DEBUG = true -- true = schreibt in die Konsole (F9), was der Fischen-Farm gerade macht
local FISH_ROD_NAME = "GoldFishingRod" -- Name der Angel, die automatisch ausgerüstet wird
local FISH_ARENA_MARGIN = 60 -- so weit um den Angelbereich herum zählt noch als Fisch-Arena (Studs)
local FISH_ARENA_POSITION = nil -- optional: eigene Mitte der Fisch-Arena, z. B. Vector3.new(0, 5, 0); nil = der Angelbereich aus FISH_AREA_PATH wird benutzt
local FISH_ARENA_RADIUS = 100 -- so weit darf er von FISH_ARENA_POSITION weg sein (nur wenn FISH_ARENA_POSITION gesetzt ist)

local Window = Luna:CreateWindow({
    Name = "German Voice Hub",
    Subtitle = "Autofarm",
    LogoID = "6031097225",
    LoadingEnabled = true,
    LoadingTitle = "German Voice Hub",
    LoadingSubtitle = "wird geladen...",
    ConfigSettings = {
        RootFolder = nil,
        ConfigFolder = "GermanvoiceHub"
    },
    KeySystem = false
})

local FarmTab = Window:CreateTab({
    Name = "Farm",
    Icon = "view_in_ar",
    ImageSource = "Material",
    ShowTitle = true
})

local function getCharacter()
    return player.Character or player.CharacterAdded:Wait()
end

local function getRoot()
    return getCharacter():WaitForChild("HumanoidRootPart")
end

local function getHumanoid()
    return getCharacter():WaitForChild("Humanoid")
end

local function getPosition(obj)
    if obj:IsA("BasePart") then
        return obj.Position
    elseif obj:IsA("Model") then
        return obj:GetPivot().Position
    end
    return nil
end

-- prüft, ob ein Objekt schon in einem Snowflake-Model/Part steckt
local function isInsideTarget(obj, targetSet)
    local parent = obj.Parent
    while parent and parent ~= workspace do
        if targetSet[parent] then
            return true
        end
        parent = parent.Parent
    end
    return false
end

-- merkt sich alle Snowflakes, sobald sie in workspace erscheinen
-- (Name genau "Snowflake", falls ein Treffer ein Ordner ist, werden dessen Kinder genommen)
local snowflakes = {}
local visited = {} -- Snowflake -> Zeitpunkt, wann sie angeflogen wurde

local function register(obj)
    if obj.Name ~= "Snowflake" then
        return
    end

    if obj:IsA("BasePart") or obj:IsA("Model") then
        snowflakes[obj] = true
    elseif obj:IsA("Folder") then
        for _, sub in ipairs(obj:GetChildren()) do
            if sub:IsA("BasePart") or sub:IsA("Model") then
                snowflakes[sub] = true
            end
        end
    end
end

local function onDescendantAdded(obj)
    if obj.Name == "Snowflake" then
        register(obj)
    elseif obj.Parent and obj.Parent.Name == "Snowflake" and obj.Parent:IsA("Folder") then
        if obj:IsA("BasePart") or obj:IsA("Model") then
            snowflakes[obj] = true
        end
    end
end

-- einmal alles Vorhandene prüfen (kann beim Start kurz ruckeln), danach nur noch per Event
for _, obj in ipairs(workspace:GetDescendants()) do
    if obj.Name == "Snowflake" then
        register(obj)
    end
end

table.insert(connections, workspace.DescendantAdded:Connect(onDescendantAdded))

-- liefert alle aktuell vorhandenen Snowflakes, die nächstgelegene zuerst
-- (gerade angeflogene Snowflakes werden kurz ignoriert)
local function getTargets()
    local list = {}

    for obj in pairs(snowflakes) do
        if obj.Parent and obj:IsDescendantOf(workspace) then
            local hasPart = obj:IsA("BasePart") or obj:FindFirstChildWhichIsA("BasePart", true)
            local recentlyVisited = visited[obj] and tick() - visited[obj] < IGNORE_TIME

            if hasPart and not recentlyVisited and not isInsideTarget(obj, snowflakes) then
                table.insert(list, obj)
            end
        else
            snowflakes[obj] = nil
            visited[obj] = nil
        end
    end

    -- nächstgelegene Snowflake zuerst
    local root = getRoot()
    table.sort(list, function(a, b)
        local pa = getPosition(a)
        local pb = getPosition(b)
        if not pa then return false end
        if not pb then return true end
        return (pa - root.Position).Magnitude < (pb - root.Position).Magnitude
    end)

    return list
end

-- ==================== KAMERA ====================
-- Nur aktiv, wenn CAMERA_CONTROL = true. Dann folgt die Kamera dem Charakter
-- und dreht sich zur aktuellen Snowflake (das Sichtfeld wird nicht verändert).
-- Bei CAMERA_CONTROL = false wird die Kamera gar nicht angefasst.

local lookObj = nil -- Snowflake, zu der die Kamera schauen soll
local camDir = Vector3.new(0, 0, -1)
local camConnection = nil

local function startCamera()
    if not CAMERA_CONTROL then
        return
    end

    if camConnection then
        camConnection:Disconnect()
        camConnection = nil
    end

    local camera = workspace.CurrentCamera
    camDir = camera.CFrame.LookVector
    camera.CameraType = Enum.CameraType.Scriptable

    camConnection = RunService.RenderStepped:Connect(function()
        local char = player.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then
            return
        end

        -- gewünschte Blickrichtung zur Snowflake (Neigung nach oben/unten begrenzt)
        if lookObj and lookObj.Parent then
            local p = getPosition(lookObj)
            if p and (p - root.Position).Magnitude > 1 then
                local want = (p - root.Position).Unit
                want = Vector3.new(want.X, math.clamp(want.Y, -0.5, 0.5), want.Z).Unit

                -- zur Snowflake drehen
                local blended = camDir:Lerp(want, CAM_SMOOTH)
                if blended.Magnitude > 0.01 then
                    camDir = blended.Unit
                end
            end
        end

        -- Kamera hinter dem Charakter, schaut in Blickrichtung
        local camPos = root.Position - camDir * CAM_DISTANCE + Vector3.new(0, CAM_HEIGHT, 0)
        workspace.CurrentCamera.CFrame = CFrame.lookAt(camPos, root.Position + camDir * 20)
    end)
end

local function stopCamera()
    lookObj = nil

    -- nur zurücksetzen, wenn das Script die Kamera überhaupt gesteuert hat
    if camConnection then
        camConnection:Disconnect()
        camConnection = nil
        workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
    end
end

-- rüstet das Jetpack aus dem Backpack aus und aktiviert es
-- (beim Einschalten und beim Ausschalten wird genau dasselbe ausgeführt)
local function equipJetpack()
    local char = getCharacter()
    local humanoid = getHumanoid()
    local backpack = player:FindFirstChild("Backpack")

    local tool = char:FindFirstChild("Jetpack") or (backpack and backpack:FindFirstChild("Jetpack"))

    if not tool then
        warn("[German Voice Hub] Jetpack nicht gefunden (weder im Backpack noch im Charakter)")
        return nil
    end

    if tool.Parent ~= char then
        humanoid:EquipTool(tool)
        task.wait(0.1)
    end

    pcall(function()
        tool:Activate()
    end)

    return tool
end

-- teleportiert den Charakter zur Position RETURN_POSITION
local function teleportToReturn()
    local char = getCharacter()
    local root = getRoot()

    char:PivotTo(CFrame.new(RETURN_POSITION))
    root.AssemblyLinearVelocity = Vector3.zero
end

-- teleportiert den Charakter zurück an eine gemerkte Stelle
local function teleportToCFrame(cf)
    local char = getCharacter()
    local root = getRoot()

    char:PivotTo(cf)
    root.AssemblyLinearVelocity = Vector3.zero
end

-- steuert wie mit W/A/S/D zu einem Ziel, das sich jede Frame neu berechnet
-- (horizontal per Humanoid:Move, Hoch/Runter per Geschwindigkeit)
-- mode "height": fertig, sobald die Zielhöhe erreicht oder überschritten ist
-- mode "flat": fertig, sobald er waagerecht nah genug am Ziel ist
-- sonst: fertig, sobald er im Umkreis des Ziels ist
-- bricht ab, sobald Geschenke eingesammelt werden (presentMode)
-- gibt true zurück, wenn das Ziel erreicht wurde
local function flyTo(root, getTarget, stopDistance, maxTime, obj, mode)
    local humanoid = getHumanoid()
    local startTime = tick()

    while autofarm and not presentMode and obj.Parent and tick() - startTime < maxTime do
        RunService.Heartbeat:Wait()

        local diff = getTarget() - root.Position

        local reached
        if mode == "height" then
            reached = diff.Y < stopDistance
        elseif mode == "flat" then
            reached = Vector3.new(diff.X, 0, diff.Z).Magnitude < stopDistance
        else
            reached = diff.Magnitude < stopDistance
        end

        if reached then
            return true
        end

        -- horizontal: Laufrichtung setzen (false = relativ zur Welt, nicht zur Kamera)
        local flat = Vector3.new(diff.X, 0, diff.Z)
        if flat.Magnitude > 1 then
            humanoid:Move(flat.Unit, false)
        else
            humanoid:Move(Vector3.zero, false)
        end

        -- vertikal: nur die Höhe per Geschwindigkeit steuern (runter schneller als hoch)
        local speed = diff.Y < 0 and DESCEND_SPEED or FLY_SPEED
        local vel = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = Vector3.new(vel.X, math.clamp(diff.Y / 5, -1, 1) * speed, vel.Z)
    end

    return false
end

-- fliegt nach oben (dabei schon in Richtung der Snowflake), dann über die Snowflake,
-- dann von oben auf sie herunter, wartet kurz und geht dann zur nächsten
local function collect(obj)
    if not autofarm or presentMode or not obj or not obj.Parent then
        return
    end

    local firstPos = getPosition(obj)
    if not firstPos then
        return
    end

    local root = getRoot()
    local humanoid = getHumanoid()

    -- Kamera auf diese Snowflake ausrichten (nur bei CAMERA_CONTROL = true)
    lookObj = obj

    local function snowPos()
        return getPosition(obj) or firstPos
    end

    -- 1. hoch, dabei sofort in Richtung der Snowflake (fertig, sobald die Höhe erreicht ist)
    flyTo(root, function()
        local p = snowPos()
        return Vector3.new(p.X, p.Y + FLY_HEIGHT, p.Z)
    end, 2, 2, obj, "height")

    -- 2. in der Höhe über die Snowflake (fertig, sobald waagerecht nah genug)
    flyTo(root, function()
        local p = snowPos()
        return Vector3.new(p.X, p.Y + FLY_HEIGHT, p.Z)
    end, 3, 4, obj, "flat")

    -- 3. von oben auf die Snowflake herunter
    flyTo(root, snowPos, 1.5, 4, obj)

    -- als angeflogen merken, damit sie nicht gleich noch einmal gewählt wird
    visited[obj] = tick()

    -- kleine Wartezeit: kurz stehen bleiben, bevor es zur nächsten geht
    humanoid:Move(Vector3.zero, false)
    root.AssemblyLinearVelocity = Vector3.zero

    if autofarm and not presentMode and WAIT_TIME > 0 then
        task.wait(WAIT_TIME)
    end
end

local function startAutofarm()
    startCamera()

    task.spawn(function()
        -- werden gerade Geschenke eingesammelt, erst warten (das Jetpack ist dann aus)
        while autofarm and presentMode do
            RunService.Heartbeat:Wait()
        end

        -- beim Einschalten die aktuelle Position merken, zu der er beim Ausschalten zurückgeht
        if autofarm then
            startCFrame = getCharacter():GetPivot()
        end

        -- beim Einschalten erst zur Position gehen, dann das Jetpack ausführen
        if autofarm then
            teleportToReturn()

            if RETURN_WAIT > 0 then
                task.wait(RETURN_WAIT)
            end
        end

        -- Jetpack einmal ausführen, danach wird nur noch hingeflogen
        if autofarm then
            equipJetpack()
        end

        while autofarm do
            -- bei Geschenken pausieren
            while autofarm and presentMode do
                RunService.Heartbeat:Wait()
            end

            -- warten, bis eine Snowflake spawnt (jeden Frame prüfen)
            local targets = getTargets()
            while autofarm and not presentMode and #targets == 0 do
                RunService.Heartbeat:Wait()
                targets = getTargets()
            end

            -- zur nächsten Snowflake fliegen
            if autofarm and not presentMode and #targets > 0 then
                snowBusy = true
                collect(targets[1])
                snowBusy = false
            end

            RunService.Heartbeat:Wait()
        end
    end)
end

FarmTab:CreateToggle({
    Name = "Schneeflocken Autofarm",
    Description = "Jackpack Benötigt, sammelt Automatisch Schneeflocken ein",
    CurrentValue = false,
    Callback = function(Value)
        autofarm = Value
        if autofarm then
            startAutofarm()
        else
            stopCamera()

            -- ist das Jetpack gerade an? (bei den Geschenken ist es schon aus)
            local jetpackWasOn = not presentMode

            -- gemerkte Startposition holen, damit sie beim nächsten Einschalten neu gemerkt wird
            local returnTo = startCFrame
            startCFrame = nil

            task.spawn(function()
                -- beim Ausschalten dasselbe nochmal ausführen, damit das Jetpack wieder weggeht
                if jetpackWasOn then
                    equipJetpack()
                    task.wait(0.5)
                end

                -- laufen noch Geschenke, erst abwarten
                local waitStart = tick()
                while presentMode and tick() - waitStart < 30 do
                    task.wait(0.1)
                end

                -- zurück dahin, wo er vor dem Einschalten stand
                if returnTo then
                    teleportToCFrame(returnTo)
                end
            end)
        end
    end
}, "SnowflakeAutofarm")

-- ==================== GESCHENKE-AUTOFARM ====================
-- Sammelt Present1, Present2, ... (und das PresentBag) aus workspace.SantaPresents ein (OpenPrompt, E).
-- Währenddessen pausiert der Snowflake-Farm, das Jetpack ist aus
-- und er teleportiert sich zu jedem Geschenk, bevor er einsammelt.
-- Danach geht er zur Position RETURN_POSITION, schaltet das Jetpack wieder an
-- und der Snowflake-Farm läuft weiter.
-- Läuft nur der Geschenke-Autofarm, teleportiert er danach zurück dahin, wo er vorher war.

local presentTried = {} -- Prompt -> Zeitpunkt, wann er benutzt wurde

-- Position des Geschenks anhand seines Prompts
local function getPromptPosition(prompt)
    local parent = prompt.Parent

    if parent then
        if parent:IsA("BasePart") then
            return parent.Position
        elseif parent:IsA("Attachment") then
            return parent.WorldPosition
        elseif parent:IsA("Model") then
            return parent:GetPivot().Position
        end
    end

    local model = prompt:FindFirstAncestorWhichIsA("Model")
    if model then
        return model:GetPivot().Position
    end

    return nil
end

local PRESENT_STRICT_NAMES = false -- true = nur Present1, Present2, ... (und PresentBag); false = jedes Model/Part direkt im Ordner zählt
local PRESENT_SEARCH_DEBUG = true -- true = schreibt in die Konsole (F9), was die Geschenksuche findet
local PRESENT_LOAD_TIMEOUT = 3 -- so lange wartet er nach dem Teleport, bis der Prompt geladen und aktiv ist (Sekunden)
local presentLastDebug = 0

-- schreibt (höchstens alle 5 Sekunden) in die Konsole, was die Suche gefunden hat
local function presentDebug(text)
    if PRESENT_SEARCH_DEBUG and tick() - presentLastDebug >= 5 then
        presentLastDebug = tick()
        print("[Geschenke] " .. text)
    end
end

-- zählt dieses Objekt als Geschenk?
local function isPresentObject(obj)
    if not (obj:IsA("Model") or obj:IsA("BasePart")) then
        return false
    end

    if obj.Name == "PresentBag" then
        return COLLECT_BAG
    end

    if PRESENT_STRICT_NAMES then
        return string.match(obj.Name, "^Present%d+$") ~= nil
    end

    return true
end

local PRESENT_LAND_TIMEOUT = 6 -- so lange wartet er höchstens, bis ein fallendes Geschenk gelandet ist (Sekunden)
local PRESENT_LAND_SPEED = 2 -- unter dieser Geschwindigkeit (Studs pro Sekunde) gilt ein Geschenk als gelandet

-- ein geladenes Teil des Geschenks (nil, wenn noch nichts davon geladen ist)
local function getPresentPart(obj)
    if obj:IsA("BasePart") then
        return obj
    end

    return obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
end

-- Position des Geschenks selbst
-- 1. ist ein Teil geladen: dessen echte Position (die folgt dem Geschenk, auch wenn es fällt)
-- 2. sonst der Pivot des Models (klappt auch bei einer leeren Hülle, ist bei abgeworfenen
--    Geschenken aber oft noch die Stelle, an der sie abgeworfen wurden)
local function getPresentPosition(obj)
    local part = getPresentPart(obj)

    if part then
        return part.Position
    end

    local ok, cf = pcall(function()
        return obj:GetPivot()
    end)

    if ok and cf then
        return cf.Position
    end

    return nil
end

-- fällt das Geschenk gerade noch? (nur prüfbar, wenn ein Teil geladen ist)
local function isPresentFalling(obj)
    local part = getPresentPart(obj)

    return part ~= nil and part.AssemblyLinearVelocity.Magnitude > PRESENT_LAND_SPEED
end

-- wartet, bis das Geschenk gelandet ist (oder verschwindet oder die Zeit um ist)
local function waitForLanding(obj)
    if not isPresentFalling(obj) then
        return
    end

    if PRESENT_SEARCH_DEBUG then
        print("[Geschenke] " .. obj.Name .. " fällt noch, warte auf die Landung")
    end

    local start = tick()

    while presentFarm and obj.Parent and isPresentFalling(obj) and tick() - start < PRESENT_LAND_TIMEOUT do
        task.wait(0.1)
    end
end

-- sucht den Prompt im Geschenk (erst "OpenPrompt", sonst irgendeinen ProximityPrompt)
local function findPresentPrompt(obj)
    local prompt = obj:FindFirstChild(PRESENT_PROMPT, true)

    if prompt and prompt:IsA("ProximityPrompt") then
        return prompt
    end

    return obj:FindFirstChildWhichIsA("ProximityPrompt", true)
end

-- sucht den Geschenke-Ordner irgendwo in workspace (er muss nicht direkt darin liegen)
-- der Fund wird gemerkt; fehlt er, wird höchstens alle 2 Sekunden neu gesucht
local presentFolder = nil
local presentFolderLastSearch = 0

local function findPresentFolder()
    if presentFolder and presentFolder.Parent and presentFolder:IsDescendantOf(workspace) then
        return presentFolder
    end

    presentFolder = nil

    if tick() - presentFolderLastSearch < 2 then
        return nil
    end

    presentFolderLastSearch = tick()
    -- 1. workspace.Runtime.SantaPresents (dort liegt er im Spiel), 2. direkt in workspace, 3. irgendwo in workspace
    local runtime = workspace:FindFirstChild("Runtime")

    presentFolder = (runtime and runtime:FindFirstChild(PRESENT_FOLDER))
        or workspace:FindFirstChild(PRESENT_FOLDER)
        or workspace:FindFirstChild(PRESENT_FOLDER, true)

    if presentFolder and PRESENT_SEARCH_DEBUG then
        print("[Geschenke] Ordner gefunden: " .. presentFolder:GetFullName())
    end

    return presentFolder
end

-- liefert alle vorhandenen Geschenke, das nächste zuerst
-- (es wird NICHT mehr vorausgesetzt, dass der Prompt schon geladen oder aktiv ist)
local function getPresents()
    local list = {}
    local folder = findPresentFolder()

    if not folder then
        presentDebug("Ordner " .. PRESENT_FOLDER .. " nirgends in workspace gefunden")
        return list
    end

    -- Einträge von Geschenken aufräumen, die es nicht mehr gibt
    for p in pairs(presentTried) do
        if not p.Parent then
            presentTried[p] = nil
        end
    end

    -- Kinder des Ordners (und eine Ebene tiefer, falls dort Unterordner sind)
    local candidates = {}

    for _, child in ipairs(folder:GetChildren()) do
        if child:IsA("Folder") then
            for _, sub in ipairs(child:GetChildren()) do
                table.insert(candidates, sub)
            end
        else
            table.insert(candidates, child)
        end
    end

    local total, ignored = 0, 0

    for _, obj in ipairs(candidates) do
        if isPresentObject(obj) then
            total = total + 1

            local tried = presentTried[obj]

            if tried and tick() - tried < PRESENT_IGNORE_TIME then
                ignored = ignored + 1
            else
                table.insert(list, obj)
            end
        end
    end

    if #list == 0 and total > 0 then
        presentDebug(string.format("%d Geschenke da, alle kürzlich schon besucht", total))
    end

    local root = getRoot()
    table.sort(list, function(a, b)
        local pa = getPresentPosition(a)
        local pb = getPresentPosition(b)
        if not pa then return false end
        if not pb then return true end
        return (pa - root.Position).Magnitude < (pb - root.Position).Magnitude
    end)

    return list
end

-- teleportiert den Charakter zum Geschenk selbst (gibt false zurück, wenn keine Position gefunden wurde)
local function teleportToPresent(obj)
    local pos = getPresentPosition(obj)

    if not pos then
        if PRESENT_SEARCH_DEBUG then
            print("[Geschenke] keine Position für " .. obj:GetFullName() .. ", kein Teleport")
        end
        return false
    end

    -- bei Streaming: die Gegend ums Geschenk vorab laden lassen (höchstens 2 Sekunden)
    if workspace.StreamingEnabled then
        pcall(function()
            player:RequestStreamAroundAsync(pos, 2)
        end)
    end

    local char = getCharacter()
    local root = getRoot()

    char:PivotTo(CFrame.new(pos + PRESENT_TP_OFFSET))
    root.AssemblyLinearVelocity = Vector3.zero

    if PRESENT_SEARCH_DEBUG then
        print(string.format("[Geschenke] Teleport zu %s (%.0f, %.0f, %.0f)", obj.Name, pos.X, pos.Y, pos.Z))
    end

    return true
end

-- wartet nach dem Teleport, bis der Prompt im Geschenk geladen und aktiv ist
-- gibt den Prompt zurück, sonst nil und den Grund
local function waitForPresentPrompt(obj, timeout)
    local start = tick()
    local prompt

    while presentFarm and obj.Parent and tick() - start < timeout do
        prompt = findPresentPrompt(obj)

        if prompt and prompt.Enabled then
            return prompt
        end

        task.wait(0.1)
    end

    if not obj.Parent then
        return nil, "verschwunden, bevor es geöffnet wurde"
    elseif prompt then
        return nil, "Prompt " .. prompt.Name .. " ist da, aber aus (Enabled = false)"
    end

    return nil, "kein ProximityPrompt geladen (" .. #obj:GetDescendants() .. " Objekte im Geschenk)"
end

-- teleportiert den Charakter zum Geschenk (gibt false zurück, wenn keine Position gefunden wurde)
local function teleportToPrompt(prompt)
    local pos = getPromptPosition(prompt)
    if not pos then
        if PRESENT_SEARCH_DEBUG then
            print("[Geschenke] keine Position für " .. prompt:GetFullName() .. ", kein Teleport")
        end
        return false
    end

    local char = getCharacter()
    local root = getRoot()

    char:PivotTo(CFrame.new(pos + PRESENT_TP_OFFSET))
    root.AssemblyLinearVelocity = Vector3.zero

    return true
end

local PRESENT_DEBUG = true -- true = schreibt in die Konsole (F9), wie das Geschenk geöffnet wurde
local PRESENT_CHECK_WAIT = 0.4 -- so lange wartet er nach fireproximityprompt, ob das Geschenk weg ist

-- ist das Geschenk noch zu öffnen? (Prompt noch da und aktiv)
local function promptStillOpen(prompt)
    return prompt.Parent ~= nil and prompt:IsDescendantOf(workspace) and prompt.Enabled
end

-- hält E auf dem Prompt (wie ein echter Tastendruck)
local function holdPrompt(prompt)
    return pcall(function()
        prompt:InputHoldBegin()
        task.wait(math.max(prompt.HoldDuration, 0) + 0.1)
        prompt:InputHoldEnd()
    end)
end

-- drückt E auf dem Prompt:
-- 1. fireproximityprompt (falls der Executor es hat)
-- 2. ist das Geschenk danach noch da, wird E per InputHoldBegin/InputHoldEnd gehalten
local function usePrompt(prompt)
    local name = prompt.Parent and prompt.Parent.Name or "?"

    if fireproximityprompt then
        local ok, err = pcall(fireproximityprompt, prompt)

        if PRESENT_DEBUG and not ok then
            print("[Geschenke] fireproximityprompt Fehler bei " .. name .. ": " .. tostring(err))
        end

        -- kurz warten, ob das Geschenk dadurch aufgegangen ist
        local start = tick()
        while promptStillOpen(prompt) and tick() - start < PRESENT_CHECK_WAIT do
            task.wait(0.05)
        end

        if not promptStillOpen(prompt) then
            if PRESENT_DEBUG then
                print("[Geschenke] " .. name .. " geöffnet (fireproximityprompt)")
            end
            return
        end

        if PRESENT_DEBUG then
            print("[Geschenke] " .. name .. " noch da, versuche InputHoldBegin")
        end
    end

    local ok, err = holdPrompt(prompt)

    if PRESENT_DEBUG then
        if not ok then
            print("[Geschenke] InputHoldBegin Fehler bei " .. name .. ": " .. tostring(err))
        elseif promptStillOpen(prompt) then
            print("[Geschenke] " .. name .. " ist nach beiden Versuchen noch da")
        else
            print("[Geschenke] " .. name .. " geöffnet (InputHoldBegin)")
        end
    end
end

local function startPresentFarm()
    task.spawn(function()
        while presentFarm do
            local presents = getPresents()

            if #presents > 0 then
                -- Stelle merken, an der er vor den Geschenken stand
                local savedCFrame = getCharacter():GetPivot()

                -- Snowflake-Farm pausieren und kurz warten, bis er stillsteht
                local hadJetpack = autofarm
                presentMode = true

                local waitStart = tick()
                while snowBusy and tick() - waitStart < 2 do
                    RunService.Heartbeat:Wait()
                end

                -- Jetpack ausführen, damit es weggeht
                if hadJetpack then
                    equipJetpack()
                    task.wait(0.5)
                end

                -- alle Geschenke nacheinander einsammeln
                while presentFarm and #presents > 0 do
                    local present = presents[1]
                    local name = present.Name

                    -- 0. ist das Geschenk schon geladen und fällt noch: erst landen lassen
                    waitForLanding(present)

                    -- 1. zum Geschenk selbst teleportieren (auch wenn es noch nicht geladen ist)
                    if present.Parent and teleportToPresent(present) then
                        task.wait(PRESENT_TP_WAIT)

                        -- 2. warten, bis der Prompt geladen und aktiv ist
                        local prompt, reason = waitForPresentPrompt(present, PRESENT_LOAD_TIMEOUT)

                        if prompt then
                            -- 3. jetzt ist es geladen: falls es noch fällt, landen lassen,
                            --    dann zur echten Stelle (der Pivot war evtl. noch die Abwurfstelle)
                            waitForLanding(present)

                            local promptPos = getPromptPosition(prompt)
                            local root = getRoot()

                            if promptPos and (promptPos - root.Position).Magnitude > 6 then
                                if PRESENT_SEARCH_DEBUG then
                                    print(string.format("[Geschenke] %s liegt %.0f Studs weiter weg, teleportiere nach",
                                        name, (promptPos - root.Position).Magnitude))
                                end

                                teleportToPrompt(prompt)
                                task.wait(0.2)
                            end

                            -- 4. E drücken
                            if presentFarm and promptStillOpen(prompt) then
                                usePrompt(prompt)
                            end
                        elseif PRESENT_SEARCH_DEBUG then
                            print("[Geschenke] " .. name .. ": " .. reason)
                        end
                    end

                    presentTried[present] = tick()

                    if PRESENT_WAIT > 0 then
                        task.wait(PRESENT_WAIT)
                    end

                    presents = getPresents()

                    -- keins mehr da? kurz warten, ob noch weitere Geschenke erscheinen
                    if #presents == 0 and PRESENT_GRACE_TIME > 0 then
                        local graceStart = tick()

                        while presentFarm and #presents == 0 and tick() - graceStart < PRESENT_GRACE_TIME do
                            task.wait(0.1)
                            presents = getPresents()
                        end
                    end
                end

                -- alle Geschenke weg:
                -- Snowflake-Farm an: zur Position RETURN_POSITION, dann das Jetpack wieder anmachen
                -- sonst: zurück dahin, wo er vorher war
                if presentFarm then
                    if autofarm then
                        teleportToReturn()
                    else
                        teleportToCFrame(savedCFrame)
                    end

                    if RETURN_WAIT > 0 then
                        task.wait(RETURN_WAIT)
                    end
                end

                if hadJetpack and autofarm then
                    equipJetpack()
                end

                presentMode = false
            end

            task.wait(0.25)
        end
    end)
end

FarmTab:CreateToggle({
    Name = "Santas Autofarm",
    Description = "Automatisches Geschenke einsammeln",
    CurrentValue = false,
    Callback = function(Value)
        presentFarm = Value
        if presentFarm then
            startPresentFarm()
        end
    end
}, "PresentAutofarm")

-- ==================== SCHNEEMANN-AUTOFARM ====================
-- Drückt F, um einen Schneemann zu bauen, und prüft in workspace.PlayerSnowmen,
-- ob ein neuer Schneemann von dir erscheint (die Schneemänner anderer Spieler liegen auch dort,
-- deshalb zählt nur einer, der nachweislich dir gehört oder bei dem du der nächste Spieler bist).
-- Erst wenn er gebaut ist, dreht er sich um 180°.
-- Danach wartet er SNOWMAN_COOLDOWN Sekunden (oder bis dein Schneemann wieder verschwindet)
-- und baut den nächsten. Dazwischen läuft er geradeaus.
-- Er pausiert, solange der Snowflake- oder der Geschenke-Autofarm den Charakter steuert.

local okVim, VirtualInputManager = pcall(function()
    return game:GetService("VirtualInputManager")
end)

-- drückt die Taste F
local function pressF()
    local ok = false

    if okVim and VirtualInputManager then
        ok = pcall(function()
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.F, false, game)
            task.wait(0.05)
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F, false, game)
        end)
    end

    -- Ersatz, falls dein Executor keyboard-Funktionen hat (0x46 = F)
    if not ok and keypress and keyrelease then
        pcall(function()
            keypress(0x46)
            task.wait(0.05)
            keyrelease(0x46)
        end)
    end
end

-- alle Schneemänner aller Spieler in workspace.PlayerSnowmen
local function getSnowmen()
    local set = {}
    local folder = workspace:FindFirstChild(SNOWMAN_FOLDER)

    if folder then
        for _, obj in ipairs(folder:GetDescendants()) do
            if obj.Name == SNOWMAN_NAME and (obj:IsA("Model") or obj:IsA("BasePart")) then
                set[obj] = true
            end
        end
    end

    return set
end

-- prüft, ob ein Schneemann nachweislich dir gehört (Name oder ID in Attribut oder Wert)
local function belongsToMe(obj)
    local function matches(v)
        return v == player or v == player.Character or v == player.Name
            or v == player.DisplayName or v == player.UserId or v == tostring(player.UserId)
    end

    for _, v in pairs(obj:GetAttributes()) do
        if matches(v) then
            return true
        end
    end

    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("ValueBase") and matches(d.Value) then
            return true
        end

        for _, v in pairs(d:GetAttributes()) do
            if matches(v) then
                return true
            end
        end
    end

    return string.find(obj.Name, player.Name, 1, true) ~= nil
end

-- prüft, ob ein Schneemann nah bei dir steht und kein anderer Spieler näher dran ist als du
local function isClosestToMe(obj)
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local pos = getPosition(obj)

    if not root or not pos then
        return false
    end

    local myDistance = (pos - root.Position).Magnitude

    if myDistance > SNOWMAN_NEAR then
        return false
    end

    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player then
            local otherRoot = other.Character and other.Character:FindFirstChild("HumanoidRootPart")

            if otherRoot and (pos - otherRoot.Position).Magnitude < myDistance then
                return false
            end
        end
    end

    return true
end

-- drückt F und wartet kurz, ob ein neuer Schneemann von dir erscheint
-- (gibt den Schneemann zurück oder nil)
local function tryBuildSnowman()
    local before = getSnowmen()

    pressF()

    local startTime = tick()
    while snowmanFarm and tick() - startTime < SNOWMAN_DETECT_TIME do
        task.wait(0.1)

        for obj in pairs(getSnowmen()) do
            if not before[obj] and obj.Parent and (belongsToMe(obj) or isClosestToMe(obj)) then
                return obj
            end
        end
    end

    return nil
end

-- dreht den Charakter um 180°
local function turnAround()
    local char = player.Character

    if char then
        char:PivotTo(char:GetPivot() * CFrame.Angles(0, math.pi, 0))
    end
end

local function startSnowmanFarm()
    -- Schleife 1: F drücken und auf den neuen Schneemann warten
    task.spawn(function()
        while snowmanFarm do
            if autofarm or presentMode then
                task.wait(0.2)
            else
                local built = tryBuildSnowman()

                if built then
                    -- Schneemann steht: erst jetzt um 180° drehen
                    turnAround()

                    -- dann warten, bis die Wartezeit um ist oder der Schneemann wieder verschwindet
                    local waitStart = tick()
                    while snowmanFarm and built.Parent and tick() - waitStart < SNOWMAN_COOLDOWN do
                        task.wait(0.2)
                    end
                else
                    -- nichts erkannt: nach kurzer Pause nochmal drücken
                    local waitStart = tick()
                    while snowmanFarm and tick() - waitStart < SNOWMAN_RETRY do
                        task.wait(0.1)
                    end
                end
            end
        end
    end)

    -- Schleife 2: geradeaus laufen (in die Richtung, in die der Charakter gerade schaut)
    task.spawn(function()
        while snowmanFarm do
            RunService.Heartbeat:Wait()

            if SNOWMAN_WALK and not autofarm and not presentMode then
                local char = player.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")
                local humanoid = char and char:FindFirstChildOfClass("Humanoid")

                if root and humanoid then
                    local look = root.CFrame.LookVector
                    humanoid:Move(Vector3.new(look.X, 0, look.Z), false)
                end
            end
        end

        -- ausgeschaltet: Laufen stoppen
        local char = player.Character
        local humanoid = char and char:FindFirstChildOfClass("Humanoid")

        if humanoid and not autofarm and not presentMode then
            humanoid:Move(Vector3.zero, false)
        end
    end)
end

FarmTab:CreateToggle({
    Name = "Schneemann Autofarm",
    Description = "Baut Automatisch Schneemänner",
    CurrentValue = false,
    Callback = function(Value)
        snowmanFarm = Value
        if snowmanFarm then
            startSnowmanFarm()
        end
    end
}, "SnowmanAutofarm")

-- ==================== FISCHEN-AUTOFARM ====================
-- Übernommen aus deinem Rere-Hub (Auto Fish): sucht RegionFrame und FishLabel in der PlayerGui
-- und hält die linke Maustaste, damit der Fisch im Bereich bleibt.
-- Steuerung im Minispiel (FISH_SMOOTH):
--   true  = gleichmäßig: aus Abstand und Geschwindigkeit von RegionFrame und FishLabel wird ein
--           Anteil berechnet (0 bis 1), zu dem die Maus gehalten wird (in kleinen Schritten gemischt)
--   false = wie im Original: drücken ab einem Abstand, loslassen unter einem anderen
-- Läuft kein Minispiel, wirft er die Angel selbst aus (FISH_AUTO_CAST), und zwar FISH_CAST_DELAY
-- Sekunden nach dem Ende des letzten Minispiels (das Spiel gibt 8 Sekunden zum Weiterangeln).
-- Nach dem Wurf achtet er auf zwei Sounds (FISH_USE_SPLASH_SOUND):
--   "Fishing Splash"    = der Wurf ist gestartet, er wartet auf das Minispiel
--   "Fishing Cast Fail" = der Wurf ist fehlgeschlagen, er wirft gleich neu aus
-- Kommt kein Wurf-Sound, gilt der Wurf ebenfalls als abgebrochen. Nach FISH_CAST_TIMEOUT Sekunden
-- (ab dem Wurf-Sound) ohne Minispiel wirft er ebenfalls neu aus.
-- Klickmodus "virtual": Klick per VirtualInputManager an einem Bildschirmpunkt. Der Klickpunkt:
--   1. der Punkt FISH_CAST_DISTANCE Studs vor dem Charakter (in seiner Blickrichtung, auf Bodenhöhe)
--   2. sonst mitten im Angelbereich (workspace.Environment.PointOfInterest.Fishing.Untitled)
--   3. sonst der feste Punkt (FISH_CLICK_X / FISH_CLICK_Y)
-- Klickmodus "real": Klick dort, wo dein Mauszeiger gerade steht (wie im Original).
-- Außerdem rüstet er die Angel (FISH_ROD_NAME) automatisch aus, solange der Fischen-Farm an ist
-- und du in der Fisch-Arena bist (Angelbereich plus FISH_ARENA_MARGIN), und nie, solange der
-- Snowflake- oder Geschenke-Autofarm läuft, weil dort das Jetpack gebraucht wird.

local fishHolding = false
local clickX, clickY = 0, 0 -- Bildschirmpunkt des letzten Klicks (zum Loslassen an derselben Stelle)

-- sucht den Angelbereich (workspace.Environment.PointOfInterest.Fishing.Untitled)
local function findFishArea()
    local node = workspace

    for _, name in ipairs(FISH_AREA_PATH) do
        node = node and node:FindFirstChild(name)
    end

    return node
end

-- Mitte und Größe des Angelbereichs (nil, wenn nichts zum Messen da ist)
local function getAreaCenter(area)
    if area:IsA("Model") then
        local cf, size = area:GetBoundingBox()
        return cf.Position, size
    elseif area:IsA("BasePart") then
        return area.Position, area.Size
    end

    -- Ordner o. ä.: Mitte aller Parts darin
    local minV
    local maxV

    for _, d in ipairs(area:GetDescendants()) do
        if d:IsA("BasePart") then
            local p = d.Position

            if minV then
                minV = Vector3.new(math.min(minV.X, p.X), math.min(minV.Y, p.Y), math.min(minV.Z, p.Z))
                maxV = Vector3.new(math.max(maxV.X, p.X), math.max(maxV.Y, p.Y), math.max(maxV.Z, p.Z))
            else
                minV = p
                maxV = p
            end
        end
    end

    if minV then
        return (minV + maxV) / 2, maxV - minV
    end

    return nil
end

-- Bildschirmpunkt FISH_CAST_DISTANCE Studs vor dem Charakter (in seiner Blickrichtung, auf Bodenhöhe)
-- (gibt nil zurück, wenn der Punkt nicht im Bild ist)
local function getPointAheadOfCharacter()
    local camera = workspace.CurrentCamera
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")

    if not camera or not root then
        return nil
    end

    local look = root.CFrame.LookVector
    local forward = Vector3.new(look.X, 0, look.Z)

    if forward.Magnitude < 0.01 then
        return nil
    end

    forward = forward.Unit

    local target = root.Position + forward * FISH_CAST_DISTANCE + Vector3.new(0, FISH_CLICK_HEIGHT, 0)
    local screen, onScreen = camera:WorldToScreenPoint(target)

    if onScreen then
        return screen.X, screen.Y
    end

    return nil
end

-- Bildschirmpunkt für den Klick im Modus "virtual" (und woher er kommt):
-- 1. vor dem Charakter, 2. Mitte des Angelbereichs, 3. fester Punkt
local function getClickPosition()
    local camera = workspace.CurrentCamera
    local size = camera and camera.ViewportSize or Vector2.new(1920, 1080)

    -- 1. Punkt vor dem Charakter
    if FISH_CLICK_AHEAD then
        local x, y = getPointAheadOfCharacter()

        if x then
            return x, y, "vor dem Charakter, " .. FISH_CAST_DISTANCE .. " Studs weit"
        end
    end

    -- 2. Mitte des Angelbereichs
    if FISH_CLICK_AT_AREA and camera then
        local area = findFishArea()
        local center = area and getAreaCenter(area)

        if center then
            local screen, onScreen = camera:WorldToScreenPoint(center)

            if onScreen then
                return screen.X, screen.Y, "Angelbereich"
            end
        end
    end

    -- 3. fester Punkt
    return size.X * FISH_CLICK_X, size.Y * FISH_CLICK_Y, "fester Punkt"
end

-- prüft, ob der Klick im eingestellten Modus möglich ist
local function canClick()
    if FISH_CLICK_MODE == "virtual" and okVim and VirtualInputManager then
        return true
    end

    return mouse1press ~= nil and mouse1release ~= nil
end

-- bewegt die (virtuelle) Maus an einen Bildschirmpunkt
local function moveMouse(x, y)
    if okVim and VirtualInputManager then
        pcall(function()
            VirtualInputManager:SendMouseMoveEvent(x, y, game)
        end)
    end
end

-- drückt die linke Maustaste (quiet = keine Konsolenmeldung)
local function mouseDown(quiet)
    if FISH_CLICK_MODE == "virtual" and okVim and VirtualInputManager then
        local source
        clickX, clickY, source = getClickPosition()

        moveMouse(clickX, clickY)

        pcall(function()
            VirtualInputManager:SendMouseButtonEvent(clickX, clickY, 0, true, game, 0)
        end)

        if FISH_DEBUG and not quiet then
            print("[Fischen] Klick bei " .. math.floor(clickX) .. ", " .. math.floor(clickY) .. " (" .. source .. ")")
        end
    elseif mouse1press then
        pcall(mouse1press)
    end
end

-- lässt die linke Maustaste los
local function mouseUp()
    if FISH_CLICK_MODE == "virtual" and okVim and VirtualInputManager then
        pcall(function()
            VirtualInputManager:SendMouseButtonEvent(clickX, clickY, 0, false, game, 0)
        end)
    elseif mouse1release then
        pcall(mouse1release)
    end
end

-- lässt die Maustaste los (falls sie gerade gehalten wird), quiet = keine Konsolenmeldung
local function releaseMouse(quiet)
    if fishHolding then
        mouseUp()
        fishHolding = false

        if FISH_DEBUG and not quiet then
            print("[Fischen] Maus losgelassen")
        end
    end
end

-- wirft die Angel aus: Klick vor dem Charakter, FISH_CAST_HOLD Sekunden gehalten
local function castLine()
    if FISH_CLICK_MODE == "virtual" and okVim and VirtualInputManager then
        local x, y, source = getClickPosition()
        clickX, clickY = x, y

        moveMouse(x, y)

        pcall(function()
            VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 0)
        end)

        task.wait(FISH_CAST_HOLD)

        pcall(function()
            VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 0)
        end)

        if FISH_DEBUG then
            print("[Fischen] Angel ausgeworfen bei " .. math.floor(x) .. ", " .. math.floor(y) .. " (" .. source .. ")")
        end
    elseif mouse1press and mouse1release then
        pcall(mouse1press)
        task.wait(FISH_CAST_HOLD)
        pcall(mouse1release)

        if FISH_DEBUG then
            print("[Fischen] Angel ausgeworfen (Klick dort, wo dein Mauszeiger steht)")
        end
    end
end

-- prüft, ob du in der Fisch-Arena bist
-- (FISH_ARENA_POSITION, sonst der Angelbereich plus FISH_ARENA_MARGIN, sonst immer "ja")
local function isInFishArena()
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")

    if not root then
        return false
    end

    if FISH_ARENA_POSITION then
        return (root.Position - FISH_ARENA_POSITION).Magnitude <= FISH_ARENA_RADIUS
    end

    local area = findFishArea()
    local center
    local size

    if area then
        center, size = getAreaCenter(area)
    end

    if center then
        local flat = Vector3.new(root.Position.X - center.X, 0, root.Position.Z - center.Z)
        local radius = math.max(size.X, size.Z) / 2 + FISH_ARENA_MARGIN

        return flat.Magnitude <= radius
    end

    return true
end

-- prüft, ob die Angel gerade ausgerüstet ist
local function isRodEquipped()
    local char = player.Character

    return char ~= nil and char:FindFirstChild(FISH_ROD_NAME) ~= nil
end

-- rüstet die Angel aus dem Backpack aus, falls sie nicht schon ausgerüstet ist
local function equipFishingRod()
    local char = player.Character
    local humanoid = char and char:FindFirstChildOfClass("Humanoid")

    if not humanoid then
        return false
    end

    -- schon ausgerüstet?
    if char:FindFirstChild(FISH_ROD_NAME) then
        return true
    end

    local backpack = player:FindFirstChild("Backpack")
    local rod = backpack and backpack:FindFirstChild(FISH_ROD_NAME)

    if rod then
        humanoid:EquipTool(rod)

        if FISH_DEBUG then
            print("[Fischen] Angel ausgerüstet: " .. FISH_ROD_NAME)
        end

        return true
    end

    return false
end

-- sucht ein UI-Objekt anhand des Namens in der PlayerGui
local function findGuiObject(name)
    local playerGui = player:FindFirstChild("PlayerGui")

    if not playerGui then
        return nil
    end

    for _, obj in ipairs(playerGui:GetDescendants()) do
        if obj.Name == name then
            return obj
        end
    end

    return nil
end

-- prüft, ob ein UI-Objekt wirklich sichtbar ist (es selbst und alle Elternteile)
local function isShown(obj)
    local node = obj

    while node and node ~= game do
        if node:IsA("GuiObject") and not node.Visible then
            return false
        end

        if node:IsA("LayerCollector") and not node.Enabled then
            return false
        end

        node = node.Parent
    end

    return true
end

-- liefert RegionFrame und FishLabel, wenn das Minispiel gerade sichtbar ist (sonst nil)
local function getMinigame()
    local regionFrame = findGuiObject("RegionFrame")
    local fishLabel = findGuiObject("FishLabel")

    if regionFrame and fishLabel and isShown(regionFrame) and isShown(fishLabel) then
        return regionFrame, fishLabel
    end

    return nil
end

-- ---------- Sounds "Fishing Splash" und "Fishing Cast Fail" (zeigen, wie der Wurf ausgegangen ist) ----------
-- Beide Sounds liegen ohne Parent in nil und werden mit getnilinstances gefunden.

local sounds = {
    splash = {name = FISH_SPLASH_NAME, sound = nil, time = 0, connections = {}},
    fail = {name = FISH_FAIL_NAME, sound = nil, time = 0, connections = {}},
}
local soundsLastTry = 0 -- Zeitpunkt der letzten Suche nach den Sounds

-- trennt die Verbindungen zu einem Sound und vergisst ihn
local function unhookSound(entry)
    for _, c in ipairs(entry.connections) do
        pcall(function()
            c:Disconnect()
        end)
    end

    entry.connections = {}
    entry.sound = nil
end

-- vergisst beide Sounds (die Suche beginnt beim nächsten Mal neu)
local function unhookSounds()
    for _, entry in pairs(sounds) do
        unhookSound(entry)
    end

    soundsLastTry = 0
end

-- hört auf das "Played"-Ereignis eines Sounds
local function attachSound(entry, sound)
    entry.sound = sound

    local function markPlayed()
        entry.time = tick()
    end

    pcall(function()
        table.insert(entry.connections, sound.Played:Connect(markPlayed))
    end)

    pcall(function()
        table.insert(entry.connections, sound:GetPropertyChangedSignal("Playing"):Connect(function()
            if sound.Playing then
                markPlayed()
            end
        end))
    end)

    if FISH_DEBUG then
        print("[Fischen] Sound gefunden: " .. entry.name)
    end
end

-- sucht fehlende Sounds in einem Durchgang durch alle Instanzen ohne Parent
-- (höchstens einmal pro Sekunde, weil die Suche sonst zu viel Zeit kostet)
local function hookSounds()
    local missing = false

    for _, entry in pairs(sounds) do
        if not entry.sound then
            missing = true
        end
    end

    if not missing or not getnilinstances or tick() - soundsLastTry < 1 then
        return
    end

    soundsLastTry = tick()

    local ok, list = pcall(getnilinstances)

    if not ok or type(list) ~= "table" then
        return
    end

    for _, v in next, list do
        pcall(function()
            if v.ClassName == "Sound" then
                for _, entry in pairs(sounds) do
                    if not entry.sound and v.Name == entry.name then
                        attachSound(entry, v)
                    end
                end
            end
        end)
    end
end

-- spielt der Sound gerade oder wurde er seit "since" gespielt?
local function soundPlayed(entry, since)
    if not entry.sound then
        return false
    end

    if entry.time >= since then
        return true
    end

    local ok, playing = pcall(function()
        return entry.sound.IsPlaying
    end)

    return ok and playing == true
end

-- ---------- Schnur erkennen (workspace.Runtime.FishingRopeVisuals / FishingBaits) ----------
-- Ist die Angel draußen, liegt dort ein Objekt (Schnur bzw. Köder). Daran sieht er,
-- ob der Wurf geklappt hat und ob die Schnur wieder eingeholt wurde.
-- Die Objekte aller Spieler liegen dort, deshalb zählt nur eins, das dir gehört
-- oder bei dem du der nächste Spieler bist.
-- Erst wenn eine Schnur einmal sicher erkannt wurde, verlässt er sich darauf
-- (sonst verhält er sich wie vorher, damit er nicht ständig neu auswirft).

local FISH_USE_LINE_VISUAL = true -- true = Wurf an der Schnur erkennen
local FISH_VISUAL_FOLDERS = {"FishingRopeVisuals", "FishingBaits"} -- Ordner in workspace.Runtime
local FISH_VISUAL_RADIUS = 60 -- so weit darf die Schnur von dir weg sein, um als deine zu zählen
local FISH_LINE_GONE_RETRY = 1 -- ist die Schnur ohne Minispiel weg, wirft er nach so vielen Sekunden neu aus
local FISH_EQUIP_DELAY = 1 -- so lange wartet er nach dem Ausrüsten der Angel, bevor er auswirft
local FISH_LINE_TIMEOUT = 1 -- funktioniert die Schnur-Erkennung: kommt so lange (Sekunden) keine Schnur, gilt der Wurf als fehlgeschlagen

local fishVisualWorks = false -- true, sobald eine Schnur einmal sicher erkannt wurde
local fishSoundsMissingShown = false

-- alle Schnur-/Köder-Objekte aller Spieler
local function getFishVisualObjects()
    local set = {}
    local runtime = workspace:FindFirstChild("Runtime")

    if not runtime then
        return set
    end

    for _, name in ipairs(FISH_VISUAL_FOLDERS) do
        local folder = runtime:FindFirstChild(name)

        if folder then
            for _, child in ipairs(folder:GetChildren()) do
                set[child] = true
            end
        end
    end

    return set
end

-- Position eines Schnur-/Köder-Objekts
local function fishVisualPosition(obj)
    if obj:IsA("BasePart") then
        return obj.Position
    elseif obj:IsA("Model") then
        return obj:GetPivot().Position
    elseif obj:IsA("Attachment") then
        return obj.WorldPosition
    end

    local part = obj:FindFirstChildWhichIsA("BasePart", true)
    if part then
        return part.Position
    end

    local att = obj:FindFirstChildWhichIsA("Attachment", true)
    if att then
        return att.WorldPosition
    end

    return nil
end

-- gehört die Schnur dir? (Name/ID darin oder du bist der nächste Spieler)
local function isMyFishVisual(obj)
    if belongsToMe(obj) then
        return true
    end

    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local pos = fishVisualPosition(obj)

    if not root or not pos then
        return false
    end

    local myDistance = (pos - root.Position).Magnitude

    if myDistance > FISH_VISUAL_RADIUS then
        return false
    end

    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player then
            local otherRoot = other.Character and other.Character:FindFirstChild("HumanoidRootPart")

            if otherRoot and (pos - otherRoot.Position).Magnitude < myDistance then
                return false
            end
        end
    end

    return true
end

-- deine Schnur, die neu ist (nicht in "before"); ohne "before": irgendeine deiner Schnüre
local function findMyFishVisual(before)
    for obj in pairs(getFishVisualObjects()) do
        if obj.Parent and not (before and before[obj]) and isMyFishVisual(obj) then
            return obj
        end
    end

    return nil
end

-- wartet nach dem Wurf, ob er geklappt hat
-- gibt true (und die Schnur, falls erkannt) zurück, wenn der Wurf läuft oder nicht prüfbar ist,
-- false, wenn er fehlgeschlagen ist
local function waitForCastResult(before)
    local start = tick()

    local useSound = FISH_USE_SPLASH_SOUND and getnilinstances ~= nil
    if useSound then
        hookSounds()
    end

    local splashKnown = useSound and sounds.splash.sound ~= nil
    local failKnown = useSound and sounds.fail.sound ~= nil

    if useSound and not splashKnown and not failKnown and FISH_DEBUG and not fishSoundsMissingShown then
        fishSoundsMissingShown = true
        print("[Fischen] Sounds nicht gefunden, der Wurf wird an der Schnur geprüft")
    end

    -- wird die Schnur sicher erkannt, reicht eine kurze Wartezeit (sie erscheint sofort nach einem guten Wurf)
    local timeout = fishVisualWorks and FISH_LINE_TIMEOUT or FISH_SPLASH_TIMEOUT

    while fishFarm and tick() - start < timeout do
        -- Fehlschlag-Sound? Dann ist der Wurf fehlgeschlagen.
        if failKnown and soundPlayed(sounds.fail, start) then
            if FISH_DEBUG then
                print("[Fischen] Fehlschlag-Sound: Wurf fehlgeschlagen")
            end
            return false
        end

        -- neue Schnur von dir? Dann ist der Wurf draußen.
        if FISH_USE_LINE_VISUAL then
            local visual = findMyFishVisual(before)

            if visual then
                if not fishVisualWorks then
                    fishVisualWorks = true

                    if FISH_DEBUG then
                        print("[Fischen] Schnur erkannt (" .. visual:GetFullName() .. "), ab jetzt wird der Wurf daran geprüft")
                    end
                elseif FISH_DEBUG then
                    print("[Fischen] Schnur ist draußen")
                end

                return true, visual
            end
        end

        -- Wurf-Sound? Dann ist der Wurf gestartet.
        if splashKnown and soundPlayed(sounds.splash, start) then
            if FISH_DEBUG then
                print("[Fischen] Wurf-Sound: Wurf gestartet")
            end
            return true
        end

        -- Minispiel schon da? Dann lief der Wurf.
        if getMinigame() then
            return true
        end

        task.wait(0.1)
    end

    if not fishFarm then
        return false
    end

    -- Schnur-Erkennung funktioniert und es kam keine Schnur: Wurf fehlgeschlagen
    if fishVisualWorks then
        if FISH_DEBUG then
            print("[Fischen] Keine Schnur nach dem Wurf: fehlgeschlagen, werfe neu aus")
        end
        return false
    end

    if splashKnown then
        -- der Wurf-Sound kam nicht: Wurf abgebrochen, beim nächsten Mal Sounds neu suchen
        unhookSounds()

        if FISH_DEBUG then
            print("[Fischen] Kein Wurf-Sound: Wurf abgebrochen")
        end
        return false
    end

    -- nichts prüfbar: annehmen, dass der Wurf läuft
    return true
end

local function startFishFarm()
    if not canClick() then
        warn("[German Voice Hub] Fischen: Es gibt keine Möglichkeit zu klicken (weder VirtualInputManager noch mouse1press/mouse1release)")
        return
    end

    -- Angel automatisch ausrüsten (nicht, solange das Jetpack gebraucht wird)
    task.spawn(function()
        while fishFarm do
            if not autofarm and not presentMode and isInFishArena() then
                pcall(equipFishingRod)
            end

            task.wait(1)
        end
    end)

    task.spawn(function()
        print("[German Voice Hub] Predictive Auto Fish enabled (Klickmodus: " .. FISH_CLICK_MODE .. ", Steuerung: " .. (FISH_SMOOTH and "gleichmäßig" or "wie im Original") .. ")")

        local nextCast = 0 -- ab dann darf die Angel (wieder) ausgeworfen werden
        local castStartedAt = 0 -- Zeitpunkt, an dem der Wurf gestartet ist (Wurf-Sound), 0 = kein Wurf läuft
        local minigameEndedAt = 0 -- Zeitpunkt, an dem das letzte Minispiel zu Ende war, 0 = noch keins gespielt
        local castVisual = nil -- deine Schnur vom letzten Wurf (wenn erkannt)
        local rodSince = nil -- seit wann die Angel ausgerüstet ist
        local firstCast = true -- beim ersten Wurf prüfen, ob die Schnur schon draußen ist

        while fishFarm do
            local regionFrame, fishLabel = getMinigame()

            if regionFrame then
                -- Minispiel läuft
                if FISH_DEBUG then
                    if castStartedAt > 0 then
                        print(string.format("[Fischen] Minispiel kam %.1f Sekunden nach dem Wurf", tick() - castStartedAt))
                    end

                    print("[Fischen] Minispiel läuft: " .. regionFrame:GetFullName() .. " und " .. fishLabel:GetFullName())
                end

                castStartedAt = 0
                castVisual = nil
                firstCast = false

                local lastRegionY
                local lastFishY
                local lastTime
                local regionVelocity = 0
                local fishVelocity = 0
                local acc = 0 -- Sammler für die gleichmäßige Steuerung (mischt Drücken und Loslassen)

                while fishFarm and regionFrame.Parent and fishLabel.Parent and isShown(regionFrame) and isShown(fishLabel) do
                    local now = tick()

                    local regionY = regionFrame.AbsolutePosition.Y
                        + regionFrame.AbsoluteSize.Y / 2

                    local fishY = fishLabel.AbsolutePosition.Y
                        + fishLabel.AbsoluteSize.Y / 2

                    -- Geschwindigkeit von Bereich und Fisch (geglättet)
                    if lastRegionY and lastFishY then
                        -- gleichmäßig: echte vergangene Zeit, wie im Original: fester Schritt
                        local dt = FISH_UPDATE_INTERVAL
                        local keep = 0.5

                        if FISH_SMOOTH then
                            dt = math.max(now - lastTime, 0.001)
                            keep = FISH_VELOCITY_SMOOTH
                        end

                        regionVelocity = regionVelocity * keep
                            + (regionY - lastRegionY) / dt * (1 - keep)

                        fishVelocity = fishVelocity * keep
                            + (fishY - lastFishY) / dt * (1 - keep)
                    end

                    lastRegionY = regionY
                    lastFishY = fishY
                    lastTime = now

                    if FISH_SMOOTH then
                        -- Abstand (positiv = Bereich liegt unter dem Fisch, also hochdrücken)
                        -- und Geschwindigkeitsunterschied (positiv = Bereich fällt schneller als der Fisch)
                        local positionError = regionY - (fishY + FISH_OFFSET)
                        local velocityError = regionVelocity - fishVelocity

                        -- Anteil der Zeit, zu dem die Maus gehalten wird (0 bis 1)
                        local share = math.clamp(FISH_HOVER + FISH_KP * positionError + FISH_KD * velocityError, 0, 1)

                        -- in Schritten mischen: gehalten wird, sobald der Sammler 1 erreicht
                        acc = acc + share

                        if acc >= 1 then
                            acc = acc - 1

                            if not fishHolding then
                                mouseDown(true)
                                fishHolding = true
                            end
                        else
                            releaseMouse(true)
                        end
                    else
                        -- Steuerung wie im Original
                        local predictedRegion = regionY + regionVelocity * FISH_LOOKAHEAD
                        local predictedFish = fishY + fishVelocity * FISH_LOOKAHEAD + FISH_OFFSET
                        local difference = predictedRegion - predictedFish

                        if difference > FISH_START_THRESHOLD then
                            if not fishHolding then
                                mouseDown()
                                fishHolding = true

                                if FISH_DEBUG then
                                    print("[Fischen] Maus gedrückt (Abstand " .. math.floor(difference) .. ")")
                                end
                            end
                        elseif difference < FISH_STOP_THRESHOLD then
                            releaseMouse()
                        end
                    end

                    task.wait(FISH_UPDATE_INTERVAL)
                end

                releaseMouse()

                -- nach dem Minispiel FISH_CAST_DELAY Sekunden warten, dann neu auswerfen
                minigameEndedAt = tick()
                nextCast = minigameEndedAt + FISH_CAST_DELAY

                if FISH_DEBUG then
                    print("[Fischen] Minispiel vorbei, neuer Wurf in " .. FISH_CAST_DELAY .. " Sekunden")
                end
            else
                -- seit wann ist die Angel ausgerüstet? (direkt nach dem Ausrüsten klappt der Wurf oft nicht)
                if isRodEquipped() then
                    rodSince = rodSince or tick()
                else
                    rodSince = nil
                end

                -- Schnur war draußen und ist ohne Minispiel wieder weg: gleich neu auswerfen
                if castVisual and not castVisual.Parent then
                    castVisual = nil
                    castStartedAt = 0
                    nextCast = math.min(nextCast, tick() + FISH_LINE_GONE_RETRY)

                    if FISH_DEBUG then
                        print("[Fischen] Schnur ist ohne Minispiel weg, werfe gleich neu aus")
                    end
                end

                -- kein Minispiel: Angel auswerfen, wenn es Zeit ist und alles passt
                if FISH_AUTO_CAST
                    and tick() >= nextCast
                    and not autofarm
                    and not presentMode
                    and isInFishArena()
                    and rodSince
                    and tick() - rodSince >= FISH_EQUIP_DELAY then
                    -- beim Start: ist deine Schnur schon draußen, nicht klicken (sonst holt er sie ein)
                    local existing = firstCast and FISH_USE_LINE_VISUAL and findMyFishVisual(nil)
                    firstCast = false

                    if existing then
                        castVisual = existing
                        castStartedAt = tick()
                        nextCast = castStartedAt + FISH_CAST_TIMEOUT

                        if FISH_DEBUG then
                            print("[Fischen] Schnur ist schon draußen, warte auf das Minispiel")
                        end
                    else
                        if FISH_DEBUG and minigameEndedAt > 0 then
                            print(string.format("[Fischen] Wurf %.1f Sekunden nach dem Minispiel", tick() - minigameEndedAt))
                        end

                        minigameEndedAt = 0

                        local before = getFishVisualObjects()

                        castLine()

                        local ok, visual = waitForCastResult(before)

                        if ok then
                            -- Wurf gestartet: ab jetzt FISH_CAST_TIMEOUT Sekunden auf das Minispiel warten,
                            -- danach wirft er neu aus (oder früher, wenn die Schnur verschwindet)
                            castStartedAt = tick()
                            castVisual = visual
                            nextCast = castStartedAt + FISH_CAST_TIMEOUT
                        else
                            -- Wurf fehlgeschlagen oder abgebrochen: gleich neu auswerfen
                            castStartedAt = 0
                            castVisual = nil
                            nextCast = tick() + FISH_CAST_RETRY
                        end
                    end
                end

                task.wait(0.2)
            end
        end

        releaseMouse()
        print("[German Voice Hub] Auto Fish stopped")
    end)
end

FarmTab:CreateToggle({
    Name = "Fischen Autofarm",
    Description = "Automatisches Fischen",
    CurrentValue = false,
    Callback = function(Value)
        fishFarm = Value
        if fishFarm then
            startFishFarm()
        else
            releaseMouse()
        end
    end
}, "FishAutofarm")

-- ==================== EINSTELLUNGEN ====================
-- Eigener Tab mit Anti-AFK, Auto-Reload, Rejoin, Server Hop und Configs.

local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local SettingsTab = Window:CreateTab({
    Name = "Einstellungen",
    Icon = "settings",
    ImageSource = "Material",
    ShowTitle = true
})

-- kleine Benachrichtigung oben rechts
local function notify(title, content, icon)
    pcall(function()
        Luna:Notification({
            Title = title,
            Content = content,
            Icon = icon or "info",
            ImageSource = "Material"
        })
    end)
end

-- ---------- Anti-AFK ----------
-- Verhindert den Roblox-Rauswurf wegen Inaktivität (nach etwa 20 Minuten ohne Eingabe).
-- Wenn Roblox "Idled" meldet, wird ein virtueller Klick ausgelöst.

local antiAfk = true
local VirtualUser = game:GetService("VirtualUser")

table.insert(connections, player.Idled:Connect(function()
    if not antiAfk then
        return
    end

    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end))

SettingsTab:CreateToggle({
    Name = "Anti-AFK",
    Description = "Verhindert den Rauswurf wegen Inaktivität (nach ca. 20 Minuten)",
    CurrentValue = true,
    Callback = function(Value)
        antiAfk = Value
    end
}, "AntiAFK")

-- ---------- Hub-Nutzer erkennen ----------
-- Scripts anderer Spieler kann man nicht sehen. Deshalb spielt jede Kopie des Hubs auf dem
-- eigenen Charakter eine unsichtbare Marker-Animation ab (Gewicht fast 0). Animationen des
-- eigenen Charakters werden an alle Spieler übertragen: Sieht dein Hub diese Animation bei
-- einem anderen Spieler, benutzt der auch den Hub (mit dieser oder einer neueren Version).
-- Nur der Owner (OWNER_ID) bekommt die Meldungen. Alle anderen Kopien senden nur die
-- Marker-Animation, damit der Owner sie erkennt, zeigen selbst aber nichts an.

local HUB_MARKER_ID = "rbxassetid://9203476581" -- Erkennungsmerkmal, in allen Kopien gleich lassen
local OWNER_ID = 1240663944 -- nur dieser Spieler bekommt die Hub-Nutzer-Meldungen
local isOwner = player.UserId == OWNER_ID

local detectHubUsers = true
local markerTrack = nil
local announcedUsers = {} -- jeder Spieler wird nur einmal gemeldet

local function stopMarker()
    local track = markerTrack
    markerTrack = nil

    if track then
        pcall(function()
            track:Stop(0)
        end)
    end
end

local function playMarker(character)
    if not detectHubUsers or not character then
        return
    end

    task.spawn(function()
        local humanoid = character:WaitForChild("Humanoid", 10)
        local animator = humanoid and humanoid:WaitForChild("Animator", 10)

        if not animator or not detectHubUsers or character ~= player.Character then
            return
        end

        stopMarker()

        local animation = Instance.new("Animation")
        animation.AnimationId = HUB_MARKER_ID

        local ok, track = pcall(function()
            return animator:LoadAnimation(animation)
        end)

        if not ok or not track then
            return
        end

        track.Priority = Enum.AnimationPriority.Core
        track.Looped = true
        track:Play(0, 0.001, 1) -- fast kein Gewicht: verändert die Bewegung nicht sichtbar
        markerTrack = track

        -- falls das Spiel alle Animationen stoppt: neu starten
        track.Stopped:Connect(function()
            if markerTrack == track and detectHubUsers and character == player.Character then
                task.wait(1)
                if markerTrack == track then
                    playMarker(character)
                end
            end
        end)
    end)
end

local function isMarkerTrack(track)
    local ok, id = pcall(function()
        return track.Animation.AnimationId
    end)

    return ok and id == HUB_MARKER_ID
end

local function announceHubUser(plr)
    if announcedUsers[plr] or not detectHubUsers then
        return
    end

    announcedUsers[plr] = true
    notify("Hub-Nutzer", plr.DisplayName .. " (@" .. plr.Name .. ") benutzt auch den German Voice Hub", "group")
end

local function watchCharacter(plr, character)
    task.spawn(function()
        local humanoid = character:WaitForChild("Humanoid", 10)
        local animator = humanoid and humanoid:WaitForChild("Animator", 10)

        if not animator then
            return
        end

        table.insert(connections, animator.AnimationPlayed:Connect(function(track)
            if isMarkerTrack(track) then
                announceHubUser(plr)
            end
        end))

        for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
            if isMarkerTrack(track) then
                announceHubUser(plr)
                break
            end
        end
    end)
end

local function watchPlayer(plr)
    if plr == player then
        return
    end

    if plr.Character then
        watchCharacter(plr, plr.Character)
    end

    table.insert(connections, plr.CharacterAdded:Connect(function(character)
        watchCharacter(plr, character)
    end))
end

-- nur der Owner beobachtet die anderen Spieler und bekommt die Meldungen
if isOwner then
    for _, plr in ipairs(Players:GetPlayers()) do
        watchPlayer(plr)
    end

    table.insert(connections, Players.PlayerAdded:Connect(watchPlayer))
    table.insert(connections, Players.PlayerRemoving:Connect(function(plr)
        announcedUsers[plr] = nil
    end))
end

-- eigene Markierung, auch nach jedem Respawn (jede Kopie sendet sie, damit der Owner sie sieht)
playMarker(player.Character)
table.insert(connections, player.CharacterAdded:Connect(playMarker))

-- der Toggle ist nur für den Owner sinnvoll, nur er bekommt ja Meldungen
if isOwner then
    SettingsTab:CreateToggle({
        Name = "Hub-Nutzer erkennen",
        Description = "Meldet dir, wenn andere Spieler auf dem Server den Hub benutzen",
        CurrentValue = true,
        Callback = function(Value)
            detectHubUsers = Value

            if Value then
                playMarker(player.Character)
            else
                stopMarker()
            end
        end
    }, "DetectHubUsers")
end

-- ---------- Auto-Reload nach Teleport ----------
-- Lädt das Script automatisch neu, wenn du per Rejoin, Server Hop oder einem anderen
-- Teleport im Spiel auf einen neuen Server kommst (braucht queue_on_teleport im Executor).
-- Woher das Script geladen wird:
--   RELOAD_URL gesetzt  -> per HttpGet von dieser Adresse
--   sonst               -> per readfile aus der ersten vorhandenen Datei in RELOAD_FILES
--                          (workspace-Ordner deines Executors)
-- Startest du Roblox neu oder trittst über die Webseite/App bei, ist das kein Teleport:
-- dafür das Script in den autoexec-Ordner deines Executors legen.

local RELOAD_URL = "https://raw.githubusercontent.com/K0RoS3nPa1/GV-lua/refs/heads/main/lua" -- leer = Datei im workspace benutzen
local RELOAD_FILES = { -- Dateinamen im workspace-Ordner, die erste vorhandene wird geladen
    "GermanVoiceHub.lua",
    "Gv autofarm.lua",
    "Gv autofarm.txt",
}

-- prüft jetzt schon, ob eine der Dateien da ist (nil = unbekannt, z. B. kein isfile)
local function findReloadFile()
    if not isfile then
        return nil
    end

    for _, name in ipairs(RELOAD_FILES) do
        local ok, exists = pcall(isfile, name)
        if ok and exists then
            return name
        end
    end

    return false
end

local autoReload = true
local reloadQueued = false

local queueTeleport = queue_on_teleport
    or queueonteleport
    or (syn and syn.queue_on_teleport)
    or (fluxus and fluxus.queue_on_teleport)

-- Code, der nach dem Teleport auf dem neuen Server ausgeführt wird
local function getReloadCode()
    local loader

    if RELOAD_URL ~= "" then
        loader = string.format("loadstring(game:HttpGet(%q, true))()", RELOAD_URL)
    else
        local quoted = {}
        for _, name in ipairs(RELOAD_FILES) do
            table.insert(quoted, string.format("%q", name))
        end

        loader = "local files = {" .. table.concat(quoted, ", ") .. "} "
            .. "for _, f in ipairs(files) do "
            .. "if isfile and isfile(f) then loadstring(readfile(f))() return end "
            .. "end "
            .. "warn('[German Voice Hub] Auto-Reload: keine Script-Datei im workspace gefunden')"
    end

    return "if not game:IsLoaded() then game.Loaded:Wait() end task.wait(1) " .. loader
end

-- merkt das Neuladen für den nächsten Teleport vor (einmal pro Teleport)
local function queueReload()
    if not autoReload or reloadQueued then
        return
    end

    if not queueTeleport then
        notify("Auto-Reload", "Dein Executor hat kein queue_on_teleport, der Hub lädt nicht neu", "error")
        return
    end

    if RELOAD_URL == "" and findReloadFile() == false then
        notify("Auto-Reload", "Keine Script-Datei im workspace gefunden (" .. table.concat(RELOAD_FILES, ", ") .. ")", "error")
    end

    reloadQueued = true
    pcall(queueTeleport, getReloadCode())
end

table.insert(connections, player.OnTeleport:Connect(function(state)
    if state == Enum.TeleportState.Started or state == Enum.TeleportState.InProgress then
        queueReload()
    elseif state == Enum.TeleportState.Failed then
        reloadQueued = false
    end
end))

table.insert(connections, TeleportService.TeleportInitFailed:Connect(function(plr, result, message)
    if plr == player then
        reloadQueued = false
        notify("Teleport fehlgeschlagen", tostring(message ~= "" and message or result), "error")
    end
end))

SettingsTab:CreateToggle({
    Name = "Auto-Reload nach Teleport",
    Description = queueTeleport
        and "Lädt den Hub nach Rejoin oder Server Hop automatisch neu"
        or "Dein Executor hat kein queue_on_teleport, Auto-Reload geht nicht",
    CurrentValue = true,
    Callback = function(Value)
        autoReload = Value
    end
}, "AutoReload")

-- ---------- Rejoin ----------
local function rejoin()
    notify("Rejoin", "Du trittst dem Server neu bei...", "refresh")
    queueReload()

    task.wait(1)

    -- allein auf dem Server: neuer Server (der alte schließt sich), sonst derselbe Server
    if #Players:GetPlayers() <= 1 then
        TeleportService:Teleport(game.PlaceId, player)
    else
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, player)
    end
end

SettingsTab:CreateButton({
    Name = "Rejoin",
    Description = "Tritt demselben Server neu bei (allein auf dem Server: neuer Server) und lädt den Hub neu",
    Callback = function()
        task.spawn(rejoin)
    end
})

-- ---------- Server Hop ----------
local hopMaxPlayers = 75 -- Server mit höchstens so vielen Spielern
local hopBusy = false

local function serverHop()
    if hopBusy then
        return
    end

    hopBusy = true
    notify("Server Hop", "Suche einen Server mit höchstens " .. hopMaxPlayers .. " Spielern...", "search")

    local candidates = {}
    local cursor = nil

    -- bis zu 5 Seiten der Serverliste durchsuchen (je 100 Server)
    for _ = 1, 5 do
        -- wenig erlaubte Spieler: leere Server zuerst, sonst volle zuerst (mehr Auswahl in der Nähe der Grenze)
        local order = hopMaxPlayers <= 20 and "Asc" or "Desc"
        local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=" .. order .. "&limit=100"

        if cursor then
            url = url .. "&cursor=" .. cursor
        end

        local ok, data = pcall(function()
            return HttpService:JSONDecode(game:HttpGet(url))
        end)

        if not ok or type(data) ~= "table" or type(data.data) ~= "table" then
            break
        end

        for _, server in ipairs(data.data) do
            local playing = tonumber(server.playing) or 0
            local maxPlayers = tonumber(server.maxPlayers) or 0

            if server.id ~= game.JobId and playing < maxPlayers and playing <= hopMaxPlayers then
                table.insert(candidates, server.id)
            end
        end

        cursor = data.nextPageCursor

        if #candidates >= 20 or not cursor then
            break
        end

        task.wait(0.5)
    end

    if #candidates == 0 then
        notify("Server Hop", "Kein freier Server mit höchstens " .. hopMaxPlayers .. " Spielern gefunden", "error")
        hopBusy = false
        return
    end

    local serverId = candidates[math.random(1, #candidates)]

    notify("Server Hop", "Server gefunden, wechsle...", "travel_explore")
    queueReload()

    task.wait(1)

    local ok, err = pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, serverId, player)
    end)

    if not ok then
        notify("Server Hop", "Teleport fehlgeschlagen: " .. tostring(err), "error")
    end

    hopBusy = false
end

SettingsTab:CreateSlider({
    Name = "Max. Spieler beim Server Hop",
    Range = {1, 75},
    Increment = 1,
    CurrentValue = hopMaxPlayers,
    Callback = function(Value)
        hopMaxPlayers = Value
    end
}, "HopMaxPlayers")

SettingsTab:CreateButton({
    Name = "Server Hop",
    Description = "Wechselt auf einen anderen Server (Spielerzahl über den Regler oben)",
    Callback = function()
        task.spawn(serverHop)
    end
})

-- ---------- Configs und Themes ----------
-- Configs speichern/laden (Luna legt sie im Ordner "GermanvoiceHub" ab)
pcall(function()
    SettingsTab:BuildConfigSection()
end)

local ThemeTab = Window:CreateTab({
    Name = "Theme",
    Icon = "palette",
    ImageSource = "Material",
    ShowTitle = true
})

pcall(function()
    ThemeTab:BuildThemeSection()
end)

-- ==================== AUFRÄUMEN ====================
-- Wird beim nächsten Start des Scripts aufgerufen und beendet diese Kopie:
-- alle Autofarms aus, Events getrennt, Kamera zurück und das Fenster zu (falls Luna das kann).
env.SnowflakeHubCleanup = function()
    autofarm = false
    presentFarm = false
    snowmanFarm = false
    fishFarm = false
    presentMode = false
    antiAfk = false
    detectHubUsers = false
    pcall(stopMarker)

    for _, c in ipairs(connections) do
        c:Disconnect()
    end

    pcall(stopCamera)
    pcall(releaseMouse)
    pcall(unhookSounds)
    pcall(function()
        Luna:Destroy()
    end)
end
