--these all have to have the mod prefix bc they get loaded after the expected time
Ambray.Quest{--Universal Basic Income
    atlas = 'ambrapi_atlas',
    key = 'ambray_ubi',
    pos = {x = 1, y = 0},
    ambrayDragNowhere = true,
    config = {extra = {limit = 0, extraDollars = 5}},
    loc_vars = function(self, iq, card)
        return{vars = {card.ability.extra.limit, card.ability.extra.extraDollars}}
    end,
    complete = function(self, card, context)
        if context.money_altered and ((G.GAME.dollars or 0) + (G.GAME.dollar_buffer or 0) + context.amount) <= card.ability.extra.limit then
            return{dollars = G.GAME.ambrayQuestReward + card.ability.extra.extraDollars}
        end
    end,
}
Ambray.Quest{--Sharpening Stone
    atlas = 'ambrapi_atlas',
    key = 'ambray_stone',
    pos = {x = 0, y = 0},
    pixel_size = {w = 71, h = 71},
    config = {extra = {enhancement = false, count = 3}},
    loc_vars = function(self, iq, card)
        if card.ability.extra.enhancement then
            return{vars = {
                card.ability.extra.count,
                localize{type = 'name_text', set = 'Enhanced', key = card.ability.extra.enhancement}
            }}
        end
        return{key = 'q_ambray_stoner', vars = {
            card.ability.extra.count
        }}
    end,
    add_to_deck = function(self, card)
        card.ability.extra.enhancement = SMODS.poll_enhancement{guaranteed = true}
    end,
    complete = function(self, card, context)
        if context.after then
            local tally = 0
            for _, car in pairs(context.full_hand) do
                if SMODS.has_enhancement(car, card.ability.extra.enhancement) then
                    tally = tally + 1
                end
            end
            if tally >= card.ability.extra.count then
                return true
            end
        end
        if context.clickCard and context.card == card then
            Ambray.previewCard({set = 'Enhanced', key = card.ability.extra.enhancement}, 1, {removeFront = true, count = card.ability.extra.count})
        end
    end
}

SMODS.Voucher{--Quest Merchant
    key = 'ambray_quest_merchant',
    atlas = 'atlas',
    pos = {x = 2, y = 0},
    config = {extra = {rate = 1.5, slots = 1}},
    loc_vars = function(self, iq, card)
        return{vars = {card.ability.extra.rate, card.ability.extra.slots}}
    end,
    redeem = function(self, card)
        G.GAME.quest_rate = G.GAME.quest_rate * card.ability.extra.rate
        G.quests.config.card_limit = G.quests.config.card_limit + card.ability.extra.slots
    end
}
SMODS.Voucher{--Quest Tycoon
    key = 'ambray_quest_tycoon',
    atlas = 'atlas',
    unlocked = false,
    pos = {x = 2, y = 1},
    config = {extra = {rate = 1.5, reward = 2, req = 50}},
    loc_vars = function(self, iq, card)
        return{vars = {card.ability.extra.rate, card.ability.extra.reward}}
    end,
    redeem = function(self, card)
        G.GAME.quest_rate = G.GAME.quest_rate * card.ability.extra.rate
        G.GAME.ambrayQuestReward = G.GAME.ambrayQuestReward * card.ability.extra.reward
    end,
    locked_loc_vars = function(self, iq, card)
        return{vars = {card.ability.extra.req, G.PROFILES[G.SETTINGS.profile].career_stats.c_quests_bought}}
    end,
    check_for_unlock = function(self, args)
        return args.type == 'career_stat' and args.statname == 'c_quests_bought' and
        G.PROFILES[G.SETTINGS.profile].career_stats.c_quests_bought >= self.config.extra.req
    end
}

SMODS.Booster{
    key = 'ambray_smallQuestPack',
    config = {choose = 1, extra = 3},
    atlas = 'atlas',
    pos = {x = 1, y = 1},
    group_key = 'questPack',
    weight = 2,
    cost = 4,
    kind = 'Quest',
    create_card = function(self, card, i)
        return{set = 'Quest', area = G.pack_cards, skip_materialize = true, soulable = true, key_append = 'questPackGen'}
    end,
    ease_background_colour = function(self)
        ease_colour(G.C.DYN_UI.MAIN, G.C.SET.Quest)
        ease_background_colour({new_colour = G.C.SET.Quest, special_colour = G.C.SECONDARY_SET.Quest, contrast = 2})
    end,
}
SMODS.Booster{
    key = 'ambray_mediumQuestPack',
    config = {choose = 1, extra = 5},
    atlas = 'atlas',
    pos = {x = 1, y = 1},
    group_key = 'questPack',
    weight = 1,
    cost = 6,
    kind = 'Quest',
    create_card = function(self, card, i)
        return create_card("Quest", G.pack_cards, nil, nil, true, true, nil, "medQuestPack")
    end,
    loc_vars = function(self, iq, card)
        return{vars = {math.min(card.ability.choose + (G.GAME.modifiers.booster_choice_mod or 0), math.max(1, card.ability.extra +
        (G.GAME.modifiers.booster_size_mod or 0))), math.max(1, card.ability.extra + (G.GAME.modifiers.booster_size_mod or 0))}}
    end,
    ease_background_colour = function(self)
        ease_colour(G.C.DYN_UI.MAIN, G.C.SET.Quest)
        ease_background_colour({new_colour = G.C.SET.Quest, special_colour = G.C.SECONDARY_SET.Quest, contrast = 2})
    end,
}