



main



start_ntp
            >>> full16AX
            ldx main_ntp1_loc 
            ldy main_ntp1_loc+2
            lda #0       ; no track double
            jsl $0f0000  ;NTP Prepare

            >>> emu8AX

            rts 

            