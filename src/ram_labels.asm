;===========================================================================================
;===========================================================================================
;======================================= RAM  LABELS =======================================
;===========================================================================================
;===========================================================================================


;the conventions is that top level ram labels are one letter

;p = pseudoregisters
;d = direct page
;w = work ram
;l = level data

org $00

p: {
    ;pseudoregisters
    
    .0   : skip 1
    .1   : skip 1
    .2   : skip 1
    .3   : skip 1
    .4   : skip 1
    .5   : skip 1
    .6   : skip 1
    .7   : skip 1
    .8   : skip 1
    .9   : skip 1
    .a   : skip 1
    .b   : skip 1
    .c   : skip 1
    .d   : skip 1   ;
    .e   : skip 1
    .f   : skip 1   ;
    .10  : skip 1
    .11  : skip 1   ;
    .12  : skip 1
}

;======================================= direct page =======================================

d: {
    org $20
    
    .0  :   skip 2
    .2  :   skip 2
    .4  :   skip 2
    .6  :   skip 2
}



;========================================= work ram ========================================
org $7e0100
w: {
    print "work ram start: ", pc
    .nmicounter             : skip 2
    .nmiflag                : skip 2
    .lagcounter             : skip 2
    
    .gameplayfadeoutstate   : skip 2
    
    ;ppu register buffers
    .screenbrightness       : skip 2
    .bg1xscroll             : skip 2
    .bg1yscroll             : skip 2
    
    .bg2xscroll             : skip 2
    .bg2yscroll             : skip 2
    
    .bg3xscroll             : skip 2
    .bg3yscroll             : skip 2
    
    .subscreenlayers        : skip 1
    .mainscreenlayers       : skip 1
    .colormathlayers        : skip 1
    .colormathlogic         : skip 1
    
    ;dma arguments
    .dmabaseaddr            : skip 2
    .dmasrcptr              : skip 2
    .dmasrcbank             : skip 2
    .dmasize                : skip 2
    
    .controller             : skip 2
    .controller_prev        : skip 2
    .controller_new_buttons : skip 2
    .controller_held_buttons: skip 2
    
    .controller2            : skip 2
    
    .programstate           : skip 2
    
    .prestate               : skip 2        ;not sure if using this
    .fadetimer              : skip 2
    .fadebitmask            : skip 2
    .fadenextstate          : skip 2        ;deprecated
    
    .testsceneindex         : skip 2
    
    .nmitimen               : skip 2
    
    .irq: {
        ..command           : skip 2
    }
    
    .layerblendmode         : skip 2
    
    .random1                : skip 2
    .random2                : skip 2
    .randomcounter          : skip 2
    
    .scene: {
        ..ptr               : skip 2        ;location of scenedef in scenedef.asm
        ..objlist           : skip 2
        ..exits             : skip 2        ;
        ..hdmalistptr       : skip 2
        ..descript          : skip 2        ;overall description of scene
        ..speech            : skip 2        ;string for use when speaking to something
        ..speech_possible   : skip 2        ;zero/nonzero bool; whether the above can be displayed
        ..show_descript     : skip 2
    }
    
    .cursor: {
        ..x                 : skip 2
        ..y                 : skip 2
        ..state             : skip 2        ;where the cursor is 0 = playfield, else: menu option
        ..action            : skip 2        ;queued action for 
        ..repress_counter   : skip 2
    }
    
    .indicator: {
        ..x                 : skip 2
        ..y                 : skip 2
        ..state             : skip 2
        ..queued_action     : skip 2
        ..tile              : skip 2
    }
    
    .choice: {
        !choice_array_size  =   $0004
        ..possible_answers  : skip !choice_array_size*2
        ..amount            : skip 2        ;how many there are
        ..result            : skip 2        ;the answer
        ..str_index_backup  : skip 2        ;from y
        ..str_base_backup   : skip 2        ;from p_0 : both from lda [p_0],y
        ..index             : skip 2        ;which choice is selected now
    }
    
    
    .inv_buffer:             : skip 16      ;text char string
    .inv_index:              : skip 2       ;use for vram address LUT in vram routine
    .inv_uploadflag:         : skip 2       ;use for vram address LUT in vram routine
    
    .inv_ptrs:
    .inv_item0_ptr           : skip 2
    .inv_item1_ptr           : skip 2
    
    .inv_flags               : skip 8       ;idk lol
    
    
    .obj: {
        print "obj start: ", pc
        ..id                :   skip 2*!obj_count+2
        ..xsize             :   skip 2*!obj_count+2
        ..ysize             :   skip 2*!obj_count+2
        ..init              :   skip 2*!obj_count+2
        ..main              :   skip 2*!obj_count+2
        ..touch             :   skip 2*!obj_count+2
        ..tile              :   skip 2*!obj_count+2
        ..draw              :   skip 2*!obj_count+2
        ..collisionmap      :   skip 2*!obj_count+2
        
        ..x                 :   skip 2*!obj_count+2
        ..y                 :   skip 2*!obj_count+2
        ..var1              :   skip 2*!obj_count+2
        ..var2              :   skip 2*!obj_count+2
        ..var3              :   skip 2*!obj_count+2
        
        ..screenupdates     :   skip 2  ;the first four bits control screen updates in vblank
        ..drawindex         :   skip 2  ;
        ..index             :   skip 2  ;
        ..tileindex         :   skip 2  ;
        print "obj end:   ", pc
    }
    
    .oam: {
        print "oam buffer: ", pc
        ..index         : skip 2
        ..lo_buffer     : skip 512      ;lo_buffer and hi_buffer get uploaded
        ..hi_buffer     : skip 32       ;
        ..hi_bytebuffer : skip 128      ;use these bytes to construct the real table
        ;if oam overflows it will clobber the next thing
    }
    
    .hdma: {                           ;w_hdma
        ;object independent
        ..channels  : skip 2
        ..enable    : skip 2

        ;object arrays
        !k_hdma_objects_count   =   $0007
        ..id        :   skip 2*!k_hdma_objects_count+2
        ..init      :   skip 2*!k_hdma_objects_count+2
        ..routine   :   skip 2*!k_hdma_objects_count+2
        ..timer     :   skip 2*!k_hdma_objects_count+2
        ..table     :   skip 2*!k_hdma_objects_count+2
        ..params    :   skip 2*!k_hdma_objects_count+2  ;for $4300 and $4301 write at once
        ..var       :   skip 2*!k_hdma_objects_count+2
        ..bank      :   skip 2*!k_hdma_objects_count+2  ;low byte = direct bank, high byte = indirect bank
    }
    
    .msg: {
        ..start         : skip 2
        ..uploadflag    : skip 2
        ..size          : skip 2
        ..waitflag      : skip 4
    }
    
    .msgbuffer  : skip $800
    
    .savedata: {
        ..room              :   skip 2
    }
    
    print "work ram end:   ", pc
    
    org $7e2000
    .indirecthdmatable      :   skip $1e0       ;there is some padding here that can maybe be trimmed
    .indirecthdmatable2     :   skip $1e0
    
    org $7e5000
    .cgrambuffer            :   skip !k_cgrambuffersize
    
    
}

org $7f0000


;decompressionbuffer overlaps level data:
;decompress graphics here, upload to vram, then decompress level data here


l: {
    .decompressionbuffer    :   skip $8000
    .modulespace            :   skip $8000
}

;save ram
org $306000         ;$306000-$306800
s: {
    .string         :   skip 10 ;datasize(checksram_string)
    .roomptr        :   skip 2
    .playerhp       :   skip 2
    
}