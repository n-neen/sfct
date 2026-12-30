;===========================================================================================
;===================================  LOADING ROUTINES  ====================================
;===========================================================================================

    
load: {
    .romtobuffer: {
        ;copy from rom to buffer
        ;eventually decompression will replace this
        
        ;arguments:
        ;p_0 = long pointer
        ;a   = size, forced to be even. max $8000
        
        ;could write a copy of this for > $8000
        ;halve size, tax, use x as half-size counter
        ;but realistically i don't think we'll need it
        ;and it would be even slower
        
        phy
        phb
        
        and #$fffe
        tay
        
        pea.w (($ff0000&l_decompressionbuffer)>>8)+0
        plb
        plb     ;db = buffer bank (7f)
        
        -
        lda [p_0],y                     ;copy from [long pointer] + y
        sta.w l_decompressionbuffer,y   ;to buffer + y
        dey
        dey
        bpl -
        
        plb
        ply
        rtl
    }
    
    .buffertovram: {
        ;copy from decompression buffer to vram
        ;fixed start location, variable size
        
        ;arguments:
        ;a = size
        ;x = vram destination
        phb
        
        phk
        plb
        
        sta w_dmasize
        stx w_dmabaseaddr
        
        lda #l_decompressionbuffer
        sta w_dmasrcptr
        
        ;print pc
        lda #(($ff0000&l_decompressionbuffer)>>16)
        sta w_dmasrcbank
        
        jsl dma_vramtransfur
        
        plb
        rtl
    }
    
    
    .buffertovram_1bppexpand: {
        ;copy paste [:
        
        
        ;copy from decompression buffer to vram
        ;fixed start location, variable size
        
        ;arguments:
        ;a = size
        ;x = vram destination
        phb
        
        phk
        plb
        
        sta w_dmasize
        stx w_dmabaseaddr
        
        lda #l_decompressionbuffer
        sta w_dmasrcptr
        
        ;print pc
        lda #(($ff0000&l_decompressionbuffer)>>16)
        sta w_dmasrcbank
        
        jsl dma_vram_expand_1bpp
        
        plb
        rtl
    }
    
    
    .romtocolorbuffer: {
        ;a = palette bank (in low byte)
        ;x = palette pointer
        ;copies an entire palette to cg ram buffer
        ;skips first palette line ($20 bytes)
        
        phb
        phy
        
        stx p_0
        
        xba
        pha
        plb
        plb     ;db = palette bank
        
        ldy #$00e0
        ldx #$00e0
        
        -
        lda (p_0),y
        sta.l w_cgrambuffer+$20,x
        dex
        dex
        dey
        dey
        bpl -
        
        ply
        plb
        rtl
    }
    
}
