gameplay: {
    ;top level main gameplay routine
    
    phk
    plb
    
    stz w_oam_index
    
    ;set up irq
    lda.w #!irq_command_start_text_box
    sta w_irq_command
    jsr irq_settarget
    jsr irq_enable
    cli
    
    jsr check_global_buttons
    
    jsr cursor_top                      ;cursor is basically the player character
                                        ;so a lot of the game's logic happens here
    
    jsr show_exits                      ;draw sprites based on entries in scenedef
    ;jsr show_speech_toggle
    
    ;jsr show_descript
    
    jsl oam_cleanbuffer
    
    rtl
}

set_event: {
    ;each scene gets 8 event bits
    ;probably a lot but it's a very lazy way or writing this so
    
    ;A = event bit index
    
    tay
    lda #$0000
    sec
    
    -
    rol
    dey
    bpl -
    sta d_4
    
    ldx w_scene_index
    lda w_scene_event_array,x
    ora d_4
    sta w_scene_event_array,x
    
    rts
}

show_descript: {
    ;maybe don't want to repeatedly show the long-winded
    ;descriptos of the scenes as the player will get impatient
    ;if they have already read one multiple times
    ;we should probably have an even system for marking
    ;the room as having been in once before
    ;and then we can display the message on only the first
    ;time the player has been in the room
    
    lda w_scene_show_descript
    bne +
    {
        ldx w_scene_descript
        ldy #!msg_default_start_line
        jsr msg_display
        
        lda #$0001
        sta w_scene_show_descript
    }
    +
    
    rts
}

show_speech_toggle: {
    lda w_scene_speech_possible
    beq +
    
    ldx #$00e0
    ldy #$0068
    lda #$0004
    jsr draw_sprite
    
    +
    rts
}

check_global_buttons: {
    ;============================== CHECK GLOBAL BUTTONS ===================================
    ;anything that needs to happen regardless of the cursor's state or the queued action
    ;so,
    ;B for clearing cursor action and indicator
    ;start for clearing text
    ;select for filling text box
    
    ;held buttons
   ;lda w_controller
   ;bit #!controller_r
   ;beq +
   ;{
   ;    pha
   ;    
   ;    lda w_nmicounter
   ;    bit #$001f
   ;    bne .nope
   ;    lda w_scene_speech_possible
   ;    eor #$0001
   ;    sta w_scene_speech_possible
   ;    .nope
   ;    pla
   ;}
   ;+
   
    ;lda w_controller
    ;bit #!controller_r
    ;beq +
    ;{
    ;    pha
    ;    
    ;    jsr inv_add
    ;    
    ;    pla
    ;}
    ;+
    
    
    ;ONLY NEW BUTTONS
    lda w_controller_new_buttons                ;if b, clear indicator and action
    bit #!controller_b
    beq +
    {
        stz w_indicator_state
        stz w_cursor_action
    }
    +
    
    bit #!controller_y
    beq +
    {
        jsr msg_clear
        
        ldx #str_controls
        ldy #!msg_default_start_line
        jsr msg_display
    }
    +
    
    bit #!controller_l
    beq +
    {
        jsr msg_clear
        
        ldx #str_about
        ldy #!msg_default_start_line
        jsr msg_display
    }
    +
    
    bit #!controller_st
    beq +
    {
        ldx #str_full
        ldy #!msg_default_start_line
        jsr msg_display
    }
    +
    
    bit #!controller_l
    beq +
    {
        pha
        
        jsr msg_clear
        
        ldx #str_castle
        ldy #!msg_default_start_line
        jsr msg_display
        
        pla
    }
    +
    
    bit #!controller_x
    beq +
    {
        pha
        
        jsr msg_clear
        
        ldx w_scene_descript
        ldy #!msg_default_start_line
        jsr msg_display
        
        pla
    }
    +
    
    bit #!controller_sl
    beq +
    {
        jsr msg_clear
    }
    +
    
    rts
}

draw_sprite: {
    ;arguments:
    ;x = sprite x position
    ;y = sprite y position
    ;A = sprite tile
    
    stx d_0
    sty d_2
    sta d_4
    
    ldx w_oam_index
    
    sep #$20
    
    ;lda w_cursor_x
    lda d_0
    sta w_oam_lo_buffer,x       ;x pos
    
    ;lda w_cursor_y
    lda d_2
    sta w_oam_lo_buffer+1,x     ;y pos
    
    ;lda #$00
    lda d_4
    sta w_oam_lo_buffer+2,x     ;tile
    
    lda #$00
    sta w_oam_lo_buffer+3,x     ;properties
    
    inx
    inx
    inx
    inx
    
    stx w_oam_index
    
    rep #$20
    rts
}



show_exits: {
    ;used in routine: p_8 for exits index
    ;p_c = exits counter
    
    phb
    phx
    phy
    
    phk
    plb
    
    rep #$30
    
    ldx w_scene_exits
    
    lda.l (bank(scenedef)<<16)+0,x      ;number of exits
    and #$00ff
    beq .end
    sta p_c
    inx
    
    -
    lda.l (bank(scenedef)<<16)+0,x      ;ptr to scene
    cmp #$ffff                          ;check terminator
    beq .end
    
    lda.l (bank(scenedef)<<16)+2,x      ;x pos
    and #$00ff
    pha
    
    lda.l (bank(scenedef)<<16)+2,x      ;y pos
    and #$ff00
    xba
    tay
    
    stx p_8
    
    plx
    lda #$0007                          ;tile
    jsr draw_sprite
    
    ldx p_8
    
    txa
    clc
    adc #$0004
    tax
    
    dec p_c
    bne -
    
    ;bra -                               ;next exit object
    
    .end
    ply
    plx
    plb
    rts
}
