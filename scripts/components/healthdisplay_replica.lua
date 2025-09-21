local FollowText = require "widgets/followtext"

local SMALL = 30
local MEDIUM = 35
local LARGE = 40

local Category = {
    smallcreature = {fontsize = SMALL,  offset = -300},
    epic =          {fontsize = LARGE,  offset = -900},
    largecreature = {fontsize = MEDIUM, offset = -800},
}

local Special = {
    leif =          {fontsize = MEDIUM, offset = -1000},
    leif_sparse =   {fontsize = MEDIUM, offset = -1000},
    bearger =       {fontsize = LARGE,  offset = -1200},
    beefalo =       {fontsize = MEDIUM, offset = -600},
    koalefant_summer = {fontsize = MEDIUM, offset = -600},
    koalefant_winter = {fontsize = MEDIUM, offset = -600},
    lordfruitfly =  {fontsize = MEDIUM, offset = -300},
    spiderqueen =   {fontsize = MEDIUM, offset = -700},
    moose =         {fontsize = LARGE,  offset = -1100},
    chester =       {fontsize = SMALL,  offset = -300},
    -- 棱镜
    siving_foenix = {fontsize = MEDIUM, offset = -400},
    siving_moenix = {fontsize = MEDIUM, offset = -400},
}

local function IsInvalid(inst)
    return not inst:IsValid() 
            or inst:IsInLimbo() 
            or inst.replica.health:IsDead()
            or inst:HasTag("playerghost")
end

local HealthDisplay = Class(function(self, inst)
    self.inst = inst

    self.font = NUMBERFONT
    self.fontsize = SMALL
    self.offset = -500

    if Special[inst.prefab] ~= nil then
        self.fontsize = Special[inst.prefab].fontsize
        self.offset = Special[inst.prefab].offset
    else
        for tag,data in pairs(Category) do 
            if inst:HasTag(tag) then
                self.fontsize = data.fontsize
                self.offset = data.offset
                break
            end
        end
    end

    self.riding = net_bool(inst.GUID, "healthdisplay.riding", "ridingdirty")
    self.ridden = net_bool(inst.GUID, "healthdisplay.ridden", "riddendirty")
    self.target = net_bool(inst.GUID, "healthdisplay.target", "targetdirty")
    self.catch = net_bool(inst.GUID, "healthdisplay.catch", "catchdirty")
    self.maxhealth = net_int(inst.GUID, "healthdisplay.max", "maxdirty")
    self.currenthealth = net_int(inst.GUID, "healthdisplay.current", "currentdirty")

    self.riding:set(false)
    self.ridden:set(false)
    self.target:set(false)
    self.catch:set(false)
    if inst.components.health ~= nil then -- on server
        self.maxhealth:set(inst.components.health.maxhealth)
        self.currenthealth:set(inst.components.health.currenthealth)
    end

    inst:DoTaskInTime(0, function()
        inst:ListenForEvent("ridingdirty", function()
            if self.widget ~= nil then
                self.widget:SetOffset(Vector3(0, self.riding:value() and -800 or self.offset, 0))
            end
        end)
        inst:ListenForEvent("riddendirty", function()
            if self.widget ~= nil and self.ridden:value() == true then
                self.widget:SetOffset(Vector3(0, self.ridden:value() and 0 or self.offset, 0))
            end
        end)
        inst:ListenForEvent("targetdirty", function()
            if self.widget == nil and not IsInvalid(self.inst) and self.target:value() then
                self:SetWidget()
            end
        end)
        inst:ListenForEvent("catchdirty", function()
            if self.catch:value() then
                self:KillWidget()
            end
        end)
        inst:ListenForEvent("maxdirty", function()
            if self.widget ~= nil then
                self.widget.text:SetString(self.currenthealth:value().."/"..self.maxhealth:value())
            end
        end)
        inst:ListenForEvent("currentdirty", function()
            if IsInvalid(self.inst) then
                self:KillWidget()
            else
                self:SetWidget()
            end
        end)
        inst:ListenForEvent("onremove", function() self:KillWidget() end)
    end)
end)

function HealthDisplay:SetWidget()
    if self.widget == nil and ThePlayer ~= nil and ThePlayer.HUD ~= nil and not self.catch:value() then
        self.widget = ThePlayer.HUD:AddChild(FollowText(self.font, self.fontsize))
        self.widget:SetHUD(ThePlayer.HUD.inst)
        self.widget:SetTarget(self.inst)
    end

    if self.widget ~= nil then
        self:SetTimeout()

        local y_offset = self.riding:value() and -800 or self.ridden:value() and 0 or self.offset
        self.widget:SetOffset(Vector3(0, y_offset, 0))
        self.widget.text:SetString(self.currenthealth:value().."/"..self.maxhealth:value())
    end
end

function HealthDisplay:KillWidget()
    if self.widget ~= nil then
        self.widget:Kill()
        self.widget = nil
    end
end

function HealthDisplay:SetTimeout()
    if self.timeout ~= nil then
        self.timeout:Cancel()
        self.timeout = nil
    end

    local duration = 10
    self.timeout = self.inst:DoTaskInTime(duration, function()
        if self.widget == nil then return end
        if self.target:value() then
            self:SetTimeout()
            return
        end
        self:KillWidget()
    end)
end

return HealthDisplay