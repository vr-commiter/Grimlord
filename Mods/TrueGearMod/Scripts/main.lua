local truegear = require "truegear"

local hookIds = {}
local resetHook = true


local quiverSlot = {
	[2] = "",
	[3] = "",
	[4] = "",
	[5] = ""
}

local leftHandItem = nil
local rightHandItem = nil
local drinkTime = 0
local pullTime = 0

function SendMessage(context)
	if context then
		print(context .. "\n")
		return
	end
	print("nil\n")
end

function PlayAngle(event,tmpAngle,tmpVertical)

	local rootObject = truegear.find_effect(event);

	local angle = (tmpAngle - 22.5 > 0) and (tmpAngle - 22.5) or (360 - tmpAngle)
	
    local horCount = math.floor(angle / 45) + 1
	local verCount = (tmpVertical > 0.1) and -4 or (tmpVertical < 0 and 8 or 0)


	for kk, track in pairs(rootObject.tracks) do
        if tostring(track.action_type) == "Shake" then
            for i = 1, #track.index do
                if verCount ~= 0 then
                    track.index[i] = track.index[i] + verCount
                end
                if horCount < 8 then
                    if track.index[i] < 50 then
                        local remainder = track.index[i] % 4
                        if horCount <= remainder then
                            track.index[i] = track.index[i] - horCount
                        elseif horCount <= (remainder + 4) then
                            local num1 = horCount - remainder
                            track.index[i] = track.index[i] - remainder + 99 + num1
                        else
                            track.index[i] = track.index[i] + 2
                        end
                    else
                        local remainder = 3 - (track.index[i] % 4)
                        if horCount <= remainder then
                            track.index[i] = track.index[i] + horCount
                        elseif horCount <= (remainder + 4) then
                            local num1 = horCount - remainder
                            track.index[i] = track.index[i] + remainder - 99 - num1
                        else
                            track.index[i] = track.index[i] - 2
                        end
                    end
                end
            end
            if track.index then
                local filteredIndex = {}
                for _, v in pairs(track.index) do
                    if not (v < 0 or (v > 19 and v < 100) or v > 119) then
                        table.insert(filteredIndex, v)
                    end
                end
                track.index = filteredIndex
            end
        elseif tostring(track.action_type) ==  "Electrical" then
            for i = 1, #track.index do
                if horCount <= 4 then
                    track.index[i] = 0
                else
                    track.index[i] = 100
                end
            end
            if horCount == 1 or horCount == 8 or horCount == 4 or horCount == 5 then
                track.index = {0, 100}
            end
        end
    end

	truegear.play_effect_by_content(rootObject)
end

function RegisterHooks()
	for k,v in pairs(hookIds) do
		UnregisterHook(k, v.id1, v.id2)
	end
		
	hookIds = {}

	local funcName = "/Script/BhapticsPlugin.BhapticsSDK2:PlayHaptic"
	local hook1, hook2 = RegisterHook(funcName, PlayHaptic)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }

	local funcName = "/Game/Grimlord/Core/Blueprints/Player/BP_Hand.BP_Hand_C:OnGripped"
	local hook1, hook2 = RegisterHook(funcName, OnGripped)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
	local funcName = "/Game/Grimlord/Core/Blueprints/Player/BP_Hand.BP_Hand_C:OnDroppedEvent"
	local hook1, hook2 = RegisterHook(funcName, OnDroppedEvent)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
    
	local funcName = "/Game/Grimlord/Core/Blueprints/Item/Instance/SK_Weapon/BP_SK_Weapon_Base.BP_SK_Weapon_Base_C:OnHitHaptic"
	local hook1, hook2 = RegisterHook(funcName, OnHitHaptic)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
    
	local funcName = "/Game/Grimlord/Core/Blueprints/Item/Instance/SK_Weapon/BP_SK_Weapon_Base.BP_SK_Weapon_Base_C:OnPullHaptic"
	local hook1, hook2 = RegisterHook(funcName, OnPullHaptic)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
	local funcName = "/Game/Grimlord/Core/Blueprints/Item/Instance/SK_Weapon/Bow/BP_Weapon_Bow_Base.BP_Weapon_Bow_Base_C:LaunchArrowCall"
	local hook1, hook2 = RegisterHook(funcName, LaunchArrowCall)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }

	local funcName = "/Game/Grimlord/Core/Blueprints/Item/Instance/SK_Weapon/CrossBow/BP_CrossBow_Base.BP_CrossBow_Base_C:LaunchArrowCall"
	local hook1, hook2 = RegisterHook(funcName, CrossBowLaunchArrowCall)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
    
	local funcName = "/Game/Grimlord/Core/Blueprints/Item/Instance/SM_Weapon/BP_SM_Weapon_Base.BP_SM_Weapon_Base_C:OnHitHaptic"
	local hook1, hook2 = RegisterHook(funcName, OnHitHaptic)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
    
	local funcName = "/Game/Grimlord/Core/Blueprints/Item/Instance/SM_Weapon/BP_SM_Weapon_Base.BP_SM_Weapon_Base_C:OnShootHaptic"
	local hook1, hook2 = RegisterHook(funcName, OnShootHaptic)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
	local funcName = "/Game/Grimlord/Core/Blueprints/Player/BP_Player.BP_Player_C:ReceiveAnyDamage"
	local hook1, hook2 = RegisterHook(funcName, ReceiveAnyDamage)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
	local funcName = "/Game/Grimlord/Core/Blueprints/Player/BP_Player.BP_Player_C:PlayerDead"
	local hook1, hook2 = RegisterHook(funcName, PlayerDead)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
	local funcName = "/Game/Grimlord/Core/Blueprints/Item/Instance/SM_Weapon/ArrowQuiver/BP_QuiverBase.BP_QuiverBase_C:Recycling Arrow Branches"
	local hook1, hook2 = RegisterHook(funcName, RecyclingArrowBranches)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 	}
	
	local funcName = "/Game/Grimlord/Core/Blueprints/Item/Instance/SM_Weapon/ArrowQuiver/BP_QuiverBase.BP_QuiverBase_C:OnPickDownToSlot"
	local hook1, hook2 = RegisterHook(funcName, QuiverOnPickDownToSlot)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 	}
	
	local funcName = "/Game/Grimlord/Core/Blueprints/Item/Instance/SM_Weapon/ArrowQuiver/BP_QuiverBase.BP_QuiverBase_C:OnPickUpFromSlotToHand"
	local hook1, hook2 = RegisterHook(funcName, QuiverOnPickUpFromSlotToHand)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 	}

	local funcName = "/Game/Grimlord/Core/Blueprints/Component/Inventory/BPC_Equipment.BPC_Equipment_C:ReplaceEquipSlotActor"
	local hook1, hook2 = RegisterHook(funcName, ReplaceEquipSlotActor)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
	local funcName = "/Game/Grimlord/Core/Blueprints/Component/Inventory/BPC_Inventory.BPC_Inventory_C:Put Items To Bag"
	local hook1, hook2 = RegisterHook(funcName, PutItemsToBag)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
	
	local funcName = "/Game/Grimlord/Core/Blueprints/Player/BP_PlayerCameraMgr.BP_PlayerCameraMgr_C:OnLevelTeleportStart_Event_0"
	local hook1, hook2 = RegisterHook(funcName, OnLevelTeleportStart_Event_0)
	hookIds[funcName] = { id1 = hook1; id2 = hook2 }
end

-- *******************************************************************


function QuiverOnPickUpFromSlotToHand(self,Player,GripMotion,fromSlot)
	if not self:get().Owner:IsValid() then
		return
	end
	SendMessage("--------------------------------")
	SendMessage("QuiverOnPickUpFromSlotToHand")
	quiverSlot[fromSlot:get()] = ""
end

function OnLevelTeleportStart_Event_0(self)
	SendMessage("--------------------------------")
	SendMessage("Teleport")
	truegear.play_effect_by_uuid("Teleport")
end

function PutItemsToBag(self,Actor,Slot,Success)
	if not Success:get() then
		return
	end
	SendMessage("--------------------------------")
	SendMessage("PutItemsToBag")
	truegear.play_effect_by_uuid("BellySlotInputItem")
end

function QuiverOnPickDownToSlot(self,ToEquipSlot)
	SendMessage("--------------------------------")
	SendMessage("QuiverOnPickDownToSlot")
	if ToEquipSlot:get() == 2 then
		SendMessage("LeftBackSlotInputItem")
		truegear.play_effect_by_uuid("LeftBackSlotInputItem")
	elseif ToEquipSlot:get() == 3 then
		SendMessage("RightBackSlotInputItem")
		truegear.play_effect_by_uuid("RightBackSlotInputItem")
	elseif ToEquipSlot:get() == 4 then
		SendMessage("LeftHipSlotInputItem")
		truegear.play_effect_by_uuid("LeftHipSlotInputItem")
	elseif ToEquipSlot:get() == 5 then
		SendMessage("RightHipSlotInputItem")
		truegear.play_effect_by_uuid("RightHipSlotInputItem")
	end
	quiverSlot[ToEquipSlot:get()] = self:get():GetFullName()
end

function ReplaceEquipSlotActor(self,fromSlot,ToSlot)
	SendMessage("--------------------------------")
	if fromSlot:get() == 0 or fromSlot:get() == 1 then
		if ToSlot:get() == 2 then
			SendMessage("LeftBackSlotInputItem")
			truegear.play_effect_by_uuid("LeftBackSlotInputItem")
		elseif ToSlot:get() == 3 then
			SendMessage("RightBackSlotInputItem")
			truegear.play_effect_by_uuid("RightBackSlotInputItem")
		elseif ToSlot:get() == 4 then
			SendMessage("LeftHipSlotInputItem")
			truegear.play_effect_by_uuid("LeftHipSlotInputItem")
		elseif ToSlot:get() == 5 then
			SendMessage("RightHipSlotInputItem")
			truegear.play_effect_by_uuid("RightHipSlotInputItem")
		elseif ToSlot:get() == 6 then
			SendMessage("BellySlotInputItem")
			truegear.play_effect_by_uuid("BellySlotInputItem")
		end
	elseif ToSlot:get() == 0 or ToSlot:get() == 1 then
		if fromSlot:get() == 2 then
			SendMessage("LeftBackSlotOutputItem")
			truegear.play_effect_by_uuid("LeftBackSlotOutputItem")
		elseif fromSlot:get() == 3 then
			SendMessage("RightBackSlotOutputItem")
			truegear.play_effect_by_uuid("RightBackSlotOutputItem")
		elseif fromSlot:get() == 4 then
			SendMessage("LeftHipSlotOutputItem")
			truegear.play_effect_by_uuid("LeftHipSlotOutputItem")
		elseif fromSlot:get() == 5 then
			SendMessage("RightHipSlotOutputItem")
			truegear.play_effect_by_uuid("RightHipSlotOutputItem")
		elseif fromSlot:get() == 6 then
			SendMessage("BellySlotOutputItem")
			truegear.play_effect_by_uuid("BellySlotOutputItem")
		end
	end
end

function RecyclingArrowBranches(self,obj)
	SendMessage("--------------------------------")
	SendMessage("RecyclingArrowBranches")
	if quiverSlot[2] == self:get():GetFullName() then
		SendMessage("LeftBackSlotInputItem")
		truegear.play_effect_by_uuid("LeftBackSlotInputItem")
	elseif quiverSlot[3] == self:get():GetFullName() then
		SendMessage("RightBackSlotInputItem")
		truegear.play_effect_by_uuid("RightBackSlotInputItem")
	elseif quiverSlot[4] == self:get():GetFullName() then
		SendMessage("LeftHipSlotInputItem")
		truegear.play_effect_by_uuid("LeftHipSlotInputItem")
	elseif quiverSlot[5] == self:get():GetFullName() then
		SendMessage("RightHipSlotInputItem")
		truegear.play_effect_by_uuid("RightHipSlotInputItem")
	end
end

function PlayerDead(self)
	SendMessage("--------------------------------")
	SendMessage("PlayerDeath")
	truegear.play_effect_by_uuid("PlayerDeath")
end

function CrossBowLaunchArrowCall(self)
	SendMessage("--------------------------------")
	SendMessage("CrossBowLaunchArrowCall")
	if leftHandItem == self:get():GetFullName() then
		SendMessage("LeftHandCrossBowShoot")
		truegear.play_effect_by_uuid("LeftHandCrossBowShoot")
	elseif rightHandItem == self:get():GetFullName() then
		SendMessage("RightHandCrossBowShoot")
		truegear.play_effect_by_uuid("RightHandCrossBowShoot")
	end
end

function LaunchArrowCall(self)
	SendMessage("--------------------------------")
	SendMessage("LaunchArrowCall")
	if leftHandItem == self:get():GetFullName() then
		SendMessage("LeftHandBowShoot")
		truegear.play_effect_by_uuid("LeftHandBowShoot")
	elseif rightHandItem == self:get():GetFullName() then
		SendMessage("RightHandBowShoot")
		truegear.play_effect_by_uuid("RightHandBowShoot")
	end
end

function ReceiveAnyDamage(self,Damage,DamageType,InstigatedBy,DamageCauser)
	SendMessage("--------------------------------")
	local camera = self:get():GetPropertyValue("Controller"):GetPropertyValue("PlayerCameraManager")
	if camera:IsValid() ~= true then
		SendMessage("camera is not found")
		return
	end
	local view = camera:GetPropertyValue("ViewTarget")
	if view:IsValid() ~= true then
		SendMessage("view is not found")
		return
	end
	local playerYaw = view.POV.Rotation.Yaw

	local enemy = DamageCauser:get():GetPropertyValue('Controller')
	if enemy:IsValid() == false then 
		enemy = DamageCauser:get().Owner.Controller
		SendMessage("--------------------------------")
		SendMessage("NoDirectionDamage")
		truegear.play_effect_by_uuid("NoDirectionDamage")
		return
	end
	local enemyRotation = enemy:GetPropertyValue('ControlRotation')
	if enemyRotation:IsValid() == false then 
		SendMessage("enemyRotation is not found")
		return
	end

	local angleYaw = playerYaw - enemyRotation.Yaw
	angleYaw = angleYaw + 180
	if angleYaw > 360 then 
		angleYaw = angleYaw - 360
	end
	PlayAngle("DefaultDamage",angleYaw,0)
	SendMessage("DefaultDamage")
	SendMessage(tostring(angleYaw))
end

function PlayHaptic(self,eventId)
	SendMessage("--------------------------------")
	SendMessage("PlayHaptic")
	if eventId:get():ToString() == "drinkpotion" then
		if os.clock() - drinkTime < 0.2 then
			return
		end
		drinkTime = os.clock()
		SendMessage("Drinking")
		truegear.play_effect_by_uuid("Drinking")
	end
end

function OnDroppedEvent(self)
	SendMessage("--------------------------------")
	SendMessage("OnDroppedEvent")
	if self:get():GetPropertyValue("Left Hand") then
		SendMessage("LeftHandDropItem")
		leftHandItem = nil
	else
		SendMessage("RightHandDropItem")
		rightHandItem = nil
	end
end

function OnGripped(self)
	SendMessage("--------------------------------")
	SendMessage("OnGripped")
	if self:get():GetPropertyValue("Left Hand") then
		leftHandItem = self:get():GetPropertyValue("Grip Information").GrippedObject:GetFullName()
		SendMessage("LeftHandGrabItem")
		truegear.play_effect_by_uuid("LeftHandGrabItem")
	else
		rightHandItem = self:get():GetPropertyValue("Grip Information").GrippedObject:GetFullName()
		SendMessage("RightHandGrabItem")
		truegear.play_effect_by_uuid("RightHandGrabItem")
	end
end

function OnHitHaptic(self)
	SendMessage("--------------------------------")
	if self:get().RealSwingStrength < 0.3 then
		if leftHandItem == self:get():GetFullName() then
			SendMessage("LeftHandItemLightHit")
			truegear.play_effect_by_uuid("LeftHandItemLightHit")
		end
		if rightHandItem == self:get():GetFullName() then
			SendMessage("RightHandItemLightHit")
			truegear.play_effect_by_uuid("RightHandItemLightHit")
		end
	elseif self:get().RealSwingStrength < 1 then
		if leftHandItem == self:get():GetFullName() then
			SendMessage("LeftHandItemMidHit")
			truegear.play_effect_by_uuid("LeftHandItemMidHit")
		end
		if rightHandItem == self:get():GetFullName() then
			SendMessage("RightHandItemMidHit")
			truegear.play_effect_by_uuid("RightHandItemMidHit")
		end
	else
		if leftHandItem == self:get():GetFullName() then
			SendMessage("LeftHandItemHeavyHit")
			truegear.play_effect_by_uuid("LeftHandItemHeavyHit")
		end
		if rightHandItem == self:get():GetFullName() then
			SendMessage("RightHandItemHeavyHit")
			truegear.play_effect_by_uuid("RightHandItemHeavyHit")
		end
	end
end

function OnPullHaptic(self)
	if os.clock() - pullTime < 0.07 then
		return
	end
	pullTime = os.clock()
	SendMessage("--------------------------------")
	SendMessage("PullString")
	truegear.play_effect_by_uuid("PullString")
end

function OnShootHaptic(self)
	SendMessage("--------------------------------")
	SendMessage("OnShootHaptic")
	if leftHandItem == self:get():GetFullName() then
		SendMessage("LeftHandStaffShoot")
		truegear.play_effect_by_uuid("LeftHandStaffShoot")
	end
	if rightHandItem == self:get():GetFullName() then
		SendMessage("RightHandStaffShoot")
		truegear.play_effect_by_uuid("RightHandStaffShoot")
	end
end

truegear.seek_by_uuid("DefaultDamage")
truegear.init("1910860", "Grimlord")

function CheckPlayerSpawned()
	RegisterHook("/Script/Engine.PlayerController:ClientRestart", function()
		if resetHook then
			local ran, errorMsg = pcall(RegisterHooks)
			if ran then
				SendMessage("--------------------------------")
				SendMessage("Teleport")
				truegear.play_effect_by_uuid("Teleport")
				resetHook = false
			else
				print(errorMsg)
			end
		end		
	end)
end

SendMessage("TrueGear Mod is Loaded");
CheckPlayerSpawned()
