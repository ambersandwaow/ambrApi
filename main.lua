--doing this so this mod and the original can be compatable
AmbrApi = SMODS.current_mod
Ambray = {}
--stolen from flower pot :)
assert(AmbrApi.lovely, 'mod could not load. Please ensure that ambrApi is not nested.\nCorrected file depth: "Balatro/Mods/ambrApi/main.lua"')

assert(SMODS.load_file('src/functions.lua'))()
assert(SMODS.load_file('src/hooks.lua'))()
assert(SMODS.load_file('src/misc.lua'))()
assert(SMODS.load_file('src/quests.lua'))()

AmbrApi.custom_card_areas = function(G)
    Ambray.questArea(G)
    Ambray.nowharea(G)
end