-- FFU 1.19 : les compagnies de QG 1.19 sont desactivees dans FFU (common/units/hq_support.txt).
-- Sans QG deploye, le jeu appliquait -20 % de planification max et -20 % de vitesse de planification :
-- ces malus sont neutralises (1.0 = aucun effet). Les bonus de QG (LEADER_MOD / ABILITY) sont deja neutres sans QG.
NDefines.NMilitary.PLANNING_CAP_NO_HQ_SCALING = 1.0
NDefines.NMilitary.PLANNING_SPEED_NO_HQ_SCALING = 1.0
NDefines.NMilitary.PLANNING_CAP_COMMS_SCALING = { 1.0, 1.0, 1.0, 1.0, 1.0 }
NDefines.NMilitary.PLANNING_SPEED_COMMS_SCALING = { 1.0, 1.0, 1.0, 1.0, 1.0 }
-- FFU 1.19 : la rangee de "soutien regimentaire" ajoutee en 1.19 sous les compagnies de soutien est retiree du designer de divisions
-- (elle permettait trop de compagnies de soutien). Meme valeur que celle utilisee par le jeu pour les QG.
NDefines.NMilitary.MAX_REGIMENTAL_SUPPORT_WIDTH = 0
NDefines.NMilitary.MAX_REGIMENTAL_SUPPORT_HEIGHT = 0