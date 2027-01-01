scenedef: {
    ;trick:
    ;you can make more exits than indicated on the meta tag
    ;and so then you could reference the unlisted ones
    ;in code somehow to unlock them
    ;make sure to render it separately then i guess?
    ;dunno just spitballin here
    
    
    .castle:
        dw data_castle_gfx          ;0  ;ptr to graphics sheet
        db $00                      ;2  ;scene index (for event array indexing)
        dw objlist_castle           ;3  ;ptr to interactible object list
        dw scenedef_castle_exits    ;5  ;list of exits, below
        dw str_castle               ;7  ;overall description of scene
        dw str_castlespeak          ;9  ;string for use when speaking
        
        ..exits: {
            db $02  ;number of exits
                    ;destination scene        xx,  yy for drawing sprite
            ...0: dw scenedef_ooze      : db $41, $47
            ...1: dw scenedef_tree      : db $7e, $47
            ...2: dw scenedef_island    : db $10, $47
        }
        
        
    .dragon:
        dw data_dragon_gfx          ;0  ;ptr to graphics sheet
        db $01                      ;2  ;scene index (for event array indexing)
        dw objlist_castle           ;3  ;ptr to interactible object list
        dw scenedef_dragon_exits    ;5  ;list of exits, below
        dw str_dragon               ;7  ;overall description of scene
        dw str_dragonspeak          ;9  ;string for use when speaking
        
        ..exits: {
            db $00  ;number of exits            ;zero exits!! unlock the escape somehow?
                    ;destination scene        xx,  yy for drawing sprite
            ...0: dw scenedef_island    : db $18, $18
        }
    
    
    .tree:
        dw data_tree_gfx            ;ptr to graphics sheet
        db $03                      ;scene index (for event array indexing)
        dw objlist_tree             ;ptr to interactible object list
        dw scenedef_tree_exits
        dw str_tree
        dw str_treespeak
        
        ..exits: {
            db $02
            ...0: dw scenedef_castle    : db $10, $40
            ...1: dw scenedef_sisters   : db $7a, $40
        }
        
    .treewitch:
        dw data_treewitch_gfx       ;ptr to graphics sheet
        db $04                      ;scene index (for event array indexing)
        dw objlist_tree             ;ptr to interactible object list
        dw scenedef_treewitch_exits
        dw str_treewitch
        dw str_treewitchspeak
        
        ..exits: {
            db $01
            ...0: dw scenedef_tree      : db $40, $78
            ;...1: dw scenedef_sisters   : db $7a, $40
        }
        
        
    .ooze:
        dw data_ooze_gfx            ;ptr to graphics sheet
        db $05                      ;scene index (for event array indexing)
        dw objlist_castle           ;ptr to interactible object list
        dw scenedef_ooze_exits
        dw str_ooze
        dw str_oozespeak
        
        ..exits: {
            db $01
            ...0: dw scenedef_castle      : db $44, $79
           ;...1: dw scenedef_elated      : db $7e, $17
           ;...2: dw scenedef_treedb      : db $08, $08
        }
        
        
    .elated:
        dw data_elated_gfx          ;ptr to graphics sheet
        db $06                      ;scene index (for event array indexing)
        dw objlist_castle           ;ptr to interactible object list
        dw scenedef_elated_exits
        dw str_elated
        dw str_elatedspeak
        
        ..exits: {
            db $01
            ...0: dw scenedef_ooze        : db $44, $79
           ;...1: dw scenedef_castle      : db $7e, $47
           ;...2: dw scenedef_treedb      : db $08, $08
        }
        
        
    .island:
        dw data_island_gfx          ;ptr to graphics sheet
        db $07                      ;scene index (for event array indexing)
        dw objlist_castle           ;ptr to interactible object list
        dw scenedef_island_exits
        dw str_island
        dw str_islandspeak
        
        ..exits: {
            db $01
            ;...1: dw scenedef_castle    : db $2f, $09
            ...0: dw scenedef_dragon    : db $6e, $6e
        }
        
        
    .jumpscare:
        dw data_jumpscare_gfx       ;ptr to graphics sheet
        db $08                      ;scene index (for event array indexing)
        dw objlist_castle           ;ptr to interactible object list
        dw scenedef_jumpscare_exits
        dw str_jumpscare
        dw str_jumpscarespeak
        
        ..exits: {
            db $00
            ;...1: dw scenedef_castle    : db $2f, $09
            ;...0: dw scenedef_dragon    : db $6e, $6e
        }
        
        
    .sisters:
        dw data_sisters_gfx         ;ptr to graphics sheet
        db $09                      ;scene index (for event array indexing)
        dw objlist_tree             ;ptr to interactible object list
        dw scenedef_sisters_exits   ;
        dw str_sisters              ;
        dw str_sistersspeak         ;
        
        ..exits: {
            db $01
            ...0: dw scenedef_tree      : db $10, $40
        }
}
