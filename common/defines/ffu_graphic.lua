    NDefines.NGraphics.COUNTRY_COLOR_SATURATION_MODIFIER = 0.6 -- Vanilla 0.6   HFU 0.9
    NDefines.NGraphics.COUNTRY_COLOR_BRIGHTNESS_MODIFIER = 0.85 -- Vanilla 0.8   HFU 0.9

	NDefines_Graphics.NAirGfx.AIRPLANES_ANIMATION_GLOBAL_SPEED_PER_GAMESPEED = { 0.1, 0.1, 0.20, 0.45, 0.50, 0.85 } -- Speed factor for each game speed (begin with paused). Larger value = faster animation.
	
	NDefines_Graphics.NAirGfx.BOMBERS_DIVISION_FACTOR = 900					-- Number of effective bombers in a strategic region will be divided by this factor.
	NDefines_Graphics.NAirGfx.MISSILES_DIVISION_FACTOR = 20					-- Number of missiles shown in a strategic region will be divided by this factor.
	NDefines_Graphics.NAirGfx.FIGHTERS_DIVISION_FACTOR = 50					-- Number of missiles shown in a strategic region will be divided by this factor.
	NDefines_Graphics.NAirGfx.SCOUT_PLANE_DIVISION_FACTOR = 60				-- Number of missiles shown in a strategic region will be divided by this factor.
	NDefines_Graphics.NAirGfx.TRANSPORT_DIVISION_FACTOR = 40
	NDefines_Graphics.NAirGfx.MAX_MISSILE_BOMBING_SCENARIOS = 10		-- Midpoint between 15 and 4
	NDefines_Graphics.NAirGfx.MAX_PATROL_SCENARIOS = 12					-- Midpoint between 20 and 4
	NDefines_Graphics.NAirGfx.MAX_BOMBING_SCENARIOS = 12				-- Midpoint between 20 and 5
	NDefines_Graphics.NAirGfx.MAX_DOGFIGHTS_SCENARIOS = 12				-- Midpoint between 20 and 5
	NDefines_Graphics.NAirGfx.MAX_TRANSPORT_SCENARIOS = 11				-- Midpoint between 20 and 2
	NDefines_Graphics.NAirGfx.MAX_TRAINING_SCENARIOS = 11				-- Midpoint between 20 and 2
	NDefines_Graphics.NAirGfx.MAX_SCOUT_SCENARIOS = 11					-- Midpoint between 20 and 2

	-- Разнесение сценариев по времени и траектории, чтобы самолёты не накладывались друг на друга
	NDefines_Graphics.NAirGfx.RANDOM_SCENARIO_ANIMATION_MAX_DELAY = 15.0	-- Vanilla 3.0
	NDefines_Graphics.NAirGfx.AIRPLANES_CURVE_MAX_EXTRAPOLATION = 40.0		-- Vanilla 20.0
	NDefines_Graphics.NAirGfx.AIRPLANES_3_BOMBER_BOMBING_ANIM = 999			-- Убирает плотные вертикальные тройки bomber_3_CAS (интервал костей 1.76 ед.)


	NDefines_Graphics.NGraphics.PROVINCE_BORDER_FADE_NEAR = 800
	NDefines_Graphics.NGraphics.PROVINCE_BORDER_FADE_FAR = 900
	NDefines_Graphics.NGraphics.STATE_BORDER_FADE_NEAR = 800
	NDefines_Graphics.NGraphics.STATE_BORDER_FADE_FAR = 900
    NDefines_Graphics.NGraphics.DRAW_SHADOWS_CUTOFF = 0
    NDefines_Graphics.NGraphics.DRAW_SHADOWS_FADE_LENGTH = 0
	NDefines_Graphics.NGraphics.DRAW_FOW_CUTOFF = 0
	NDefines_Graphics.NGraphics.DRAW_FOW_FADE_LENGTH = 0
	
	NDefines_Graphics.NGraphics.UNITS_DISTANCE_CUTOFF = 150
	NDefines_Graphics.NGraphics.DRAW_REFRACTIONS_CUTOFF = 150
	NDefines_Graphics.NGraphics.MAPICON_GROUP_PASSES = 10
	
	NDefines_Graphics.NGraphics.WEATHER_DISTANCE_CUTOFF = 1500 -- At what distance weather effects are hidden (was 10500)
	NDefines_Graphics.NGraphics.WEATHER_ZOOM_IN_CUTOFF = 358 -- At what distance weather effects are faded out the most when zooming in (was 1)

	NDefines_Graphics.NGraphics.BORDER_WIDTH = 2.5