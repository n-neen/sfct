hirom

optimize dp always
optimize address mirrors

incsrc "./src/defines.asm"
incsrc "./src/ram_labels.asm"
incsrc "./src/macros.asm"

;===========================================================================================
;===================================               =========================================
;===================================   B A N K S   =========================================
;===================================               =========================================
;===========================================================================================



;================================= code bank =======================================

;indented incsrcs are ones which the label from the main module file carries into the
;files whose incs are indented. the top file is for the system routines, and the
;subsequent files are objects in the system.

;so currently this is for the fae, shot, and color cycling systems
;notably, the tile object system does not do this

org $80c000                             ;main system section
    incsrc "./src/boot.asm"
    incsrc "./src/main.asm"
    incsrc "./src/common.asm"
    incsrc "./src/interrupts.asm"
    incsrc "./src/loading.asm"
    incsrc "./src/dma.asm"
    incsrc "./src/oam.asm"
    incsrc "./src/random.asm"
    incsrc "./src/lz4.asm"
    incsrc "./src/gameplay.asm"
    incsrc "./src/cursor.asm"
    incsrc "./src/messagebox.asm"
    incsrc "./src/inventory.asm"
print "end: ", pc, " code section"

        
    ;incsrc "./src/hdma/hdma.asm"
        ;incsrc "./src/hdma/sinewave_indirect.asm"
        ;incsrc "./src/hdma/glitch_bands_indirect.asm"
        ;incsrc "./src/hdma/testobject_inidisp.asm"
        ;incsrc "./src/hdma/testobject_coldata.asm"
        ;incsrc "./src/hdma/screensplit.asm"
        ;incsrc "./src/hdma/sinewave_interleaved_indirect.asm"
        ;incsrc "./src/hdma/interleaved_direct.asm"
;print "end: ", pc, " hdma section"
    
;================================= data bank =======================================
    
org $c00000
    incsrc "./data/scenedef.asm"
    incsrc "./data/objlist.asm"
    incsrc "./data/strings.asm"
    incsrc "./data/c0.asm"
    
print "end: ", pc, " data section"
    
org $c0ffff
    db $00

;===========================================================================================
;==================================               ==========================================
;==================================  H E A D E R  ==========================================
;==================================               ==========================================
;===========================================================================================


org $c0ffc0                             ;game header
    db "surfactant           "          ;cartridge name
    db $31                              ;fastrom, hirom
    db $02                              ;rom + ram + sram
    db $06                              ;rom size = 64k
    db $01                              ;sram size = 2kb
    db $00                              ;country code
    db $ff                              ;developer code
    db $00                              ;rom version
    dw $FFFF                            ;checksum complement
    dw $FFFF                            ;checksum
    
    ;interrupt vectors
    
    ;native mode
    dw errhandle, errhandle, errhandle, errhandle, errhandle, nmi, errhandle, irq
    
    ;emulation mode
    dw errhandle, errhandle, errhandle, errhandle, errhandle, errhandle, boot, errhandle