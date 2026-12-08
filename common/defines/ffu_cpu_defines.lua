-- FFU2 CPU, AI & Savegame Performance Defines

-- AI tick intervals (FFU2 is a 14-nation MP mod; reduce wasted AI background ticks)
NDefines.NAI.REMOVE_OBSOLETE_TEMPLATE_DAYS = -1
NDefines.NAI.DIPLOMACY_ACCEPT_ATTACHE_BASE = 100	-- Base value of attache acceptance (help is welcome)
NDefines.NAI.AIFC_UPDATE_FREQUENCY_DAYS = 1095		-- Vanilla 5; force concentration AI logic
NDefines.NAI.EQUIPMENT_MARKET_UPDATE_FREQUENCY_DAYS = 365	-- Vanilla 11; market is disabled in FFU2
NDefines.NAI.AI_UPDATE_ROLES_FREQUENCY_HOURS = 168	-- Vanilla 48
NDefines.NAI.AI_NAVAL_GOALS_UPDATE_FREQUENCY_DAYS = 30		-- Vanilla 7
NDefines.NAI.AI_CONVOY_COUNT_CACHE_REBUILD_INTERVAL_HOURS = 168	-- Vanilla 20
NDefines.NAI.RESEARCH_DAYS_BETWEEN_WEIGHT_UPDATE = 30		-- Vanilla 7
NDefines.NAI.DAYS_BETWEEN_CHECK_BEST_DOCTRINE = 90	-- Vanilla 30
NDefines.NAI.DAYS_BETWEEN_CHECK_BEST_TEMPLATE = 30	-- Vanilla 7
NDefines.NAI.DAYS_BETWEEN_CHECK_BEST_EQUIPMENT = 30	-- Vanilla 7
NDefines.NAI.DAYS_BETWEEN_AIR_PRIORITIES_UPDATE = 14		-- Vanilla 4
NDefines.NAI.RAIDS_CREATE_FREQUENCY_DAYS = 30		-- Vanilla 7

-- Hourly/frame performance caps
NDefines.NRaids.MAX_STATE_TARGETS_TO_EVALUATE_PER_HOUR = 10	-- Vanilla 50 (PERFORMANCE: HOURLY TICK)
NDefines.NRaids.MAX_TARGETS_TO_UPDATE_PER_FRAME = 20		-- Vanilla 100 (PERFORMANCE: FRAME)

-- Savegame & memory bloat reduction (trim historical logs stored in text saves)
NDefines.NCountry.GARRISON_LOG_MAX_MONTHS = 1				-- Vanilla 12
NDefines.NNavy.CONVOY_LOSS_HISTORY_TIMEOUT_MONTHS = 2		-- Vanilla 24
NDefines.NAI.MAX_PORT_STRIKE_HISTORY_TO_REMEMBER = 50		-- Vanilla 5000
NDefines.NMilitary.CASUALTY_COUNT_FOR_HISTORY_ENTRY = 500000	-- Vanilla 40000
