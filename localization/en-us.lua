return{
    descriptions = {
        Other = {
            p_ambray_smallQuestPack = {
                name = 'Baby Quest pack',
                text = {
                    "Choose {C:attention}#1#{} of up to",
                    "{C:attention}#2#{C:quest} Quest{} cards"
                }
            },
            p_ambray_mediumQuestPack = {
                name = 'Medium Quest pack',
                text = {
                    "Choose {C:attention}#1#{} of up to",
                    "{C:attention}#2#{C:quest} Quest{} cards"
                }
            },
            undiscovered_quest = {
                name = 'do they know?',
                text = {
                    'they dont know',
                    ':pensive:'
                }
            },
            ambrayQuestTip = {
                name = 'Quest',
                text = {
                    'When a {C:quest}Quest{} is complete',
                    'it is {C:red}destroyed{} and you get {C:money}$15',
                    '{C:quest}Quests{} cannot be {C:money}sold'
                }
            },
        },
        Quest = {
            q_ambray_ubi = {
                name = 'Universal Basic Income',
                text = {
                    {
                        'This {C:quest}Quest{} is completed when',
                        'you have {C:money}$#1#{} or less'
                    },
                    {
                        'This {C:quest}Quest{} gives an extra',
                        '{C:money}$#2#{} when it is complete'
                    }
                }
            },
            q_ambray_stone = {
                name = 'Sharpening Stone',
                text = {
                    'This {C:quest}Quest{} is complete when',
                    'you play {C:attention}#1# #2#',
                    'in the same hand',
                    '{C:inactive}click for a preview!'
                }
            },
            q_ambray_stoner = {
                name = 'Sharpening Stone',
                text = {
                    'This {C:quest}Quest{} is complete when',
                    'you play {C:attention}#1#{} of the same',
                    'enhancement in the same hand'
                }
            },
        },
        Voucher = {
            v_ambray_quest_merchant = {
                name = 'Quest Merchant',
                text = {
                    "{C:quest}Quest{} cards appear",
                    "{C:attention}#1#X{} more frequently",
                    "in the shop",
                    "{C:attention}+#2#{} quest slot",
                }
            },
            v_ambray_quest_tycoon = {
                name = 'Quest Tycoon',
                text = {
                    "{C:quest}Quest{} cards appear",
                    "{C:attention}#1#X{} more frequently",
                    "in the shop",
                    'The {C:attention}reward{} for completing',
                    '{C:quest}Quests{} is {C:attention}#2#X{}'
                },
                unlock = {
                    'Buy a total of',
                    '{C:attention}#1#{C:quest} Quest{} cards',
                    'from the shop',
                    '{C:inactive}#2#'
                }
            },
        }
    },
    misc = {
        dictionary = {
            b_quest_cards = 'Quest Cards',
            k_quest = 'Quest',
            questPack = 'Quest Pack',
        },
        labels = {
            quest = 'Quest',
        }
    }
}