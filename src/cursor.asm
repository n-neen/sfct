;===========================================================================================
;======================================= CURSOR ============================================
;===========================================================================================

;the cursor is so integral to the gameplay that it essentially IS all of gameplay aside
;from the actions it causes to happen
;but it's the only way the player can affect the game state

;consider moving this to cursor.asm
;also then consider if any of these routines are more general or are they actually only
;related to cursor


cursor:
    .top: {
        ;main cursor handler
        
        ;=================================== cursor action =============================================
        ;switch case below only runs when we have queued an action from previous frame's
        ;state handler
        
        lda w_cursor_repress_counter                ;if timer is over, can process another press,
        beq +
        dec
        sta w_cursor_repress_counter
        bra .nope
        
        +
        lda w_controller_new_buttons                ;and if timer is over and button contains 'a', then run action,
        bit #!controller_a
        beq .nope
        
        lda w_cursor_state                          ;AND if cursor state is on playfield,
        bne .nope
        
        {
            lda w_cursor_action
            asl
            tax
            jsr (cursor_actions,x)                  ;run cursor action that was queued by previous cursor state and button press
        }
        .nope
        
        ;====================================== cursor states ==========================================
        ;menu or playfield interactions, moving the cursor from thing to thing
        ;take button presses and queue action for next frame
        
        lda w_cursor_state
        asl
        tax
        jsr (cursor_states,x)               ;menu vs playfield distinction
        
        jsr cursor_draw
        
        lda w_indicator_state
        beq +
        {
            ldx w_indicator_x               ;draw indicator
            ldy w_indicator_y
            lda #$0005
            jsr draw_sprite
        }
        +
        
        rts
    }
    
    .choice: {
        ;runs from within messagebox command routine
        ;y = index into string access with [p_0],y
        ;x = number of choices
        
        ;lda p_0
        ;sta w_choice_str_base_backup
        ;sty w_choice_str_index_backup
        ;stx w_choice_amount
        ;stz w_choice_index
        ;now doing this in msg_handlecontrolchars_choice
        
        ..loop:
        
        ;subgameplay loop
        
        stz w_oam_index
        
        lda w_controller
        bit #!controller_a
        beq +
        {
            lda w_choice_index
            sta w_choice_result
            bra ..return
        }
        +
        
        ;prevent repeat presses
        lda.l w_nmicounter
        bit #$000f
        bne ..skipframe
        
        ;check controller input
        lda.l w_controller
        bit #!controller_up
        beq +
        {
            dec w_choice_index
        }
        +
        
        bit #!controller_dn
        beq +
        {
            inc w_choice_index
        }
        +
        
        ;clamp to valid entries
        {
            lda w_choice_index
            bmi ..underflow
            
            cmp w_choice_amount
            bpl ..overflow
            
            ;if neither, exit
            bra +
            
            ..underflow:
            stz w_choice_index
            bra +
            
            ..overflow:
            lda w_choice_amount
            sta w_choice_index
            
            +
        }
        
        ;..skipframe:
        
        lda.l w_choice_index
        asl
        tax
        lda.l cursor_choice_y_list,x
        
        tay
        ldx #!cursor_choice_x_pos
        lda #$0000
        jsr draw_sprite
        
        jsl oam_cleanbuffer
        ..skipframe:
        jsr waitfornmi
        bra ..loop
        
        rts
        
        ..return:
        ; w_choice_str_base_backup
        ; w_choice_str_index_backup
        ; w_choice_amount
        ; w_choice_index
        
        ;A = result
        
        ;fix all this shit we surely clobbered
        
        lda w_choice_str_base_backup
        sta p_0
        lda #bank(str)
        sta p_2
        
        ldy w_choice_str_index_backup
        
        iny         ;now pointed at first result
        
        ;y = pointed at first result
        
        lda w_choice_result
        asl
        sta d_6
        tya
        clc
        adc d_6
        tay         ;y = y + result*2
                    ;now pointing at the result we picked
        
        
        lda [p_0],y ;pointer to the result
        
        sta p_0     ;move interpreter to here
        ldy #$0000  ;and index is 0
        
        ;jsr msg_clear   ;complete and total abuse of single bank program
        dey
        jsr msg_waitforscroll
        jsr waitfornmi
        
        rts
    }
    
    .choice_y_list: {
        dw $00a0-8        ;0
        dw $00b0-8        ;1
        dw $00c0-8        ;2
        dw $00d0-8        ;3
    }
    
    .draw: {
        ldx w_cursor_x                      ;draw cursor
        ldy w_cursor_y
        lda #$0000
        jsr draw_sprite
        
        rts
    }
    
    .update_indicator: {
        ;================================= update indicator ================================
        
        lda w_indicator_state
        asl
        tay
            
        sep #$20
        {
            lda cursor_indicator_positions,y
            sta w_indicator_x
            lda cursor_indicator_positions+1,y
            sta w_indicator_y
        }
        rep #$20
        
        rts
    }
    
    .check_for_exit_collision: {
        ;uses:
        ;p_0 through p_a for math
        ;p_c = counter
        
        ;returns:
        ;Y = scene ptr
        
        ldx w_scene_exits
        
        lda.l (bank(scenedef)<<16)+0,x
        and #$00ff
        beq ..leave                         ;...just in case
        sta p_e                             ;p_c = counter
        inx
        
        ..loop:
        
        lda.l (bank(scenedef)<<16)+0,x      ;y = scene target
        tay
        
        lda.l (bank(scenedef)<<16)+2,x      ;coordinates
        pha
        and #$00ff
        sta p_0                 ;p_0 = x coord
        pla
        and #$ff00
        xba
        sta p_2                 ;p_2 = y coord
        
        lda p_0                 ;object x - x radius = left bound
        sec
        sbc #!exit_object_radius
        sta p_4
        
        lda p_0                 ;object x + obj x size = right bound
        clc
        adc #!exit_object_radius
        sta p_6
        
        lda p_2                 ;object y + obj y size = bottom bound
        clc
        adc #!exit_object_radius
        sta p_8
        
        lda p_2                 ;object y - obj y size = top bound
        sec
        sbc #!exit_object_radius
        sta p_a
        
        ;do checks
        
        lda w_cursor_x
        cmp p_4
        bmi ..fail
        
        lda w_cursor_x
        cmp p_6
        bpl ..fail
        
        lda w_cursor_y
        cmp p_8
        bpl ..fail
        
        lda w_cursor_y
        cmp p_a
        bmi ..fail
        
        bra ..hit
        
        ..fail:
        inx
        inx
        inx
        inx
        dec p_e
        bne ..loop
        
        ..leave:
        clc
        rts
        
        ..hit:
        
        tya             ;Y - scene ptr
        jsr load_scene  ;go to that scene
        stx w_oam_index
        jsl oam_cleanbuffer
        jsr show_exits
        jsr cursor_draw
        jsr waitfornmi
        
        sec
        rts
    }
    
    ;;==================================== CURSOR ACTIONS ====================================
    
    
    ;lookup tables for routines
    ;index routines are for moving around
    ;action routines are for what happens when you press "A"
    
    .actions:
        dw cursor_action_playfield   ;0: playfield
        dw cursor_action_look        ;1: look
        dw cursor_action_move        ;2: move (same as with no action queued: default action)
        dw cursor_action_open        ;3: open
        dw cursor_action_take        ;4: take
        dw cursor_action_give        ;5: give  
        dw cursor_action_speak       ;6: speak  
    
    .states:
        dw cursor_move_playfield        ;0: playfield
        dw cursor_move_menu             ;1: look
        dw cursor_move_menu             ;2: move
        dw cursor_move_menu             ;3: open
        dw cursor_move_menu             ;4: take
        dw cursor_move_menu             ;5: give  
        dw cursor_move_menu             ;6: speak  
    
    ;==================================== cursor action routines ===================================
    
    .action_playfield: {
        ;================================ action_playfield
        
        ;if A pressed on playfield (how we got here),
        ;check for interactible objects or exits at cursor location
        
        jsr cursor_check_for_exit_collision
        bcc +
        ldx #str_move                ;string script to display before moving
        bra cursor_action_common
        +
        rts
        ;ldx #str_look               ;if no exit hit, do this (disp str_look for now)
        bra cursor_action_common
    }
    
    .action_look: {
        ;we get here when "look" is used on a place in the scene
        ;where an exit object does not exist
        ldx w_scene_descript
        
        bra cursor_action_common
    }
    
    .action_move: {
        ;ldx #str_open
        
        ;anything else that can go here?
        
        bra cursor_action_playfield
    }
    
    .action_open: {
        ldx #str_open
        
        bra cursor_action_common
    }
    
    .action_take: {
        ldy #$0000
        ldx #inv_viscera
        jsr inv_add
        
        ldx #str_take
        
        bra cursor_action_common
    }
    
    .action_give: {
        ldx #str_give
        
        bra cursor_action_common
    }
    
    .action_speak: {
        lda w_scene_speech_possible
        bne +
        ldx #str_speak_failure          ;if 0, speech not possible
        bra ++
        +
        ldx w_scene_speech              ;else, speech is possible
        ++
        ;bra cursor_action_common
    }
    
    .action_common: {
        phx
        jsr msg_clear
        plx
        
        ;x = str ptr here, very important to not lose it
        ;waitfornmi won't clobber it, and nmi handler won't
        ;i guess i'm nut demonstrating anxiety here with this phx/plx
        ;it makes me feel better, anyway
        
        ldy #!msg_default_start_line
        jsr msg_display
        
        
        rts
    }
    
    
    .move_playfield: {
        ;================================= move_playfield ==================================
        ;move the cursor when it is on the playfield
        
        
        lda w_cursor_x                  ;snap to menu if outside playfield bounds
        cmp #$0080
        bpl ..put_on_menu
        
        lda w_cursor_y
        cmp #$0080
        bpl ..put_on_menu
        
        lda w_controller
        
        bit #!controller_rt
        beq +
        {
            inc w_cursor_x
        }
        +
        
        bit #!controller_lf
        beq +
        {
            dec w_cursor_x
        }
        +
        
        bit #!controller_up
        beq +
        {
            dec w_cursor_y
        }
        +
        
        bit #!controller_dn
        beq +
        {
            inc w_cursor_y
        }
        +
        
        lda w_cursor_x                  ;bounds
        bmi ..offscreen_x
        
        lda w_cursor_y
        bmi ..offscreen_y
        
        rts
        
        
        ..offscreen_x:
        stz w_cursor_x
        rts
        
        ..offscreen_y:
        stz w_cursor_y
        rts
        
        ..put_on_menu:
        lda #!cursor_index_look
        sta w_cursor_state
        rts
    }
    
    
    .move_menu: {
        ;=================================== move_menu =====================================
        
        lda w_controller_new_buttons
        bit #!controller_a
        beq +
        {
            pha
        
            lda w_cursor_state
            sta w_indicator_state
            sta w_cursor_action
            
            lda #$0020
            sta w_cursor_repress_counter
            
            jsr cursor_update_indicator
            
            pla
        }
        +
        
        lda w_nmicounter
        bit #$000f
        bne .end
        
        lda w_controller
        
        bit #!controller_lf
        beq +
        {
            stz w_cursor_state
        }
        +
        
        bit #!controller_up
        beq +
        {
            dec w_cursor_state
        }
        +
        
        bit #!controller_dn
        beq +
        {
            inc w_cursor_state
        }
        +
        
        ;if cursor goes above or below max,
        ;place on playfield (index 0)
        
        lda w_cursor_state
        bmi ..placeonplayfield
        
        cmp #!cursor_max_index
        bpl ..stop
        
        bra +
        
        ..placeonplayfield:
        stz w_cursor_state
        rts
        
        ..stop:
        lda #!cursor_max_index-1
        sta w_cursor_state
        
        ;if not, pick cursor positions based on index
        
        +
        lda w_cursor_state
        asl
        tay
        
        sep #$20
        {
            lda cursor_positions,y
            sta w_cursor_x              ;x pos
            
            lda cursor_positions+1,y
            sta w_cursor_y              ;y pos
        }
        rep #$20
        
        
        .end:
        rts
    }
    
    .positions: {
        ;!cursor_index_playfield     =       $0000
        ;!cursor_index_look          =       $0001
        ;!cursor_index_move          =       $0002
        ;!cursor_index_close         =       $0003
        ;!cursor_index_take          =       $0004
        ;!cursor_index_leave         =       $0005
        ;!cursor_index_speak         =       $0006
        
                   ;xx,  yy
        ..0:    db $40, $40     ;on playfield, default position right after moving from menu to playfield
        ..1:    db 149, 24      ;look
        ..2:    db 149, 40      ;move
        ..3:    db 149, 56      ;open
        ..4:    db 149, 72      ;take
        ..5:    db 149, 88      ;give
        ..6:    db 149, 104     ;speak
        ..7:    db 149, 104     ;gone off bottom of list, only happens for one frame :]
        
        
    }
    
    .indicator_positions: {
                   ;xx,  yy
        ..0:    db $e0, $e0     ;on playfield, default position right after moving from menu to playfield
        ..1:    db 208, 25      ;look
        ..2:    db 208, 41      ;move
        ..3:    db 208, 57      ;open
        ..4:    db 208, 73      ;take
        ..5:    db 208, 89      ;give
        ..6:    db 208, 105     ;speak
        ..7:    db 208, 104     ;gone off bottom of list, only happens for one frame :]
    }
}

