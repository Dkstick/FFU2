--NNAVY DEFINES
NDefines.NNavy.NAVAL_TRANSFER_BASE_SPEED = 18	--3x Vanilla, so moving to Kuwait is faster
NDefines.NNavy.SUPPLY_NEED_FACTOR = 0										-- Changed from vanilla becausee of a weird bug where using too much supply while docked leads to the fleet having no range or fuel
NDefines.NNavy.INITIAL_ALLOWED_DOCKYARD_RATIO_FOR_REPAIRS = 1.0
NDefines.NNavy.TRAINING_ACCIDENT_CHANCES = 0
NDefines.NNavy.ACCIDENTS_CHANCE_BALANCE_FACTOR = 0
NDefines.NNavy.NAVAL_RANGE_TO_INGAME_DISTANCE = 0.20
NDefines.NNavy.PRIDE_OF_THE_FLEET_UNASSIGN_COST = 0

NDefines.NNavy.MISSION_FUEL_COSTS = {  
		0.0, -- HOLD (consumes fuel HOLD_MISSION_MOVEMENT_COST fuel while moving)
		0.5, -- PATROL		
		1.0, -- STRIKE FORCE (does not cost fuel at base, and uses IN_COMBAT_FUEL_COST in combat. this is just for the movement in between)	
		0.5, -- CONVOY RAIDING
		0.5, -- CONVOY ESCORT
		1.0, -- MINES PLANTING	
		1.0, -- MINES SWEEPING	
		0.0, -- TRAIN
		0.0, -- RESERVE_FLEET (consumes fuel HOLD_MISSION_MOVEMENT_COST fuel while moving)
		0.5, -- NAVAL_INVASION_SUPPORT (does not cost fuel at base, only costs while doing bombardment and escorting units)
	}

NDefines.NNavy.HOLD_MISSION_MOVEMENT_COST = 0.5								
NDefines.NNavy.IN_COMBAT_FUEL_COST = 1.0

NDefines.NNavy.MISSION_SUPREMACY_RATIOS = { 
		0.0, -- HOLD
		1.0, -- PATROL		
		0.0, -- STRIKE FORCE 
		0.5, -- CONVOY RAIDING
		0.5, -- CONVOY ESCORT
		0.3, -- MINES PLANTING	
		0.3, -- MINES SWEEPING	
		0.0, -- TRAIN
		0.0, -- RESERVE_FLEET
		0.0, -- NAVAL_INVASION_SUPPORT
	}
	
NDefines.NNavy.COMBAT_ARMOR_PIERCING_CRITICAL_BONUS = 1.5
NDefines.NNavy.COMBAT_DAMAGE_RANDOMNESS = 0					--In battle damage have 0% of randomness
NDefines.NNavy.COMBAT_TORPEDO_CRITICAL_CHANCE = 0.5			--Torpedo have higher crit damage chance (default 0.1)
NDefines.NNavy.BASE_SPOTTING = 20
NDefines.NNavy.CONVOY_ATTACK_BASE_FACTOR = 1				--Each convoy, passing through naval region can be found
NDefines.NNavy.BEST_CAPITALS_TO_SCREENS_RATIO = 0.25		--Basically 4 screens for 1 capital

NDefines.NNavy.GUN_HIT_PROFILES = { 80.0, 50.0, 80.0 }		--kinda chance of guns hitting the ship {hard attack(), torpedoes, light attack}. in vanilla { 80.0, 100.0, 45.0 }

--Postioning debuffs:
NDefines.NNavy.HIGHER_SHIP_RATIO_POSITIONING_PENALTY_FACTOR	= 0.5				--if one side has more ships than the other, that side will get this penalty for each +100% ship ratio it has
NDefines.NNavy.HIGHER_CARRIER_RATIO_POSITIONING_PENALTY_FACTOR = 0				-- no penalty for no carriers
NDefines.NNavy.MAX_POSITIONING_PENALTY_FROM_HIGHER_SHIP_RATIO = 1				--basically you get full debuff from low positioning
NDefines.NNavy.CONVOY_ATTACK_BASE_FACTOR = 1						--Each convoy, passing through naval region can be found

NDefines.NNavy.BEST_CAPITALS_TO_SCREENS_RATIO = 0.5					--Basically 2 screens for 1 capital
NDefines.NNavy.SCREEN_RATIO_FOR_FULL_SCREENING_FOR_CAPITALS = 0.5	--Basically 2 screens for 1 capital

NDefines.NNavy.GUN_HIT_PROFILES = { 80.0, 50.0, 80.0 }		--kinda chance of guns hitting the ship {hard attack(), torpedoes, light attack}. in vanilla { 80.0, 100.0, 45.0 }

--Postioning debuffs:
NDefines.NNavy.HIGHER_SHIP_RATIO_POSITIONING_PENALTY_FACTOR	= 0.5				--if one side has more ships than the other, that side will get this penalty for each +100% ship ratio it has
NDefines.NNavy.HIGHER_CARRIER_RATIO_POSITIONING_PENALTY_FACTOR = 0				-- no penalty for no carriers
NDefines.NNavy.MAX_POSITIONING_PENALTY_FROM_HIGHER_SHIP_RATIO = 1				--basically you get full debuff from low positioning
NDefines.NNavy.MAX_POSITIONING_PENALTY_FOR_NEWLY_JOINED_SHIPS = 0.0
NDefines.NNavy.DAMAGE_PENALTY_ON_MINIMUM_POSITIONING = 0.8	
NDefines.NNavy.SCREENING_EFFICIENCY_PENALTY_ON_MINIMUM_POSITIONING = 0.8