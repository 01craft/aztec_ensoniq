
score       db 0,0,0,0,0,0,0
whichidol   dw 0
stoleidol
            >>> push_axy_s
            clc
            xce
            >>> ushortax
            cli

            phk
            plb

            >>> stop_previous_sound, #6

             lda #$F0
             sta sound2_vol_R
             sta sound2_vol_L
             >>> set_sound_struct, sound_struct_2; #^snd_pntr_pistol_357; #<snd_pntr_pistol_357; #snd_len_pistol_357; #$00E0
             >>> extra_sound_streamer, sound_struct_2; #$dc; #0        




grab_score   ; so crude
            
             
            
             ldal $00062F
             sta score
             ldal $000630
             sta score+2
             ldal $000631
             sta score+4
             ldal $000632
             sta score+6
             ldal $010630
             sta score+1
             ldal $010631
             sta score+3 
             ldal $010632
             sta score+5



idol_message

            >>> ulongax
            lda #idol_text_1_lines 
            sta ldline1+1
            inc A
            sta ldline2+1
            lda #idol_text_1
            sta text_scrn_loc

            >>> ushortax        
            ldal $00c051   ; enable text
            jsr do_pr3
            
            jsr plot_txt_80  

; :plot_score
    
            lda #41
            stal $000024
            lda #14
            jsr do_cout2
            lda #10
            stal $000025

            lda #14         ; set normal text
            jsr do_cout2  
            lda #13
            jsr do_cout2
            lda #41
            stal $000024

            ldx #0
]loop
            lda score,X
            clc
            ora #%10000000
            cmp #"-"
            beq :skip
            jsr do_cout2

:skip
            inx
            cpx #7
            bne ]loop


            stal $00c010
]gitkey     ldal $00c000
            bpl ]gitkey


            jsr RANDOM          ; pick between 4 random idols 11-14
            and #%0000 0011
            clc
            adc #11
            sta whichidol



:transfer_shr
            >>> LONGAX
            lda whichidol
            asl
            asl
            tax
            lda image_list,X

            sta :imgsrc + 1
            >>> shorta
            lda image_list+2,X
            sta :imgsrc + 3

            ldal $e1c029
            ora #%0100 0000
            stal $e1c029

            >>> longa
            ldx #0


            ; "slowly" copy shr file into graphics page
]loop
:imgsrc     ldal $020000,X  ;smc
             
            stal $e12000,X
            inx
            inx
            cpx #$8000
            bcc ]loop

            >>> ushortax
            jsr enable_shr

            stal $00c010
]gitkey     ldal $00c000
            bpl ]gitkey

            jsr disable_shr

            lda #12
            jsr do_cout2

            ldal $00c051





:exit 

            jmp exit_stoleidol