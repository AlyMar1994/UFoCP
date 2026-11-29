-- $Id: //depot/Projects/StarWars_Expansion/Run/Data/Scripts/GameObject/ObjectScript_MissileShield.lua#2 $
--/////////////////////////////////////////////////////////////////////////////////////////////////
--
-- (C) Petroglyph Games, Inc.
--
--
--  *****           **                          *                   *
--  *   **          *                           *                   *
--  *    *          *                           *                   *
--  *    *          *     *                 *   *          *        *
--  *   *     *** ******  * **  ****      ***   * *      * *****    * ***
--  *  **    *  *   *     **   *   **   **  *   *  *    * **   **   **   *
--  ***     *****   *     *   *     *  *    *   *  *   **  *    *   *    *
--  *       *       *     *   *     *  *    *   *   *  *   *    *   *    *
--  *       *       *     *   *     *  *    *   *   * **   *   *    *    *
--  *       **       *    *   **   *   **   *   *    **    *  *     *   *
-- **        ****     **  *    ****     *****   *    **    ***      *   *
--                                          *        *     *
--                                          *        *     *
--                                          *       *      *
--                                      *  *        *      *
--                                      ****       *       *
--
--/////////////////////////////////////////////////////////////////////////////////////////////////
-- C O N F I D E N T I A L   S O U R C E   C O D E -- D O   N O T   D I S T R I B U T E
--/////////////////////////////////////////////////////////////////////////////////////////////////
--
--              $File: //depot/Projects/StarWars_Expansion/Run/Data/Scripts/GameObject/ObjectScript_MissileShield.lua $
--
--    Original Author: James Yarrow
--
--            $Author: Galyana $
--
--            $Change:  $
--
--          $DateTime: 2026/11/29 14:48:00 $
--
--          $Revision: #4 $
--
--/////////////////////////////////////////////////////////////////////////////////////////////////

require("PGStateMachine")

function Definitions()
	ServiceRate = 1

	Define_State("State_Init", State_Init);
	Define_State("State_AI_Autofire", State_AI_Autofire)
	Define_State("State_Human_No_Autofire", State_Human_No_Autofire)
	Define_State("State_Human_Autofire", State_Human_Autofire)

	ability_name = "MISSILE_SHIELD"
	using_missile_shield = nil
end

function State_Init(message)
	if message == OnEnter then

		-- prevent this from doing anything in galactic mode
		if Get_Game_Mode() == "Galactic" then
			ScriptExit()
		end

		using_missile_shield = false

		if Object.Get_Owner().Is_Human() then
			Set_Next_State("State_Human_No_Autofire")
		else
			Set_Next_State("State_AI_Autofire")
		end
	end
end

-- projectile.Is_Affected_By_Missile_Shield() Applies to ROCKET and MPTL_ROCKET
-- projectile.Is_Affected_By_Laser_Defense() Applies to ROCKET, MPTL_ROCKET, and MISSILE
function State_AI_Autofire(message)
	if message == OnUpdate then
		if Object.Is_Ability_Ready(ability_name) and not using_missile_shield then
			local enemy = FindDeadlyEnemy(Object)
			if TestValid(enemy) then
				local projectile_types = enemy.Get_All_Projectile_Types()
				for _, projectile in pairs(projectile_types) do
					if TestValid(projectile) then
						if projectile.Is_Affected_By_Laser_Defense() then
							Object.Activate_Ability(ability_name, true)
							if Get_Game_Mode() == "Space" then
								using_missile_shield = true
								Register_Timer(Cancel_Missile_Shield, 60)
								DebugMessage("%s -- Registered Timer at %s", tostring(Script), tostring(GetCurrentTime.Frame()))
								break
							else
								break
							end
						end
					end
				end
			end
		end

		-- Land units can change hands
		if Object.Get_Owner().Is_Human() then
			Set_Next_State("State_Human_No_Autofire")
		end
	end
end

function Cancel_Missile_Shield()
	if Object.Is_Ability_Active(ability_name) then
		Object.Activate_Ability(ability_name, false)
		using_missile_shield = false
	end
end

function State_Human_No_Autofire(message)
	if message == OnUpdate then
		if Object.Is_Ability_Autofire(ability_name) then
			Set_Next_State("State_Human_Autofire")
		end
	end
end

function State_Human_Autofire(message)
	if message == OnUpdate then
		if Object.Is_Ability_Autofire(ability_name) then
			if Object.Is_Ability_Ready(ability_name) then
				local enemy = FindDeadlyEnemy(Object)
				if TestValid(enemy) then
					local projectile_types = enemy.Get_All_Projectile_Types()
					for _, projectile in pairs(projectile_types) do
						if TestValid(projectile) then
							if projectile.Is_Affected_By_Laser_Defense() then
								Object.Activate_Ability(ability_name, true)
								return
							end
						end
					end
				end
			end
		else
			Set_Next_State("State_Human_No_Autofire")
		end
	end
end
