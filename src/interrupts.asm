
errhandle: {
    ;brk, cop vector point here
    jml errhandle
}


irq: {
    rep #$30
    phb
    pha
    phx
    phy
    
    jml .setbank
    .setbank:
    
    phk
    plb
    
    lda $4211               ;acknowledge interrupt
    
    lda w_irq_command
    beq +
    
    asl
    tax
    jsr (irq_commandlist,x) ;run interrupt command
    jsr irq_settarget       ;set next interrupt target based on command.
                            ;commands should return with w_irq_command 
                            ;set to the next irq command index
    +
    rep #$30
    ply
    plx
    pla
    plb
    rti
    
    .commandlist: {
        ;irq command pointer list
        dw $0000            ;0
        dw irq_start_text   ;1
        dw irq_end_text     ;2
    }
    
    .start_text: {
        sep #$20
        
        lda w_mainscreenlayers
        ora #%00000010
        sta w_mainscreenlayers
        sta $212c
        
        lda.b #!irq_command_end_text_box
        sta w_irq_command
        
        rep #$20
        
        rts
    }
    
    .end_text: {
        sep #$20
        
        lda w_mainscreenlayers
        and #%11111101
        sta w_mainscreenlayers
        sta $212c
        
        lda.b #!irq_command_start_text_box
        sta w_irq_command
        
        rep #$20
        
        rts
    }
    
    .enable: {
        ;notably does not cli
        
        sep #$20
        
        phk
        plb
        
        lda w_nmitimen
        ora #%00110000
        sta w_nmitimen
        sta $4200
        
        rep #$20
        rts
    }
    
    .disable: {
        ;notably does not sei
        
        sep #$20
        
        phk
        plb
        
        lda w_nmitimen
        and #%11001111
        sta w_nmitimen
        sta $4200
        
        rep #$20
        rts
    }
    
    .settarget: {
        ;sets h-dot (h) and scanline (v) targets for next interrupt
        ;based on w_irq_command
        ;it is expected that every irq will set the w_irq_command
        ;for the next irq that is desired
        
        phx
        
        lda w_irq_command
        asl
        tax
        
        lda irq_settarget_htable,x
        sta $4207
        
        lda irq_settarget_vtable,x
        sta $4209
        
        plx
        rts
        
        ..htable: {
            dw $0000    ;0 null command
            dw $00a0    ;1 start text
            dw $00a0    ;2 end text
        }
        
        ..vtable: {
            dw $0000    ;0 null command
            dw $0098    ;0 start text
            dw $00d8    ;0 end text
        }
    }


;===========================================================================================
;===================================                   =====================================
;===================================    N    M    I    =====================================
;===================================                   =====================================
;===========================================================================================


nmi: {
    rep #$30
    
    jml .setbank
    .setbank:
    
    phb
    pha
    phx
    phy
    
    phk
    plb
    
    sep #$10
    {
        ldx $4210
        ldx w_nmiflag
    }
    rep #$10
    beq .lag
    
    ;nmi stuf goez here
    
    jsr colorbufferupload
    jsr nmippuregisters
    jsl oam_uploadbuffer
    
    lda w_inv_uploadflag
    beq +
    jsr inv_display
    stz w_inv_uploadflag
    +
    
    lda w_msg_uploadflag
    beq +
    jsl msg_upload
    stz w_msg_uploadflag
    +
    
    jsr readcontroller
    
    stz w_nmiflag
    
    .return
    ply
    plx
    pla
    plb
    inc w_nmicounter
    rti
    
    .lag
    inc w_lagcounter
    bra .return
}


nmippuregisters: {
    sep #$20
    {
        lda w_nmitimen
        sta $4200
        
        lda w_screenbrightness      ;update inidisp
        sta $2100
        
        lda w_bg1xscroll
        sta $210d
        lda w_bg1xscroll+1
        sta $210d
        
        lda w_bg1yscroll
        sta $210e
        lda w_bg1yscroll+1
        sta $210e
        
        lda w_bg2xscroll
        sta $210f
        lda w_bg2xscroll+1
        sta $210f
        
        lda w_bg2yscroll
        sta $2110
        lda w_bg2yscroll+1
        sta $2110
        
        lda w_bg3xscroll
        sta $2111
        lda w_bg3xscroll+1
        sta $2111
        
        lda w_bg3yscroll
        sta $2112
        lda w_bg3yscroll+1
        sta $2112
        
        lda w_mainscreenlayers
        sta $212c
        
        lda w_subscreenlayers
        sta $212d
        
        lda w_colormathlayers
        sta $2131
        
        lda w_colormathlogic
        sta $2130
        
    }
    rep #$20
    
    rts
}


colorbufferupload: {
    ;inline all this and do not use the thing in dma.asm
    ;for fasterness
    
    rep #$20
    sep #$10                                ;width  register
    
    ldx #$00                                ;1      cgadd
    stx $2121
    
    ldx #$02                                ;1      transfur mode: write twice
    stx $4300
    
    ldx #$22                                ;1      register dest (cgram write)
    stx $4301
    
    lda.w #w_cgrambuffer                    ;2      source addr
    sta $4302
    
    ldx.b #((w_cgrambuffer&$ff0000)>>16)+0  ;1      source bank
    stx $4304
    
    lda.w #!k_cgrambuffersize               ;2      transfur size
    sta $4305
    
    ldx #$01                                ;1      enable transfur on dma channel 0
    stx $420b
    
    rep #$10
    
    rts
}


readcontroller: {
    php
    sep #$20
    lda w_nmitimen
    ora #$81
    ;lda #$81            ;enable controller read
    sta $4200
    waitforread:
    lda $4212
    bit #$01
    bne waitforread
    rep #$20
    
    lda w_controller
    sta w_controller_prev
    
    lda $4218           ;store to wram
    sta w_controller
    
    lda $421a
    sta w_controller2
    
    ;get new buttons
    
    lda w_controller
    eor w_controller_prev
    sta w_controller_new_buttons
    
    lda w_controller
    and w_controller_prev
    sta w_controller_held_buttons
    
    plp
    rts
}

;print pc, " wait for nmi"
waitfornmi: {
    php
    sep #$20
    lda #$01
    sta w_nmiflag
    
    ;lda #$05                   ;uncomment to show cpu, sm style
    ;sta $2100
    ;jsl showcpu
    
    rep #$20
    
    .waitloop: {
        lda w_nmiflag
    } : bne .waitloop
    plp
    rts
    
    .long: {
        jsr waitfornmi
        rtl
    }
}


screenon: {         ;turn screen brightness on and disable forced blank
    pha
    sep #$20
    lda w_screenbrightness
    and #$7f
    ora #$0f
    sta $2100
    sta w_screenbrightness
    rep #$20
    pla
    rts
    
    .long: {
        jsr screenon
        rtl
    }
}


screenoff: {        ;enable forced blank
    pha
    sep #$20
    lda w_screenbrightness
    ora #$80
    sta $2100
    sta w_screenbrightness
    rep #$20
    pla
    rts
    
    .long: {
        jsr screenoff
        rtl
    }
}


enablenmi: {
    sep #$20
    
    phk
    plb
    
    lda w_nmitimen
    ora #%10000000
    sta $4200
    sta w_nmitimen
    
    rep #$20
    rts
    
    .long: {
        jsr disablenmi
        rtl
    }
}


disablenmi: {
    sep #$20
    
    phk
    plb
    
    lda w_nmitimen
    and #%01111111
    sta $4200
    sta w_nmitimen
    
    rep #$20
    rts
    
    .long: {
        jsr enablenmi
        rtl
    }
}