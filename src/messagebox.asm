msg: {
    .display: {
        ;x = message pointer
        ;y = starting line
        
        ;used in routine
        ;p_0 = long pointer to string
        
        stx p_0
        
        lda #bank(str)
        sta p_2
        
        tya
        asl
        asl
        asl
        asl
        asl
        asl
        sta w_msg_start
        tax                     ;x = starting index in tilemap (line * 32)*2 again for tilemap (2 bytes per tile)
        ldy #$0000              ;y = starting index in source text
        
        ..loop:
        lda [p_0],y
        and #$00ff
        beq ..done
        
        cmp #$0020                      ;characters < $20 are control characters
        bpl ..notcontrol
        jsr msg_handlecontrolchars
        bra ..control
        ..notcontrol:
        
        sec
        sbc #$0020                      ;align ascii with tiles
        ora #$2100                      ;add priority bit
        sta.l w_msgbuffer,x             ;write to ram. possibly hirom area so needs this
        
        
        {   ;use this if you want to type out one character per frame
            phy
            phx
            
            lda #$0001
            sta w_msg_uploadflag
            txa
            inc
            inc
            sta w_msg_size
            
            lda w_msg_waitflag
            bne ..nowait
            
            ;lda w_hdma_enable
            ;beq +
            ;jsl hdma_top
            ;+
            
            jsl waitfornmi_long     ;text speed. one per frame
            ;jsl waitfornmi_long
            ..nowait
            
            
            plx
            ply
        }
        
        inx
        inx
        ..control:
        iny     ;if it was a control character, inc source index but not destination index
        bra ..loop
        
        
        ..done:
        
        lda #$0001
        sta w_msg_uploadflag     
        
        ;tya
        ;asl
        ;sta w_msg_size
        
        lda #$0800              ;hopefully doesn't matter in this game
        sta w_msg_size
        
        rts
    }
    
    ;=========================================== scripting system ==========================
    
    .handlecontrolchars: {
        ;low byte of A = ascii character
        ;   (control characters are under $20)
        ;x = tilemap index
        ;y = source text index
        
        ;used in routine:
        ;p_6 for backing up x
        
        pha
        
        stx p_6
        
        asl
        tax
        
        jsr (msg_controlchar_list,x)
        
        ldx p_6
        
        pla
        rts
    }
    
    .controlchar_list:
        dw $0000                    ;null (0 is end command, we do not reach here)
        dw msg_newline              ;1
        dw msg_waitforscroll        ;2
        dw msg_resetscrolls         ;3
        dw msg_waitforcontroller    ;4
        dw msg_clearcursoraction    ;5
        dw msg_changescene          ;6
        dw msg_choice               ;7
        dw msg_jump                 ;8
        dw msg_add_item             ;9
        dw msg_set_event            ;a
        dw msg_check_event          ;b
        
    .check_event: {
        ;x   = command index*2
        ;y   = source text index
        ;a   = command index
        ;p_8 = tilemap index (for x when we leave)
        ;d_2 = scratch
        
        phx
        phy
        
        iny
        lda [p_0],y
        ;A low  = scene index
        ;A high = event bit index
        
        pha
        and #$00ff
        tax         ;x = scene index
        
        pla
        sta d_2
        
        lda w_scene_event_array,x
        bit d_2
        
        ;then do something
        
        ply
        plx
        
        iny
        iny
        
        rts
    }
        
        
    .set_event: {
        ;x   = command index*2
        ;y   = source text index
        ;a   = command index
        ;p_8 = tilemap index (for x when we leave)
        
        phx
        phy
        
        iny
        lda [p_0],y
        and #$0007
        
        jsr set_event
        
        ply
        plx
        
        iny
        
        rts
    }
        
    
    .add_item: {
        ;x   = command index*2
        ;y   = source text index
        ;a   = command index
        ;p_8 = tilemap index (for x when we leave)
        phx
        phy
        
        iny         ;go past opcode
        lda [p_0],y ;
        
        tax         ;pointer to item
        ldy #$0000
        jsr inv_add
        
        
        ply
        plx
        
        iny
        iny
        
        rts
    }
    
    
    .jump: {
        ;x   = command index*2
        ;y   = source text index
        ;a   = command index
        ;p_8 = tilemap index (for x when we leave)
        
        iny         ;go past opcode
        lda [p_0],y ;pointer to the pointer
        
        sta p_0     ;move interpreter to here
        ldy #$ffff  ;and index is -1
        
        rts
    }
    
    .choice: {
        ;x   = command index*2
        ;y   = source text index
        ;a   = command index
        ;p_8 = tilemap index (for x when we leave)
        phx
        
        iny                 ;go past opcode
        lda [p_0],y         ;the number of possible answers
        and #$00ff
        tax                 ;x = number of possible answers (choices)
        ;iny                 ;now points at first result pointer
        
        lda p_0
        sta w_choice_str_base_backup
        sty w_choice_str_index_backup
        stx w_choice_amount
        stz w_choice_index
        
        jsr cursor_choice
        
        plx
        rts
    }
    
    .changescene: {
        ;x   = command index*2
        ;y   = source text index
        ;a   = command index
        ;p_8 = tilemap index (for x when we leave)
        phy
        phx
        pha
        pei (p_6)
        
        iny
        lda [p_0],y
        jsr load_scene
        
        jsr waitfornmi
        
        iny
        
        pla
        sta p_6
        pla
        plx
        ply
        
        ply
        plx
        pla
        rts
    }
    
    
    .clearcursoraction: {
        stz w_cursor_action
        stz w_cursor_state
        stz w_indicator_state
        
        rts
    }
    
    .resetscrolls: {
        phx
        phy
        pha
        
        jsr msg_clear
        
        lda #!bg2_default_yscroll   ;start back at top
        sta w_bg2yscroll            ;kinda doesn't work
        
        stz p_6
        
        pla
        ply
        plx
        rts
    }
    
    .waitforscroll: {
        ;x   = command index*2
        ;y   = source text index
        ;a   = command index
        ;p_8 = tilemap index (for x when we leave)
        
        ;this is way easier than state machines in state machines
        ;can only really do this in a game like this
        
        ;there's a bug where oam index doesn't actually get cleared somehow
        ;even though it gets reset at ..loop
        ;but every box in a scrolling text adds anotehr arrow sprite
        ;in bottom right
        ;probably fix that someday
        
        phy
        
        ldx #$0010
        -
        jsr waitfornmi          ;wait 16 frames
        dex
        bpl -
        
        lda #$0000              ;rightward arrow
        ldx #$00f0              ;x
        ldy #$00d0              ;y
        jsr draw_sprite         ;draw indicator for more text
        
        jsr msg_waitforcontroller
        
        ldx #$0000
        
        -
        jsr waitfornmi
        lda w_bg2yscroll        ;scroll box up
        inc
        sta w_bg2yscroll
        inx
        cpx #$0048
        bmi -
        
        ;jsr msg_waitforcontroller
        ;jsr msg_newline
        
        lda #!bg2_default_yscroll+8   ;start back at top
        sta w_bg2yscroll            ;kinda doesn't work
        stz p_6
        
        jsr msg_clear
        jsr msg_newline
        
        ;lda p_6
        ;sta p_8
        
        jsr waitfornmi
        
        ply
        rts
    }
    
    
    
    .waitforcontroller: {
        -
        jsr waitfornmi
        lda w_controller        ;wait for button press
        beq -
        
        rts
    }
    
    
    
    
    .newline: {
        ;x   = command index*2
        ;y   = source text index
        ;a   = command index
        ;p_6 = tilemap index (for x when we leave)
        
        lda p_6
        
        clc
        adc #$0040      ;add $20*2 (two bytes of tilemap) to go down a line
        and #$ffc0      ;remove bits lower than $40 to align to left
        
        sta p_6
        
        rts
    }
    
    .clear: {
        phb
        
        phk
        plb
        
        lda #$0001
        sta w_msg_waitflag
        
        lda #$0100
        jsr msg_fill
        
        lda #$0001
        sta w_msg_uploadflag     
        
        lda #$0800
        sta w_msg_size
        
        stz w_msg_start
        
        stz w_msg_waitflag
        
        jsr waitfornmi
        
        plb
        rts
    }
    
    
    .fill: {
        ;A = word for filling array
        
        phb
        phx
        
        pea.w (bank(w_msgbuffer))<<8     ;db = message buffer bank (7e)
        plb
        plb
        
        ldx #$0800
        
        -
        sta.w w_msgbuffer,x
        dex
        dex
        bpl -
        
        plx
        plb
        rts
   }

    
    
    .upload: {
        ;needs adapting
        
        lda #(!bg2tilemap)+1
        sta w_dmabaseaddr
        
        lda.w #w_msgbuffer
        sta w_dmasrcptr
        
        lda.w #(($ff0000&w_msgbuffer)>>16)+0        ;whyyyyyylooooooool
        sta w_dmasrcbank
        
        lda w_msg_size
        sta w_dmasize
        
        jsl dma_vramtransfur
        
        rtl
    }
