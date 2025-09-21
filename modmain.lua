GLOBAL.setmetatable(env,{__index=function(t,k) return GLOBAL.rawget(GLOBAL,k) end})

AddReplicableComponent("healthdisplay")

AddPrefabPostInitAny(function(inst)
    if not TheWorld.ismastersim then return end

    if (inst.components.health ~= nil and inst.components.combat ~= nil) or inst.prefab == "antlion" then
        inst:AddComponent("healthdisplay")
    end
end)

AddClassPostConstruct("components/health_replica", function(self)
    local old_SetMax = self.SetMax
    function self:SetMax(max)
        old_SetMax(self, max)
        if self.inst.components.healthdisplay ~= nil then
            self.inst.components.healthdisplay:OnMax(max)
        end
    end

    local old_SetCurrent = self.SetCurrent
    function self:SetCurrent(current)
        old_SetCurrent(self, current)
        if self.inst.components.healthdisplay ~= nil then
            self.inst.components.healthdisplay:OnCurrent(current)
        end
    end
end)

AddClassPostConstruct("components/combat_replica", function(self)
    local old_SetTarget = self.SetTarget
    function self:SetTarget(target)
        old_SetTarget(self, target)
        if self.inst.components.healthdisplay ~= nil then
            self.inst.components.healthdisplay:OnTarget(target ~= nil)
        end
    end
end)

AddClassPostConstruct("components/inventoryitem_replica", function(self)
    local old_SetOwner = self.SetOwner
    function self:SetOwner(owner)
        old_SetOwner(self, owner)
        if self.inst.components.healthdisplay ~= nil then
            self.inst.components.healthdisplay:OnCatch(owner ~= nil)
        end
    end
end)