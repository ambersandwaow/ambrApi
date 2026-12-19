# ambrApi (ambray api)

an api mod for adding quests and a bunch of stuff

## installation

requires [Lovely](https://github.com/ethangreen-dev/lovely-injector) and [smods](https://github.com/Steamodded/smods)


## usage

### general
>!NOTE, almost everything i write uses camelCasing instead of underscores

i recommend looking through [the mod this came from](https://github.com/ambersandwaow/ambrays-gay-lab-balatro) to see how to implement things and the many little helpers i added that i cant explain very well

ofc looking through the source code here will get you most of that knowledge

### lsp [(language server protocol)](https://en.wikipedia.org/wiki/Language_Server_Protocol)

the .lspDef file is useful if you want to copy into where youre working to get the comments without having to have the whole thing loaded on ram\
also the lspDefExtractor python thing is cool if you wanna make your own

### quests

i added a few simple quests to use as reference, which you can load in game as a `SMODS.optional_feature`, called `ambrayPremadeSet`

to make a quest basically just create a normal calculate function but call it 'complete' and return true when you want the quest to be completed\
(be destroyed and give the reward)\
you can also return table with values for `sound`, `message`, and `dollars` to customize them

if you need to define a calculate function for quests you can do
<details>
<summary>(expand for code)</summary>

```lua
calculate = function(self, card, context)
    --your code here
    local originalCalc = Ambray.Quest.calculate(self, card, context)
    if originalCalc then
        return originalCalc
    end
    --your code here
end
```
</details>

you can also copy the original code and completely change it for individual quests

## list of helper things and their usage

these can be placed anywhere in a card, for example in the center you could do 

```lua
SMODS.Joker{
    ambrayDragOverride = true
}
```
or you could put it anywhere on the fly, something like

```lua
local example = SMODS.create_card{key = 'j_joker'}
example.ambrayDragOverride = true
```

### ambrayDragOverride
emplaces any card in the area below where the player stopped dragging

### ambrayStealOverride
does the same as the last one, but allows the card to be manipulated regardless of area\
for example `G.shop` or `G.play`

### ambrayDragNowhere
forces cards to `G.nowhere` when dragged (an area that doesnt restrict where the cards can be)\
this is kinda neiche but its useful sometimes

### ambrayShouldHideDesc
replaces default description with random characters (this makes sense if you see it in game)

### ambrayNewFront
this is kinda useless, just use `Card:set_sprites(_center, _front)` instead