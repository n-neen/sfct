;===========================================================================================
;====================================  M A I N  ============================================
;===========================================================================================
;
;this file contains main, and all top-level states, except those which only have a vector
;here, like main gameplay, which is in its own file. also contains some important
;system routines like fadein, fadeout
;
;there are some assumptions made that main.asm and interrupts.asm will be in the same bank!

main: {
    phk
    plb
    
    jsr layerblending
    
    jsl rng
    and w_nmicounter
    sta w_randomcounter
    
    ;lda w_hdma_enable
    ;beq .nohdma
    ;jsl hdma_top
    ;.nohdma:
    
    lda w_programstate
    asl
    tax
    
    jsr (main_table,x)
    
    jsr waitfornmi
    
    jmp main
    
    .table: {
        ;don't forget to make a corresponding define in defines.asm
        ;!state_[name]
        
        dw  loadscene,                  ;0      ;prepare intro text scene
            gameplay_vector,            ;1      ;loads dialog scenes in order when button pressed
            setup                       ;2
    }
}



;===========================================================================================
;=============================== LAYER BLENDING HANDLER ====================================
;===========================================================================================

layerblending: {
    lda w_layerblendmode
    asl
    tax
    
    sep #$20
    jsr (layerblending_list,x)
    rep #$20
    
    rts
    
    .list: {
        dw  .default            ;0
    }
    
    .default: {
        ;default screen configuration
        
        lda #%00000010
        sta w_colormathlogic
        ;sta $2130
        
        lda #%10100100      ;color math layers
        sta w_colormathlayers
        ;sta $2131
        
        lda #%00010001      ;main screen layers ;leave 2 out for irq reasons
        sta w_mainscreenlayers
        ;sta $212c
        
        lda #%00000100      ;subscreen layers
        sta w_subscreenlayers
        ;sta $212d
        rts
    }
}

randomgfx:
{
    ldx #$2000
    -
    jsl rng
    lda w_random1
    sta.l l_decompressionbuffer,x
    dex
    dex
    bpl -
    
    ldx #!spritegfx                             ;destination in vram
    lda #$2000
    jsl load_buffertovram                       ;dma gfx to vram
    
    rts
}

load_scene_graphics: {
    ldx w_scene_ptr                                         ;src ptr = graphics
    lda.l (bank(scenedef)<<16)+0,x
    tax
    
    ldy #l_decompressionbuffer                              ;dest ptr
    lda #bank(scenedef)|(bank(l_decompressionbuffer)<<8)    ;bank for src:dest
    jsl lz4_decompress
    ;returns A = size, for next routine
    
    ldx #!bg1tiles                                          ;destination in vram
    jsl load_buffertovram_1bppexpand                        ;dma gfx to vram
    
    rts
}

load_scene: {
    sta w_scene_ptr
    tax
    
    lda.l (bank(scenedef)<<16)+2,x
    and #$00ff
    sta w_scene_index
    
    lda.l (bank(scenedef)<<16)+5,x
    sta w_scene_exits
    
    lda.l (bank(scenedef)<<16)+7,x
    sta w_scene_descript
    
    lda.l (bank(scenedef)<<16)+9,x
    sta w_scene_speech
    
    
    
    jsr init_gameplay_vars
    
    jsr waitfornmi
    jsr disablenmi
    jsr screenoff
    
    jsr load_scene_graphics
    
    jsr enablenmi
    jsr waitfornmi
    jsr screenon
    
    rts
}


init_gameplay_vars: {
    lda #$0001
    sta w_scene_speech_possible
    
    lda #!bg2_default_yscroll
    sta w_bg2yscroll
    
    stz w_scene_show_descript
    
    lda #$0001
    sta w_scene_speech_possible
    
    rts
}

setup: {
    ;jml $c0ffc0            ;lol
    
    jsr waitfornmi
    jsr screenoff
    jsr disablenmi
    
    ;gameplay init
    stz w_cursor_state
    
    lda #!cursor_starting_x
    sta w_cursor_x
    
    lda #!cursor_starting_y
    sta w_cursor_y
    
    lda #!bg2_default_yscroll
    sta w_bg2yscroll
    
    stz p_d
    stz p_f
    stz p_11
    
    ;palette 
    {
        ldx #$0100
        -
        lda.l data_fairy_pal,x
        sta w_cgrambuffer,x
        sta w_cgrambuffer+$100,x
        dex
        dex
        bpl -
    }
    
    ;tilemap
    %decompress_call(data_default_map, l_decompressionbuffer, bg1tilemap)
    
    ;font sheet
    %decompress_call_1bpp_expand(data_font, l_decompressionbuffer, bg1tiles+$800)
    
    ;sprite_gfx
    %decompress_call(data_sprite_gfx, l_decompressionbuffer, spritegfx)
    
    
    ;for some reason, calling load_scene here crashes?!
    ;definitely solve that one at some point, yeaup
    
    lda #scenedef_castle                ;initial scene
    tax
    lda.l (bank(scenedef)<<16)+5,x      ;exits ptr
    sta w_scene_exits
    
    lda.l (bank(scenedef)<<16)+7,x      ;description string ptr
    sta w_scene_descript
    
    lda.l (bank(scenedef)<<16)+9,x      
    sta w_scene_speech
    
    txa
    jsr load_scene_graphics
    jsr init_gameplay_vars
    jsl oam_cleanbuffer
    
    lda #!state_gameplay
    sta w_programstate
    
    jsr enablenmi
    jsr waitfornmi
    jsr screenon
    
    rts
}


loadscene: {
    jsr screenoff
    jsr disablenmi   

    ;do the thing here in this order:
    
        ;populate scene area of memory: pointers, init values for:
            ;cursor, state, exits' states
        ;grab pointers for graphics sheet for scene
        ;decompress
        ;put in vram
    
    jsr enablenmi
    jsr waitfornmi
    
    jsr fadein
    jsr screenon
    
    lda #!state_gameplay
    sta w_programstate
    
    rts
}


gameplay_vector: {
    jsl gameplay
    
    rts
}