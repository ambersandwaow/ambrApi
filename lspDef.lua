---@diagnostic disable: missing-return

--check main.lua for why this exists
SMODS.ConsumableType {
}

---@class Ambray.Quest: SMODS.Consumable
---@field complete? fun(self: Ambray.Quest|table, card: Card|table, context: CalcContext|table)
---
---same as calculate except returning does the default stuff\
---you can customize what it does by returning\
---{message = 'string to have as a message', dollars = #amount of dollars, sound = 'any sound that can be played with play_sound()'}\
---everything else is exactly the same as SMODS.Consumable just with a few preset things
Ambray.Quest = SMODS.Consumable:extend {
}

function Ambray.clamp(v, min, max)
end

---returns min or max depending on whichever v is closer to
function Ambray.step(v, min, max)
end

function Ambray.killGame()
end

function Ambray.contains(table, element, prepend)
end

function Ambray.findPos(table, val)
end

function Ambray.removeFromTable(tabel, val)
end

function Ambray.getKey(card)
end

---@param class string the class prefix of the object
---@param mod string the prefix of the mod to add
---@param keys table strings to add prefixes to
---@return table keys new keys
function Ambray.addPrefixes(class, mod, keys)
end

---returns an element from table that is not element
---@param table table the table to return from
---@param element any what not to return
---@return any return the found thing
---@return number count how many atempts had to be made before the outcome was found
function Ambray.notThis(table, element)
end

---@param card Card the card to search
---@param target string the name of the index being searched for
---@return any
---not exhaustive
function Ambray.find(card, target)
end

function Ambray.stealFromShop(card, to)
end

function G.FUNCS.ambraySpanishTranslation()
end

function G.FUNCS.ambraySelectQuest(e, mute, nosave)
end

--this is stolen directly from smods since it only exists in a version unsupported by multiplayer
function Ambray.isPlayingCard(card)
end

function Ambray.questArea(G)
end

function Ambray.nowharea(G)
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
end

function Ambray.loseRound()
end

Ambray.misprintInfo = function()
end

---@deprecated
---deprecated, use Ambray.event()
function Ambray.simpleEvent(func, delay, blocking, blockable, trigger)
end

--args - delay, blocking, blockable, trigger, no_delete, and timer
function Ambray.event(func, delay, args)
end

---@param remove? Card
---@param areas? table
---@return table --table of all highlighted cards and a table of all cardareas with highlighted cards in them
function Ambray.getHighlightedCards(remove, areas)
end

--why isnt this a base game thing?
function Card:ambraySetRank(rank)
end

--#region shouldstuff

function Card:shouldDragToNowhere()
end

function Ambray.shouldActuallyHideDesc(card)
end

function Ambray.shouldShowDifferentFront(card)
end

function Card:shouldDragOverride()
end

function Card:shouldStealOverride()
end

function Ambray.shouldDrag(card, area)
end

function Ambray.shouldSteal(card)
end

--#endregion

---@return Card card
function Ambray.toPlayingCard(card, rank, suit)
end

--this was mostly copy pasted from aikoyori\
--which was itself mostly copy pasted from vanilla
function Ambray.sendCard(from, to, card, percent, sort, delay, mute, stay_flipped, vol, forced_facing)
end

--putting this at the bottom bc it sucks
function Ambray.useQuest()
end
