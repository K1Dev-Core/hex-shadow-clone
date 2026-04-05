Clone = {}
Clone.__index = Clone

function Clone.new(playerPed, index, totalClones, group)
    local self = setmetatable({}, Clone)
    
    local pedModel = GetEntityModel(playerPed)
    local coords = GetEntityCoords(playerPed)
    local angle = (index / totalClones) * math.pi * 2
    local radius = Config.Clone.MinRadius + math.random() * (Config.Clone.MaxRadius - Config.Clone.MinRadius)
    local x = coords.x + math.cos(angle) * radius
    local y = coords.y + math.sin(angle) * radius
    local groundZ = self:GetGroundZ(x, y, coords.z)
    
    if groundZ == 0.0 then
        groundZ = coords.z
    end
    
    local randomHeading = math.random() * 360.0
    self.entity = CreatePed(pedModel, x, y, groundZ, randomHeading, true, true, true, true)
    
    ClonePedToTarget(playerPed, self.entity)
    
    SetEntityInvincible(self.entity, false)
    SetBlockingOfNonTemporaryEvents(self.entity, true)
    SetEntityCollision(self.entity, true, true)
    
    if group then
        SetPedAsGroupMember(self.entity, group)
        SetPedCanTeleportToGroupLeader(self.entity, group, Config.Group.CanTeleport)
    end
    
    for attr, enabled in pairs(Config.Combat.Attributes) do
        SetPedCombatAttributes(self.entity, attr, enabled)
    end
    
    SetPedCombatAbility(self.entity, Config.Combat.Ability)
    SetPedFleeAttributes(self.entity, Config.Combat.Flee, false)
    TaskCombatHatedTargetsAroundPed(self.entity, Config.Combat.TargetRadius, 0)
    
    self.particle = Particle.new(self.entity)
    self.lifetime = Config.Clone.MinLifetime + math.random(Config.Clone.MaxLifetime - Config.Clone.MinLifetime)
    self.timer = nil
    self.healthCheck = nil
    self.targetCheck = nil
    self.playerPed = playerPed
    self.group = group
    
    return self
end

function Clone:GetGroundZ(x, y, z)
    local groundZ = 0.0
    local found, gz = GetGroundZFor_3dCoord(x, y, z, false)
    
    if found then
        groundZ = gz
    else
        for testZ = z + 10.0, z - 10.0, -2.0 do
            found, gz = GetGroundZFor_3dCoord(x, y, testZ, false)
            if found then
                groundZ = gz
                break
            end
        end
    end
    
    return groundZ
end

function Clone:StartLifetime(manager)
    self.timer = SetTimeout(self.lifetime, function()
        SoundManager.PlayCancel()
        self:Delete(manager)
    end)
    
    self.healthCheck = CreateThread(function()
        while DoesEntityExist(self.entity) do
            Wait(Config.Clone.CheckInterval)
            
            if DoesEntityExist(self.entity) then
                local health = GetEntityHealth(self.entity)
                local maxHealth = GetEntityMaxHealth(self.entity)
                
                if health < (maxHealth * Config.Clone.HealthThreshold) then
                    self:CancelTimer()
                    SoundManager.PlayCancel()
                    self:Delete(manager)
                    break
                end
            end
        end
    end)
    
    self.targetCheck = CreateThread(function()
        while DoesEntityExist(self.entity) do
            Wait(Config.Clone.TargetInterval)
            
            if DoesEntityExist(self.entity) and DoesEntityExist(self.playerPed) then
                local target = nil
                local aimingTarget = GetEntityPlayerIsFreeAimingAt(PlayerId())
                
                if aimingTarget and DoesEntityExist(aimingTarget) then
                    target = aimingTarget
                end
                
                if not target and IsPedInCombat(self.playerPed) then
                    local combatTarget = GetPedSourceOfDeath(self.playerPed)
                    if combatTarget and DoesEntityExist(combatTarget) then
                        target = combatTarget
                    end
                end
                
                if target and GetEntityHealth(target) > 0 then
                    if target ~= self.playerPed and not manager:IsClone(target) then
                        TaskCombatPed(self.entity, target, 0, 16)
                    end
                end
            end
        end
    end)
end

function Clone:CancelTimer()
    if self.timer then
        for k, t in ipairs(CloneManager.timers) do
            if t == self.timer then
                table.remove(CloneManager.timers, k)
                break
            end
        end
    end
end

function Clone:Delete(manager)
    self:CancelTimer()
    
    if self.particle then
        self.particle:Play()
    end
    
    if DoesEntityExist(self.entity) then
        ClearPedTasks(self.entity)
        
        for alpha = 255, 0, -25 do
            if DoesEntityExist(self.entity) then
                SetEntityAlpha(self.entity, alpha, false)
            end
            Wait(20)
        end
        
        if self.particle then
            self.particle:Stop()
        end
        
        DeleteEntity(self.entity)
    end
    
    manager:Remove(self)
end

Particle = {}
Particle.__index = Particle

function Particle.new(entity)
    local self = setmetatable({}, Particle)
    self.entity = entity
    self.handle = nil
    
    if not DoesEntityExist(entity) then
        return nil
    end
    
    RequestNamedPtfxAsset(Config.Particle.Asset)
    while not HasNamedPtfxAssetLoaded(Config.Particle.Asset) do
        Wait(0)
    end
    
    UseParticleFxAsset(Config.Particle.Asset)
    
    self.handle = StartParticleFxLoopedOnEntity(
        Config.Particle.Effect,
        self.entity,
        0.0, 0.0, 0.0,
        0.0, 0.0, 0.0,
        Config.Particle.Scale,
        false, false, false, false
    )
    
    SetParticleFxLoopedColour(self.handle, Config.Particle.Color.r, Config.Particle.Color.g, Config.Particle.Color.b, false)
    SetParticleFxLoopedAlpha(self.handle, Config.Particle.Color.a)
    
    SetTimeout(Config.Particle.Duration, function()
        self:Stop()
    end)
    
    return self
end

function Particle:Play()
    if not DoesEntityExist(self.entity) then return end
    
    RequestNamedPtfxAsset(Config.Particle.Asset)
    while not HasNamedPtfxAssetLoaded(Config.Particle.Asset) do
        Wait(0)
    end
    
    UseParticleFxAsset(Config.Particle.Asset)
    
    local tempHandle = StartParticleFxLoopedOnEntity(
        Config.Particle.Effect,
        self.entity,
        0.0, 0.0, 0.0,
        0.0, 0.0, 0.0,
        Config.Particle.Scale,
        false, false, false, false
    )
    
    SetParticleFxLoopedColour(tempHandle, Config.Particle.Color.r, Config.Particle.Color.g, Config.Particle.Color.b, false)
    SetParticleFxLoopedAlpha(tempHandle, Config.Particle.Color.a)
    
    SetTimeout(Config.Particle.Duration, function()
        if DoesParticleFxLoopedExist(tempHandle) then
            RemoveParticleFx(tempHandle, false)
        end
    end)
end

function Particle:Stop()
    if self.handle and DoesParticleFxLoopedExist(self.handle) then
        RemoveParticleFx(self.handle, false)
    end
end

SoundManager = {}

function SoundManager.PlayJutsu()
    SendNUIMessage({action = "playJutsuSound"})
end

function SoundManager.PlayCancel()
    SendNUIMessage({action = "playCancelSound"})
end

CloneManager = {
    clones = {},
    timers = {},
    playerGroup = nil
}

function CloneManager:IsClone(entity)
    for _, clone in ipairs(self.clones) do
        if clone.entity == entity then
            return true
        end
    end
    return false
end

function CloneManager:Remove(cloneToRemove)
    for i, clone in ipairs(self.clones) do
        if clone == cloneToRemove then
            table.remove(self.clones, i)
            break
        end
    end
end

function CloneManager:ClearAll()
    self.timers = {}
    
    for _, clone in ipairs(self.clones) do
        clone:CancelTimer()
        
        if DoesEntityExist(clone.entity) then
            if clone.particle then
                clone.particle:Play()
            end
            
            ClearPedTasks(clone.entity)
            
            for alpha = 255, 0, -25 do
                if DoesEntityExist(clone.entity) then
                    SetEntityAlpha(clone.entity, alpha, false)
                end
                Wait(20)
            end
            
            if clone.particle then
                clone.particle:Stop()
            end
            
            DeleteEntity(clone.entity)
        end
    end
    
    self.clones = {}
end

function CloneManager:CreateClones()
    self:ClearAll()
    
    local playerPed = PlayerPedId()
    
    SoundManager.PlayJutsu()
    
    ClearPedTasks(playerPed)
    TaskEmote(playerPed, 0, 2, joaat(Config.Animation.Name), true, true, true, true, true)
    
    Wait(Config.Sound.WaitTime)
    
    ClearPedTasks(playerPed)
    
    local pedModel = GetEntityModel(playerPed)
    RequestModel(pedModel)
    while not HasModelLoaded(pedModel) do
        Wait(0)
    end
    
    self.playerGroup = GetPlayerGroup(PlayerId())
    if self.playerGroup == 0 then
        self.playerGroup = CreateGroup()
        SetPedAsGroupLeader(playerPed, self.playerGroup)
    end
    SetGroupSeparationRange(self.playerGroup, Config.Group.SeparationRange)
    
    for i = 1, Config.Clone.Count do
        local clone = Clone.new(playerPed, i, Config.Clone.Count, self.playerGroup)
        table.insert(self.clones, clone)
        clone:StartLifetime(self)
    end
end

RegisterNUICallback("jutsuSoundFinished", function(data, cb)
    cb({})
end)

RegisterCommand(Config.Commands.Clone, function(source, args)
    CloneManager:CreateClones()
end)

RegisterCommand(Config.Commands.Clear, function(source, args)
    CloneManager:ClearAll()
    TriggerEvent("chat:addMessage", {
        color = {255, 0, 0},
        multiline = true,
        args = {"[CLONE]", "โคลนทั้งหมดถูกลบแล้ว"}
    })
end)

AddEventHandler("onResourceStop", function(resourceName)
    if resourceName == GetCurrentResourceName() then
        CloneManager:ClearAll()
    end
end)

AddEventHandler("playerDied", function()
    CloneManager:ClearAll()
end)
