





snesmax




; SNES MAX slot
smax_setup
                     
                     ;lda #$04    ; SLOT #
                     lda snes_max_slot
                     clc
                     adc #$08    ; add slot offset
                     asl         ; move bottom nibble to high
                     asl
                     asl
                     asl
                     sta smax_pulse+1
                     sta smax_read_addr1+1
                     sta smax_read_addr2+1
                     inc        ; add 1 for clock address
                     sta smax_clock_addr+1
                     rts 


smax_read            
smax_pulse           sta $C0C0 ; smc from setup
                     ldx #$00
]outer               ldy #$08
]loop
smax_read_addr1      lda $C0C0   ; smc from setup
                     rol
                     rol smax1a_raw,X
                     rol
                     rol smax2a_raw,X
smax_clock_addr      sta $C0C1   ; smc from setup
                     dey
                     bne ]loop    ; loop next button
                     inx
                     cpx #$02
                     bne ]outer   ; loop next byte
smax_read_addr2      lda $C0C0    ; read plugged in status - smc slot # from setup
                     sta smax_plugbyte      ; store plugged in status
                     rts 






read_input            



                    jmp smax_reads
smax_check  

                
                    lda snes_max_enabled
                    bne :check
                    rts

                ; deal with read SNES MAX values
                    ; jmp readstdkeys    ; skip snes reading
                   ; jsr smax_read
                    
                    ; handle bits to get pressed and held buttons every frame
                    ; https://wiki.superfamicom.org/polling-controller-input
:check
                    >>> full16AX

                    ldx smax2a_raw   ; grab values from last frame (before new read)
                    phx
                    ldx smax1a_raw
                    phx

                    >>> emu8AX
                    jsr smax_read    ; read controllers
                    >>> full16AX

                    lda #$FFFF FFFF  ; flip bits to get positive #s
                    eor smax1a_raw
                    sta smax1a_raw
                    lda #$FFFF FFFF
                    eor smax2a_raw
                    sta smax2a_raw
                   
                    plx             ; pull last frame controller 1
                   
                    txa
                    eor smax1a_raw
                    and smax1a_raw
                    sta smax1a_press
                    txa
                    and smax1a_raw
                    sta smax1a_held

                    plx             ; pull last frame controller 2

                    txa
                    eor smax2a_raw
                    and smax2a_raw
                    sta smax2a_press
                    txa
                    and smax2a_raw
                    sta smax2a_held

                    >>> emu8AX
                  
                    rts

        
smax_reads
                    lda snes_max_enabled
                    bne :go_smax_check
                    >>> longa
                    stz smax1a_raw
                    stz smax2a_raw
                    >>> shorta
                    jmp readstdkeys    ; no snes max? go right to key reads

:go_smax_check      jsr smax_check
                    >>> emu8AX

                    lda p1_state_spinning+1
                    beq :controller1
                    dec p1_state_spinning+1
                    jsr right_1
                    jmp :check_fire1

:controller1
                    lda p1_alive_flag
                    bne :start
                    jmp :ctl1_done

:start
                    lda smax1a_raw       ; Check byte for controller 1
                    beq :check_bside1    ; button is not on a side
                    bra :check_left1
:check_bside1       lda smax1b_raw
                    bne :check_left1
 

            