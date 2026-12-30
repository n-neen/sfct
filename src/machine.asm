i: {
    .main: {
        rep #$30
        
        phb
        
        pei (v_bank-1)            ;db = virtual machine bank
        plb
        plb
        
        .loop:
        rep #$20
        lda.l v_programcounter  ;could be in a hirom bank
        tay
        
        sep #$20
        lda $0000,y
        
        asl
        tax
        
        lda.l v_bank
                                ;when instruction runs:
        jsr (i_list,x)          ;x = instruction index
                                ;y = instruction ptr (program counter)
                                ;a = instruction bank (program bank)
                                ;db = pb
        ;instruction returns carry for:
        ;carry set: run next instruction
        ;carry clear: return
        
        bcs .loop
        
        plb
        rtl
    }
    
    .list: {
        !i_goto     = 0
        !i_print    = 1
        
        dw i_goto
        dw i_print
    }
    
    .adv_pc: {
        ;advance vm program counter
        ;A = amount to advance
        
        ;maybe make this a macro instead
        
        clc
        adc v_programcounter
        sta v_programcounter
        
        clc
        rts
    }
    
    
    .goto: {
        ;x = instruction index
        ;y = instruction ptr (program counter)
        ;a = instruction bank (program bank)
        
        
        rep #$20
        
        lda $0001,y
        sta v_programcounter
        
        sep #$20
        
        sec
        rts
    }
    
    .print: {
        ;x = instruction index
        ;y = instruction ptr (program counter)
        ;a = instruction bank (program bank)
        
        ;need a bg3 buffer
        ;need a system for queueing one letter in this at a time
        ;know the buffer index
        ;calculate the vram address
        
        lda $0001,y     ;x
        lda $0002,y     ;y
        
        ldx #$0000
        
        ;use to calc buffer addr
        
        -
        lda $0003,y     ;write
        cmp #$ff
        beq ..done
        sta.l w_textbuffer,x
        iny
        inx
        bra -
        
        tya
        sta.l v_programcounter
        
        ;calc vram addr and queue qrite
        sec
        rts
        
        ..done
        clc
        rts
    }
}
