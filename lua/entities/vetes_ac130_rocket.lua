if SERVER then
    AddCSLuaFile()
end
ENT.Base = "base_gmodentity"
ENT.Type = "anim"
ENT.PrintName = "AC130 Missle"
ENT.Spawnable = false
ENT.AdminSpawnable = false
ENT.PhysgunDisabled = true
ENT.DoNotDuplicate = true
ENT.DisableDuplicator = true
ENT.ExplosionRadius = 200
ENT.ExplosionDamage = 200
ENT.Model = "models/weapons/w_missile_closed.mdl"
ENT.Lifespan = 5

local spawnTime = 0

function ENT:Initialize()
    if CLIENT then return end
    spawnTime = CurTime()
    self:SetModel(self.Model)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_BBOX)
    self:PhysicsInit(SOLID_VPHYSICS)

    local phys = self:GetPhysicsObject()
    if IsValid(phys) then
        phys:ApplyForceCenter(Vector(0, 0, -500))
    end
end

function ENT:PhysicsCollide(data, phys)
    local explosionEffect = EffectData()
    explosionEffect:SetOrigin(self:GetPos())
    util.Effect("Explosion", explosionEffect, true, true)
    util.BlastDamage(self, self:GetOwner(), self:GetPos(), self.ExplosionRadius, self.ExplosionDamage)
    self:Remove()
end

function ENT:Think()
    if CLIENT then return false end
    if CurTime() - spawnTime >= self.Lifespan then // just incase
        self:Remove()
    end
    return false
end