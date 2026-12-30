macro decompress_call(source, dest, vramdest)
    ;source is a label pointing to lz4 compressed data
    ;dest is most likely l_decompressionbuffer in 7f
    ;vramdest is a define poiting to vram adress, from defines.asm
    
    ldx #<source>                               ;src ptr
    ldy #<dest>                                 ;dest ptr
    lda #bank(<source>)|(bank(<dest>)<<8)       ;bank for src:dest
    jsl lz4_decompress
    ;returns A = size, for next routine
    
    ldx #!<vramdest>                            ;destination in vram
    jsl load_buffertovram                       ;dma gfx to vram
endmacro


macro decompress_call_1bpp_expand(source, dest, vramdest)
    ;source is a label pointing to lz4 compressed data
    ;dest is most likely l_decompressionbuffer in 7f
    ;vramdest is a define poiting to vram adress, from defines.asm
    
    ldx #<source>                               ;src ptr
    ldy #<dest>                                 ;dest ptr
    lda #bank(<source>)|(bank(<dest>)<<8)       ;bank for src:dest
    jsl lz4_decompress
    ;returns A = size, for next routine
    
    ldx #!<vramdest>                            ;destination in vram
    jsl load_buffertovram_1bppexpand            ;dma gfx to vram
endmacro
    
    
macro decompress_level(source, dest, vramdest)
    ;source is a label pointing to lz4 compressed data
    ;dest is most likely l_decompressionbuffer in 7f
    ;vramdest is a define poiting to vram adress, from defines.asm
    
    ;copy of the above with different dma routine baked in
    
    ldx #<source>                               ;src ptr
    ldy #<dest>                                 ;dest ptr
    lda #bank(<source>)|(bank(<dest>)<<8)       ;bank for src:dest
    jsl lz4_decompress
    ;returns A = size, for next routine
    
    ldx #!<vramdest>                            ;destination in vram
    jsl load_levelbuffertovram                  ;dma gfx to vram
endmacro
