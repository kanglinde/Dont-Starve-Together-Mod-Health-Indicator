local HealthDisplay = Class(function(self, inst)
    self.inst = inst

    inst:DoTaskInTime(0, function()
        inst:ListenForEvent("mounted", function(inst, data) self:OnMount(true, data) end)
        inst:ListenForEvent("dismounted", function(inst, data) self:OnMount(false, data) end)
    end)
end)

function HealthDisplay:OnMount(isriding, data)
    self.inst.replica.healthdisplay.riding:set(isriding)

    if data ~= nil and data.target ~= nil then
        if data.target.replica.healthdisplay ~= nil then
            data.target.replica.healthdisplay.ridden:set(isriding)
        end
    end
end

function HealthDisplay:OnTarget(hastarget)
    self.inst.replica.healthdisplay.target:set(hastarget)
end

function HealthDisplay:OnCatch(hasowner)
    self.inst.replica.healthdisplay.catch:set(hasowner)
end

function HealthDisplay:OnMax(max)
    self.inst.replica.healthdisplay.maxhealth:set(max)
end

function HealthDisplay:OnCurrent(current)
    self.inst.replica.healthdisplay.currenthealth:set(current)
end

return HealthDisplay