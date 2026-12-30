;used to be at the end of main.asm until it became too large


;===========================================================================================
;========================= B E G I N   S C E N E   T R A N S I T I O N =====================
;===========================================================================================
;populate scene area of memory
;typically call this then immediately call load_scene

;there are three types of scenes:
;
;=gameplay scenes, also called rooms
;
;=two types of dialog/text scenes:
; -intro scenes
; -nongameplay scenes, which are called from gameplay rooms and return to gameplay rooms
    ;such as through the dialogtrigger object
    

;scenetransition: {
;    ;arguments:
;    ;x = scene pointer to scene header in scenedef bank
;    
;    phk
;    plb
;    
;    stx w_scene_ptr                         ;save this first
;    
;    phb
;    
;    pea.w bank(scenedef)<<8                 ;db = scene def bank
;    plb
;    plb
;    
;    lda $0000,x
;    sta.l w_scene_definitionptr
;    
;    lda $0002,x
;    sta.l w_scene_palptr
;    
;    lda $0004,x
;    sta.l w_scene_gfxptr
;    
;    lda $0006,x
;    sta.l w_scene_mapptr
;    
;    plb
;    rts
;    
;    .long: {
;        jsr scenetransition
;        rtl
;    }
;}



;===========================================================================================
;==================== routines for turning layers on and off ===============================
;===========================================================================================

spritesoff: {
    sep #$20
    
    lda w_mainscreenlayers
    and #%11101111
    sta w_mainscreenlayers
    
    rep #$20
    rts
}


layer3on: {
    sep #$20
    lda w_mainscreenlayers
    ora #%00000100
    sta w_mainscreenlayers
    rep #$20
    
    rts
    
    .long: {
        jsr layer3on
        rtl
    }
}


layer3off: {
    sep #$20
    lda w_mainscreenlayers
    and #%11111011
    sta w_mainscreenlayers
    rep #$20
    
    rts
    
    .long: {
        jsr layer3off
        rtl
    }
}

;===========================================================================================
;              common calls for loading gameplay, nongameplay, and intro scenes
;===========================================================================================


;===========================================================================================
;============================= fade in and out routines ====================================
;===========================================================================================


fadeout: {
    ;screen must be ON when this is called
    jsr enablenmi
    jsr screenon        ;in fact just do this to be sure
    
    -
    
    jsr handlevfxduringfade
    
    jsr waitfornmi
    
    lda w_nmicounter
    bit w_fadebitmask
    bne -
    
    lda w_screenbrightness
    dec
    sta w_screenbrightness
    bne -
    
    jsr screenoff
    rts
    
    .long: {
        jsr fadeout
        rtl
    }
}


fadein: {
    jsr enablenmi
    stz w_screenbrightness
    
    -
    
    jsr handlevfxduringfade
    
    jsr waitfornmi
    
    lda w_nmicounter
    bit w_fadebitmask
    bne -
    
    lda w_screenbrightness
    inc
    sta w_screenbrightness
    cmp #$000f
    bne -
    
    ;returns with screen brightness = $0f
    jsr screenon
    rts
    
    .long: {
        jsr fadein
        rtl
    }
}

handlevfxduringfade: {
    ;handle visual effects during fade in or out
    ;lda w_hdma_enable
    ;beq +
    ;jsl hdma_top
    +
    
    ;lda w_glow_enable
    ;beq +
    ;jsl glow_top
    ;+
    
    ;jsr layerblending
    
    ;rts
}

;checksram: {
;    phb
;    phx
;    
;    pea bank(s)<<8
;    plb
;    plb
;    
;    ldx #datasize(checksram_string)-2
;    -
;    lda s_string,x
;    cmp.l checksram_string,x
;    bne .init
;    dex
;    dex
;    bpl -
;    
;    plx
;    plb
;    rtl
;    
;    .init:
;    
;    ldx #!sram_size                     ;clear, then
;    -
;    stz s,x
;    dex
;    dex
;    bpl -
;    
;    ldx #datasize(checksram_string)-2   ;write string
;    -
;    lda.l checksram_string,x
;    sta s_string,x
;    dex
;    dex
;    bpl -
;    
;    plx
;    plb
;    rtl
;    
;    .string: {
;        db "robot past"     ;length = $0a
;    }
;    .dummylabel
;}