function Ambray.clamp(v, min, max)
    return math.min(max, math.max(v, min))
end

---returns min or max depending on whichever v is closer to
function Ambray.step(v, min, max)
    local avg = (min + max) / 2
    local lb, ub = min - avg, max - avg
    return Ambray.clamp((v - avg) * math.huge, lb, ub) + avg
end

function Ambray.killGame()
    if ((G or {}).SOUND_MANAGER or {}).channel then
        G.SOUND_MANAGER.channel:push({
            type = "kill",
        })
    end
    if ((G or {}).SAVE_MANAGER or {}).channel then
        G.SAVE_MANAGER.channel:push({
            type = "kill",
        })
    end
    if ((G or {}).HTTP_MANAGER or {}).channel then
        G.HTTP_MANAGER.channel:push({
            type = "kill",
        })
    end
    assert(require "lovely".reload_patches())
    love.event.quit()
end

function Ambray.contains(table, element, prepend)
    if not table and element then return false end
    for _, value in pairs(table) do
        if prepend and type(element) == string then
            element = prepend..element
        end
        if value == element then
            return true
        end
    end
    return false
end

function Ambray.findPos(table, val)
    for index, v in pairs(table) do
        if v == val then
            return index
        end
    end
    return false
end

function Ambray.removeFromTable(tabel, val)
    local index = Ambray.findPos(tabel, val)
    if index then
        table.remove(tabel, index)
        return true
    end
    return false
end

function Ambray.getKey(card)
    return card and card.config and card.config.center and card.config.center.key
end

---@param class string the class prefix of the object
---@param mod string the prefix of the mod to add
---@param keys table strings to add prefixes to
---@return table keys new keys
function Ambray.addPrefixes(class, mod, keys)
    if type(keys) ~= 'table' then
        keys = {keys}
    end
    local ret = {}
    for i, v in pairs(keys) do
        ret[i] = class..'_'..mod..'_'..v
    end
    return ret
end

---returns an element from table that is not element
---@param table table the table to return from
---@param element any what not to return
---@return any return the found thing
---@return number count how many atempts had to be made before the outcome was found
function Ambray.notThis(table, element)
    if type(element) ~= 'table' then
        element = {element}
    end
    local ret = pseudorandom_element(table)
    local count = 0
    for _, elle in pairs(element) do
        while ret == elle do
            ret = pseudorandom_element(table, count)
            count = count + 1
            if count > 10000 then
                return ret, count
            end
        end
    end
    return ret, count
end

---@param card Card the card to search
---@param target string the name of the index being searched for
---@return any
---not exhaustive
function Ambray.find(card, target)
    if not (card and target) then return nil end
    return card[target] or (card.config and card.config[target] or (card.config.center and card.config.center[target])) or
    (card.edition and card.edition[target]) or (card.ability and card.ability[target])
end

function Ambray.stealFromShop(card, to)
    Ambray.event(function()
        Ambray.sendCard(card.area, to, card)
        card:add_to_deck()
        if card.children.price then
            card.children.price:remove()
        end
        card.children.price = nil
        if card.children.buy_button then
            card.children.buy_button:remove()
        end
        card.children.buy_button = nil
        remove_nils(card.children)
        return true
    end)
end

function G.FUNCS.ambraySpanishTranslation()
    love.system.openURL("https://forms.gle/B8oRimXYQBz6eniS6")
end

function G.FUNCS.ambraySelectQuest(e, mute, nosave)
    for i = 1, #G.quests.cards - G.quests.config.card_limit + 1 do
        SMODS.destroy_cards(G.quests.cards[i])
    end
    Ambray.simpleEvent(function()
        G.FUNCS.use_card(e, mute, nosave)
        return true
    end, #G.quests.cards >= G.quests.config.card_limit and 0.75 or 0)
end

--this is stolen directly from smods since it only exists in a version unsupported by multiplayer
function Ambray.isPlayingCard(card)
    if not type(card) == "table" then return false end
    local set = (card.ability or {}).set or ((card.config or {}).center or {}).set
    return card.playing_card or set == "Default" or set == "Enhanced"
end

function Ambray.questArea(G)
    local abcdefg = 0
    if MP and MP.LOBBY and MP.LOBBY.code then abcdefg = 3 end
    G.quests = CardArea(
        G.consumeables.T.x + 0.8, G.consumeables.T.y + 3 + abcdefg,
        G.consumeables.T.w / 1.2, G.consumeables.T.h,
        {
            card_limit = 2, type = 'joker', highlight_limit = 1, align_buttons = true,
            lr_padding = -10, card_w = 1
        }
    )
end

function Ambray.nowharea(G)
    G.nowhere = CardArea(
        -5, 5, 0, 0,
        {card_limit = math.huge, type = 'joker', highlight_limit = 0}
    )
    function G.nowhere:align_cards() end
    function G.nowhere:remove_from_highlighted(card)
        if card then
            card:highlight(false)
        end
    end
end

---moves a card to anywhere on screen\
---area.remove, if the card should be removed from its current area\
---area.to, area the card should be emplaced to\
---area.delay, delay that the emplacement should have\
---all above are optional
---@param card Card
---@param pos table
---@param area? table
function Ambray.moveTo(card, pos, area)
    if not pos then
        pos = {x = 0, y = 0, r = 0}
    end
    local mod = G.TILESCALE * G.TILESIZE * 2.5
    local w, h = love.graphics.getWidth() / mod, love.graphics.getHeight() / mod
    if area and area.remove then
        card.area:remove_card(card)
    end
    if area and area.to then
        Ambray.simpleEvent(function()
            area.to:emplace(card)
            return true
        end, area.delay)
    end
    card.T.x = w + (pos.x or 0)
    card.T.y = h + (pos.y or 0)
    card.T.r = pos.r or 0
    card.NEW_ALIGNMENT = true
end

---creates and destroys 1 or more cards with some animations and a bunch of options,\
---can only create one type of card\
---\
---args.count - how many copies to make\
---args.pop - plays a little flip animation\
---args.pos - {x = x, y = y} position\
---args.removeFront - removes the little pips on playing cards\
---args.mod - callback function to modify the cards in any arbitrary way
---@param card table accepts either a card that it can copy or args for SMODS.create_card
---@param time number
---@param args? table
function Ambray.previewCard(card, time, args)
    if Ambray.viewing then return end
    Ambray.viewing = true
    args = args or {}
    local pos, pop, car = args.pos or {x = 0, y = 0}, args.pop, {}
    for i = 1, (args.count or 1) do
        car[i] = Object.is(card, Card) and SMODS.copy_card(card, {no_add = true}) or SMODS.create_card(card)
        car[i].states.drag.can = false
        car[i].ord = i
    end
    if args.removeFront then
        for _, ca in pairs(car) do
            if ca.children and ca.children.front then
                ca.children.front:remove()
                ca.children.front = nil
            end
        end
    end
    for i, ca in pairs(car) do
        if args.mod then
            args.mod(ca)
        end
        if pop then
            ca:flip{to = 'back'}
        else
            ca:flip{to = 'front'}
        end
        Ambray.moveTo(ca, {x = (pos.x+(i-math.ceil(#car/2)))*ca.T.w, y = pos.y*ca.T.h, r = pos.r})
    end
    if pop then
        for _, ca in pairs(car) do
            ca:flip{to = 'front', delay = 1.5}
        end
        for _, ca in pairs(car) do
            ca:flip{to = 'back', delay = (0.5 + time) * G.SPEEDFACTOR}
        end
    end
    Ambray.simpleEvent(function()
        SMODS.destroy_cards(car)
        Ambray.viewing = false
        return true
    end, (0.5 + time) * G.SPEEDFACTOR)
end

function Ambray.loseRound()
    G.STATE = G.STATES.GAME_OVER
    if not G.GAME.won and not G.GAME.seeded and not G.GAME.challenge then
        G.PROFILES[G.SETTINGS.profile].high_scores.current_streak.amt = 0
    end
    G:save_settings()
    G.FILE_HANDLER.force = true
    G.STATE_COMPLETE = false
end

Ambray.misprintInfo = function()
    local idk = {}
    for i = 1,8 do
        idk[i+1] = {
            n = G.UIT.O, config = {object = DynaText{
                string = Ambray.letters, colours = {G.C.UI.TEXT_DARK}, pop_in_rate = 9999999,
                silent = true, random_element = true, pop_delay = 0.5, scale = 0.32, min_cycle_time = 0
            }}
        }
    end
    return idk
end

---@deprecated
---deprecated, use Ambray.event()
function Ambray.simpleEvent(func, delay, blocking, blockable, trigger)
    G.E_MANAGER:add_event(Event{
        func = func,
        delay = delay or 0.1,
        blocking = blocking or true,
        blockable = blockable or true,
        trigger = trigger or delay == 0 and 'immediate' or 'after',
    })
end

--args - delay, blocking, blockable, trigger, no_delete, and timer
function Ambray.event(func, delay, args)
    args = args or {}
    G.E_MANAGER:add_event(Event{
        func = func,
        delay = delay or 0.1,
        blocking = args.blocking or true,
        blockable = args.blockable or true,
        trigger = args.trigger or delay == 0 and 'immediate' or 'after',
        no_delete = args.noDelete,
        timer = args.timer
    })
end

---@param remove? Card
---@param areas? table
---@return table --table of all highlighted cards and a table of all cardareas with highlighted cards in them
function Ambray.getHighlightedCards(remove, areas)
    local bleh, graa, nuhuh, nuh = {}, {}, false, false
    if not areas then
        areas = {}
        for _,i in pairs(G.I.CARDAREA) do
            areas[#areas+1] = i
        end
    end
    if type(areas) ~= 'table' then
        areas = {areas}
    end
    for _,i in pairs(areas) do
        if i.highlighted then
            for _,j in pairs(i.highlighted) do
                if j == remove then
                    nuh = true
                else
                    nuhuh = true
                    bleh[#bleh+1] = j
                end
            end
            if nuh and not nuhuh then
                graa[#graa+1] = i
            end
        end
    end
    return{bleh, graa}
end

--why isnt this a base game thing?
function Card:ambraySetRank(rank)
    rank = rank or SMODS.Ranks[self.base.value] or {}
    self.base.nominal = rank.nominal or 0
    self.base.face_nominal = rank.face_nominal or 0
    self.base.id = rank.id
end

--#region shouldstuff

function Card:shouldDragToNowhere()
    if G.VIEWING_DECK or G.SETTINGS.paused then return false end
    if self.area == G.nowhere or Ambray.find(self, 'ambrayDragNowhere') then return true end
    return false
end

function Ambray.shouldActuallyHideDesc(card)
    return Ambray.find(card, 'ambrayShouldHideDesc')
end

function Ambray.shouldShowDifferentFront(card)
    return Ambray.find(card, 'ambrayNewFront')
end

function Card:shouldDragOverride()
    if Ambray.find(self, 'ambrayDragOverride') or
    self:shouldStealOverride() then return true end
    return false
end

function Card:shouldStealOverride()
    if Ambray.find(self, 'ambrayStealOverride') then return true end
    if SMODS.has_enhancement(self, 'm_gaia_amber') or SMODS.has_enhancement(self, 'm_gaia_gaia') or
    SMODS.has_enhancement(self, 'm_gaia_amberv1') or SMODS.has_enhancement(self, 'm_gaia_gaiav1') then
        self.ambrayStealOverride = true
        return true
    end
    return false
end

function Ambray.shouldDrag(card, area)
    if G.VIEWING_DECK or G.SETTINGS.paused or (area == G.hand and G.STATE == G.STATES.SHOP) then return false end
    if card and card:shouldDragOverride() or G.GAME.ambrayDrag then return true end
    return false
end

function Ambray.shouldSteal(card)
    if G.VIEWING_DECK or G.SETTINGS.paused then return false end
    if G.GAME.ambrayTheft or card and card:shouldStealOverride() then return true end
    return false
end

--#endregion

---@return Card card
function Ambray.toPlayingCard(card, rank, suit)
    if not card then return card end
    if Ambray.isPlayingCard(card) then
        return card
    end
    local base = pseudorandom_element(G.P_CARDS, pseudoseed("toPlayingCard"))
    Ambray.simpleEvent(function()
        card:set_base(base)
        if rank then
            card:ambraySetRank(rank)
        end
        if suit then
            card:change_suit(suit)
        end
        card.ambrayRemoveChildren = true
        if card.children and card.children.front then
            card.children.front:remove()
            card.children.front = nil
        end
        return true
    end)
    return card
end

--this was mostly copy pasted from aikoyori\
--which was itself mostly copy pasted from vanilla
function Ambray.sendCard(from, to, card, percent, sort, delay, mute, stay_flipped, vol, forced_facing)
    percent = percent or 50
    sort = sort or false
    local drawn = nil
    Ambray.simpleEvent(function()
        local function removeareas()
            for _, cardarea in pairs(G.I.CARDAREA) do
                if cardarea and cardarea.cards then
                    cardarea:remove_card(card)
                end
            end
        end
        if not to or not to.cards then
            removeareas()
            return true
        end
        if card then
            removeareas()
            if from == G.hand or from == G.deck then
                Ambray.removeFromTable(G.playing_cards, card)
            end
            if card and to == G.hand and not (card.states and card.states.visible) then
                card.states.visible = true
            end
            if to then
                card = Ambray.toPlayingCard(card)
                if card and not card.area then
                    to:emplace(card)
                end
            end
        else
            card = to:draw_card_from(from, stay_flipped)
            if card and to == G.hand and not card.states.visible then
                card.states.visible = true
            end
        end
        if card then drawn = true end
        if not mute and drawn then
            if from == G.deck or from == G.hand or from == G.play or from == G.jokers or from == G.consumeables or from == G.discard then
                G.VIBRATION = G.VIBRATION + 0.6
            end
            play_sound('card1', 0.85 + percent * 0.2 / 100, 0.6 * (vol or 1))
        end
        if sort then to:sort() end
        SMODS.drawn_cards = SMODS.drawn_cards or {}
        if card and card.playing_card then SMODS.drawn_cards[#SMODS.drawn_cards+1] = card end
        if to == (G.deck or G.hand) then
            G.playing_cards[#G.playing_cards+1] = card
        end
        if forced_facing then
            card:flip{to = forced_facing}
        end
        return true
    end, delay, not (G.SETTINGS.GAMESPEED >= 999 and ((to == G.hand and from == G.deck) or (to == G.deck and from == G.hand))), nil, 'before')
end

--putting this at the bottom bc it sucks
function Ambray.useQuest()
    local quack = math.random(1, 13)
    if quack == 1 then
        play_sound('ambrapi_eggDelta')
    elseif quack == 2 then
        play_sound('ambrapi_tenna')
    elseif quack == 3 then
        play_sound('ambrapi_myKing')
    elseif quack == 4 then
        play_sound('ambrapi_glue')
    elseif quack == 5 then
        play_sound('ambrapi_imFalling')
    elseif quack == 6 then
        play_sound('ambrapi_splat')
    elseif quack == 7 then
        play_sound('ambrapi_sustingus')
    elseif quack == 8 then
        play_sound('ambrapi_itsMyJarona')
    elseif quack == 9 then
        play_sound('ambrapi_jaOrange')
    elseif quack == 10 then
        play_sound('ambrapi_eatingMyFlesh')
    elseif quack == 11 then
        play_sound('ambrapi_lady')
    else
        play_sound('ambrapi_sax')
    end
end