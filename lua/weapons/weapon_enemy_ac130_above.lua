if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("effects/vetes_flare_smoke.lua")
elseif CLIENT then
    SWEP.WepSelectIcon = surface.GetTextureID("weapons/vetes/weapon_enemy_ac130_above.vtf")
    SWEP.IconOverride = "weapons/vetes/weapon_enemy_ac130_above.vtf"
    killicon.Add("vetes_ac130_rocket", "weapons/vetes/killicon_enemy_ac130_above", Color(255, 255, 255, 255))
end

SWEP.PrintName = "Enemy AC130 Above!"
SWEP.Author = "Vetes"
SWEP.Purpose = ""
SWEP.Instructions = "LMB to signal an enemy AC130!"
SWEP.ViewModel = Model("models/weapons/v_grenade.mdl")
SWEP.WorldModel = Model("models/weapons/w_grenade.mdl")
SWEP.Weight = 5
SWEP.Slot = 0
SWEP.SlotPos = 10
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.Category = "Vetes' SWeps"
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.HoldType = "slam"

SWEP.Primary.Sound = {
    Sound("weapons/vetes/enemy_ac130_above_1.wav"),
    Sound("weapons/vetes/enemy_ac130_above_2.wav"),
    Sound("weapons/vetes/enemy_ac130_above_3.wav"),
    Sound("weapons/vetes/enemy_ac130_above_4.wav"),
    Sound("weapons/vetes/enemy_ac130_above_5.wav"),
    Sound("weapons/vetes/enemy_ac130_above_6.wav")
}
SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic		= false
SWEP.Primary.Ammo			= "none"
SWEP.Primary.Delay = 5
SWEP.Primary.SoundLevel = 100
SWEP.Primary.PitchPercent = 100
SWEP.Primary.Volume = 1

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo			= "none"

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
    if CLIENT then return end

    local owner = self:GetOwner()
    owner:EmitSound(self.Primary.Sound[math.random(#self.Primary.Sound)], self.Primary.SoundLevel, 100, self.Primary.Volume)

    local flare = ents.Create("prop_physics")
    if not IsValid(flare) then return end

    flare:SetModel("models/items/grenadeammo.mdl")
    flare:SetPos(owner:GetPos())
    flare:SetOwner(owner)
    flare:Spawn()

    timer.Create("ac130_flare_smoke_" .. flare:EntIndex(), 0.1, 30, function()
        if not IsValid(flare) or not IsValid(owner) then return end

        local effectData = EffectData()
        effectData:SetOrigin(flare:GetPos())
        util.Effect("vetes_flare_smoke", effectData)
    end)

    timer.Simple(3, function()
        if IsValid(flare) then
            flare:Remove()
        else
            return
        end
        if not IsValid(owner) then return end

        local traceData = {
            start = flare:GetPos(),
            endpos = flare:GetPos() + Vector(0, 0, 300),
            filter = function(ent) return (not ent:IsPlayer() and not ent:IsNPC()) end
        }
        local trace = util.TraceLine(traceData)
        if trace.Hit then
            owner:ChatPrint("AC130 can only be deployed in open areas.")
            return
        end

        local rpg = ents.Create("vetes_ac130_rocket")
        if not IsValid(rpg) then return end
        rpg:SetPos(flare:GetPos() + Vector(0, 0, 300))
        rpg:SetAngles(Angle(90, 0, 0))
        rpg:SetOwner(owner)
        rpg:Spawn()
    end)
end

function SWEP:SecondaryAttack()
end
