inv: {
    .display: {
        ;nmi routine
        
        ldx w_inv_index
        lda inv_display_vramaddr,x
        sta w_dmabaseaddr
        
        lda #w_inv_buffer
        sta w_dmasrcptr
        
        lda #bank(w_inv_buffer)
        sta w_dmasrcbank
        
        lda #$0010
        sta w_dmasize
        
        jsl dma_vramtransfur
        
        rts
        
        ..vramaddr: {
            dw $51f3
            dw $5213
    }
    
    
    .add: {
        ;x = item ptr
        ;y = slot index. 0 or 1
        
        phk
        plb
        
        tya                     ;y*2
        asl
        tay
        sty w_inv_index         ;0 or 2. for LUTs here and in nmi routine
        
        txa
        sta w_inv_ptrs,y        ;for accessing data later. ram is cheap
        
        ldy #$0000
        {
            -
            lda $0000,x
            and #$00ff
            beq ..end
            
            sec
            sbc #$0020          ;align to ascii
            
            ora #$2100          ;priority bit and second page bit
            sta w_inv_buffer,y
            inx
            iny
            iny
            bra -
        }
        
        rts                     ;never reachable i think but it makes me feel better
        
        ..end:
        ;do upload. write nmi routine
        ;aim a single small dma at the place in tilemap
        ;cause we aren't buffering it i guess?!
        ;just let vram hold onto it
        
        lda #$0001
        sta w_inv_uploadflag
        
        rts
    }
    
    ;=========================================== items
    
    ;you can access item data with 
    ;ldx w_inv_item0_ptr    ;ptr to item in this file
    ;lda $0009,x            ;strings are always 9 chars AND terminated ahahah garbage program
    ;but that's the first word of data/flags/whatever/i haven't written it yet
    
    .viscera: {
        ;limit 8 chars
        db "VISCERA ", $00  ;name string
        dw $0000            ;some kinda data
    }
    
    .bloodbag: {
        ;limit 8 chars
        db "BLOODBAG", $00  ;name string
        dw $0000            ;some kinda data
    }
    
    .hat: {
        ;limit 8 chars
        db "HAT     ", $00  ;name string
        dw $0000            ;some kinda data
    }
    
    .key: {
        ;limit 8 chars
        db "KEY     ", $00  ;name string
        dw $0000            ;some kinda data
    }
    
    
}