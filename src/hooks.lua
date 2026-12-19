local oldstartrun = G.start_run
function G:start_run(args, ...)
    local ret = oldstartrun(self, args, ...)
    Ambray.event(function()
        for _, card in pairs(G.nowhere.cards) do
            card.disable_align = true
            card.T.r = 0
        end
        return true
    end, 1, {blocking = false})
    G.GAME.ambrayQuestReward = 15
    return ret
end

local oldgeneratecardui = generate_card_ui
function generate_card_ui(_c, full_UI_table, specific_vars, card_type, badges, hide_desc, main_start, main_end, card, ...)
    specific_vars = specific_vars or {}
    if card and Ambray.shouldActuallyHideDesc(card) then
        specific_vars.no_name = true
        return oldgeneratecardui(_c, full_UI_table, specific_vars, card_type, badges, true, Ambray.misprintInfo(), Ambray.misprintInfo(), card, ...)
    end
    return oldgeneratecardui(_c, full_UI_table, specific_vars, card_type, badges, hide_desc, main_start, main_end, card, ...)
end

local oldcardsetsprites = Card.set_sprites
function Card:set_sprites(_center, _front, ...)
    local front = Ambray.find(self, 'ambrayNewFront')
    if front then
        _center = G.P_CENTERS[front]
    end
    return oldcardsetsprites(self, _center, _front, ...)
end

local oldcardsetcost = Card.set_cost
function Card:set_cost(...)
    local fard = Ambray.find(self, 'ambrayNewFront')
    if fard then
        self.base_cost = G.P_CENTERS[fard].cost
    end
    return oldcardsetcost(self, ...)
end

local oldcardsetability = Card.set_ability
function Card:set_ability(center, initial, delay_sprites, ...)
    local ret = oldcardsetability(self, center, initial, delay_sprites, ...)
    if type(center) == 'string' then
        center = G.P_CENTERS[center]
    end
    for _,v in pairs(G.P_CENTERS) do
        if v == center and v.set ~= 'Default' and v.set ~= 'Enhanced' then
            self.ambrayRemoveChildren = true
            if self.children and self.children.front then
                self.children.front:remove()
                self.children.front = nil
            end
            return ret
        end
    end
    self.ambrayRemoveChildren = false
    return ret
end

local oldemplace = CardArea.emplace
function CardArea:emplace(card, location, stay_flipped, ...)
    local ret = oldemplace(self, card, location, stay_flipped, ...)
    if card.children and card.children.front then
        if Ambray.find(card, 'ambrayRemoveChildren') then
            card.children.front:remove()
            card.children.front = nil
        end
    end
    return ret
end

local oldcardflip = Card.flip
function Card:flip(...)
    local ret, args, to, delay = oldcardflip(self, ...), ...
    args = args or {}
    to = args.to
    delay = args.delay or 0
    Ambray.simpleEvent(function()
        if to == 'front' then
            self.ability.wheel_flipped = nil
            self.flipping = 'b2f'
            self.facing = 'front'
            self.pinch.x = true
        elseif to == 'back' then
            self.flipping = 'f2b'
            self.facing = 'back'
            self.pinch.x = true
        end
        return true
    end, delay, nil, nil, not args.delay and 'immediate')
    return ret
end

local oldcardclick = Card.click
function Card:click(...)
    local ret = oldcardclick(self, ...)
    if self.area ~= G.hand and self.highlighted and not G.VIEWING_DECK and not G.SETTINGS.paused then
        SMODS.calculate_context{clickCard = true, card = self}
    end
    return ret
end

local oldcardhover = Card.hover
function Card:hover(...)
    local ret = oldcardhover(self, ...)
    if self.children and self.children.front then
        if Ambray.find(self, 'ambrayRemoveChildren') then
            self.children.front:remove()
            self.children.front = nil
        end
    end
    return ret
end

--#region quests
local oldcanselectfrombooster = G.FUNCS.can_select_from_booster
G.FUNCS.can_select_from_booster = function(e)
    if e.config.ref_table.ability.set == 'Quest' then
        e.config.colour = G.C.GREEN
        e.config.button = 'ambraySelectQuest'
    else
        return oldcanselectfrombooster(e)
    end
end

local oldsmodsgetcardareas = SMODS.get_card_areas
function SMODS.get_card_areas(_type, _context, ...)
    local g = oldsmodsgetcardareas(_type, _context, ...)
    if _type == 'jokers' then
        table.insert(g, (G.quests or nil))
    end
    return g
end

local oldsmodsgettext = SMODS.get_select_text
function SMODS.get_select_text(card, pack, ...)
    if card.ability and card.ability.set == 'Quest' then
        local text = 'b_select'
        if G.quests and G.quests.cards and #G.quests.cards >= G.quests.config.card_limit then
            text = 'k_ambray_replace'
        end
        return localize(text)
    end
    return oldsmodsgettext(card, pack, ...)
end

local oldcheckforspace = G.FUNCS.check_for_buy_space
function G.FUNCS.check_for_buy_space(card, ...)
    if card.ability.set == 'Quest' then
        if #G.quests.cards >= G.quests.config.card_limit then
            alert_no_space(card, G.quests)
            return false
        else
            return true
        end
    end
    local ret = oldcheckforspace(card, ...)
    return ret
end

local oldcreatecard = create_card
function create_card(_type, area, legendary, _rarity, skip_materialize, soulable, forced_key, key_append, ...)
    local ret, done
    if area then
        ret = oldcreatecard(_type, area, legendary, _rarity, skip_materialize, soulable, forced_key, key_append, ...)
        done = true
    end
    if G.quests and G.quests.cards then
        area = _type == 'Quest' and G.quests or area
        if forced_key and string.sub(forced_key, 1, 2) == 'q_' then
            area = G.quests
        end
    end
    if ret:shouldDragToNowhere() then
        area = G.nowhere
    end
    if not done then
        ret = oldcreatecard(_type, area, legendary, _rarity, skip_materialize, soulable, forced_key, key_append, ...)
    end
    return ret
end

local oldsmodsgetoptionalfeatures = SMODS.get_optional_features
function SMODS.get_optional_features(...)
    local ret = oldsmodsgetoptionalfeatures(...)
    if SMODS.optional_features.ambrayPremadeSet then
        assert(SMODS.load_file('src/optionalFeatures.lua', 'ambrapi'))()
    end
    return ret
end

local oldsmodscreatecard = SMODS.create_card
function SMODS.create_card(t, ...)
    if t.area then
        return oldsmodscreatecard(t, ...)
    end
    if G.quests and G.quests.cards then
        t.area = t.set == 'Quest' and G.quests or area
        if t.key and string.sub(t.key, 1, 2) == 'q_' then
            t.area = G.quests
        end
    end
    return oldsmodscreatecard(t, ...)
end
--#endregion

--everything below is stolen from aikoyori (:
--i modified everything so much that idk if i have to include this anymore honestly

local oldcardareainit = CardArea.init
function CardArea:init(X, Y, W, H, cofig, ...)
    local ret = oldcardareainit(self, X, Y, W, H, cofig, ...)
    if not self.states.collide.can then
        self.states.collide.can = true
    end
    return ret
end

local oldcardupdate = Card.update
function Card:update(dt, ...)
    local ret = oldcardupdate(self, dt, ...)
    if Ambray.shouldSteal(self) then
        self.states.drag.can = true
        self.states.click.can = true
    end
    return ret
end

local oldcardareaaligncards = CardArea.align_cards
function CardArea:align_cards(...)
    local ret = oldcardareaaligncards(self, ...)
    if G.GAME.ambrayDrag and not G.GAME.ambrayTheft and self == G.play and self.states.collide.can then
        self.states.collide.can = false
    end
    return ret
end

local oldcardstopdrag = Card.stop_drag
function Card:stop_drag(...)
    local area = self.area
    if area ~= G.nowhere and self:shouldDragToNowhere() then
        --i wish i made this have an args table #annoyed
        Ambray.sendCard(area, G.nowhere, self, nil, nil, nil, true)
        self.T.r = 0
        return oldcardstopdrag(self, ...)
    end
    for _,v in ipairs(G.CONTROLLER.collision_list) do
        if v ~= G.nowhere and v:is(CardArea) then
            area = v
            break
        end
    end
    if area ~= self.area and area ~= G.play then
        if not (area == G.shop_jokers and not Ambray.shouldSteal(self)) and Ambray.shouldDrag(self, area) then
            Ambray.sendCard(self.area, area, self, 1)
            area:align_cards()
        end
    end
    return oldcardstopdrag(self, ...)
end