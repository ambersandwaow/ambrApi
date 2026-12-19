return{
    descriptions = {
        Other = {
            p_ambray_smallQuestPack = {
                name = 'Paqueta de Misión pequeña',
                text = {
                    "Elije {C:attention}#1#{} de hasta",
                    "{C:attention}#2#{C:quest} Misiónes{}"
                }
            },
            p_ambray_mediumQuestPack = {
                name = 'Paqueta de Misión normal',
                text = {
                    "Elije {C:attention}#1#{} de hasta",
                    "{C:attention}#2#{C:quest} Misiónes{}"
                }
            },
            undiscovered_quest = {
                name = '¿lo saben?',
                text = {
                    'no lo saben',
                    ':pensive:'
                }
            },
            ambrayQuestTip = {
                name = 'Misión',
                text = {
                    'Cuando un {C:quest}Misión{} esta completada',
                    'lo es {C:red}destruido{} y recibes {C:money}$15',
                    '{C:quest}Misiónes{} no pueden estar {C:money}vendido'
                }
            },
        },
        Quest = {
            q_ambray_ubi = {
                name = 'Universal Basic Income',
                text = {
                    {
                        'Esta {C:quest}Misión{} esta completada cuando',
                        'tienes {C:money}$#1#{} o menos'
                    },
                    {
                        'Esta {C:quest}Misión{} gana {C:money}$#2#',
                        'mas cuando está completada'
                    }
                }
            },
            q_ambray_stone = {
                name = 'Sharpening Stone',
                text = {
                    'This {C:quest}Quest{} is complete when',
                    'you play {C:attention}#1# #2#',
                    'in the same hand'
                }
            },
            q_ambray_stoner = {
                name = 'Sharpening Stone',
                text = {
                    'This {C:quest}Quest{} is complete when',
                    'you play {C:attention}#1#{} of the same',
                    'enhancement in the same hand'
                }
            }
        },
        Voucher = {
            v_ambray_quest_merchant = {
                name = 'Quest Merchant',
                text = {
                    "Las cartas {C:quest}Misión{} aparecen",
                    "{C:attention}#1#X{} veces más",
                    "seguido en la tienda",
                    "{C:attention}+#2#{} ranura misión",
                }
            },
            v_ambray_quest_tycoon = {
                name = 'Magnate de Misión',
                text = {
                    "Las cartas {C:quest}Misión{} aparecen",
                    "{C:attention}#1#X{} veces más",
                    "seguido en la tienda",
                    'La {C:attention}recompensa{} de completer',
                    '{C:quest}Misiónes{} es {C:attention}#2#X{} mas'
                },
                unlock = {
                    'Compra un total de',
                    '{C:attention}#1#{} Cartas {C:quest}Misión',
                    'de la tienda',
                    '{C:inactive}#2#'
                }
            },
        },
    },
    misc = {
        dictionary = {
            b_quest_cards = 'Cartas Misión',
            k_quest = 'Misión',
            questPack = 'Paquete de Misión',
        },
        labels = {
            quest = 'Misión',
        },
    },
}