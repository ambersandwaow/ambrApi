--check main.lua for why this exists
SMODS.ConsumableType{
    key = 'Quest',
    default = pcall(pseudorandom_element, G.P_CENTERS_POOLS and G.P_CENTERS_POOLS.Quests) or 'j_joker',
    collection_rows = {4, 4},
    primary_colour = HEX('004E4E'),
    secondary_colour = HEX('00aeae'),
    shop_rate = 2,
    select_card = G.quests
}

---@class Ambray.Quest: SMODS.Consumable
---@field complete? fun(self: Ambray.Quest|table, card: Card|table, context: CalcContext|table)
---
---same as calculate except returning does the default stuff\
---you can customize what it does by returning\
---{message = 'string to have as a message', dollars = #amount of dollars, sound = 'any sound that can be played with play_sound()'}\
---everything else is exactly the same as SMODS.Consumable just with a few preset things
Ambray.Quest = SMODS.Consumable:extend{
    cost = 4,
    quest = true,
    set = 'Quest',
    class_prefix = 'q',
    atlas = 'ambray_consumables',
    keep_on_use = function()
        return true
    end,
    can_use = function()
        return true
    end,
    use = function()
        Ambray.useQuest()
    end,
    generate_ui = function(self, info_queue, card, desc_nodes, specific_vars, full_UI_table)
        info_queue[#info_queue+1] = {key = 'ambrayQuestTip', set = 'Other'}
        SMODS.Center.generate_ui(self, info_queue, card, desc_nodes, specific_vars, full_UI_table)
    end,
    calculate = function(self, card, context)
        local result = G.P_CENTERS[Ambray.getKey(card)].complete(self, card, context)
        if result then
            if type(result) ~= 'table' then
                result = {result}
            end
            result.sound = result.sound or 'ambray_yippie'
            result.message = result.message or 'yippie!'
            result.dollars = result.dollars or G.GAME.ambrayQuestReward
            Ambray.simpleEvent(function()
                card:juice_up(1, 3)
                play_sound(result.sound)
                return true
            end)
            SMODS.destroy_cards(card)
            SMODS.calculate_context{questComplete = true, card = card}
            G.GAME.questsComplete = (G.GAME.questsComplete or 0) + 1
            inc_career_stat('completeQuest', 1)
            check_for_unlock{type = 'completeQuest'}
            return{message = result.message, dollars = result.dollars}
        end
    end,
    --mostly copy pasted from SMODS
    inject = function(self)
        SMODS.Center.inject(self)
        G.P_CENTER_POOLS.Quests = G.P_CENTER_POOLS.Quests or {}
        SMODS.insert_pool(G.P_CENTER_POOLS.Quests, self)
        self.type = SMODS.ConsumableTypes[self.set]
        if self.hidden then
            self.soul_set = self.soul_set or 'Spectral'
            self.soul_rate = self.soul_rate or 0.1
            table.insert(self.legendaries, self)
        end
        if self.type and self.type.inject_card and type(self.type.inject_card) == 'function' then
            self.type:inject_card(self)
        end
    end,
    delete = function(self)
        SMODS.remove_pool(G.P_CENTER_POOLS['Quests'], self.key)
        SMODS.Consumable.super.delete(self)
    end
}