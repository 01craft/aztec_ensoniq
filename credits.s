


credits_img_loc   adrl    #$00020000
credits_ntp_loc   adrl    #$000A0000
credit_slot        dw      0
wait_mod           dw      0
num_credits        dw      10

credits


            jsr smart_stop_music

:start_ntp
            >>> full16AX
            ldx credits_ntp_loc 
            ldy credits_ntp_loc+2
            lda #0       ; no track double
            jsl $0f0000  ;NTP Prepare
            lda #220
            jsl $0f0000 + 21 ;NTPsetplayvolume
            lda #1       ; don't loop
            jsl $0f0003  ;NTPplay+




            >>> SHORTAX
            lda #$0e
            pha
            plb

            stz credit_slot

            stal $00c010



credit_loop
            >>> ulongax
            lda credit_slot
            cmp num_credits
            beq :go_exit

            jsr load_shr
            >>> SHORTAX
            jsr enable_shr
            >>> ulongx
            mx %10

            ldy #350        ; graphics pause
            jsr pauser

            jsr display_credit
            jsr disable_shr

            ldy #300        ; text pause
            jsr pauser

            inc credit_slot
            bra credit_loop

       




:go_exit   jmp credits_exit


pauser 
            
            php
            >>> shorta
            >>> longx 
]wait1 
            ldal $e0c019
            bmi ]wait1
]wait2      ldal $e0c019
            bpl ]wait2

          

            ldx credit_slot
            cpx #8       ; kansasfest
            bne :skip
:teh_flashy
            clc

            ldal $e0c022
            adc #$10
            stal $e0c022
:skip
:gitkey1    ldal $00c000
            cmp #$9B    ; esc
            beq :go_exit     
         
            dey
            bne ]wait1
            plp
            rts    

:go_exit    
            plp
            jmp credits_esc_exit



display_credit       
            php
            >>> ulongax
            lda credit_slot
            asl
            tax

            lda credit_text_screens,X
            sta ldline1+1
            inc A
            sta ldline2+1
            lda credit_text_screens,X
            sta text_scrn_loc

            >>> ushortax        
            ldal $00c051   ; enable text
            jsr do_pr3
            
            jsr plot_txt_80  

            cli
            plp

            rts




load_shr 
           ; lda #100
           ; sta wait_mod
:transfer_shr
            >>> LONGAX
            lda credit_slot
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


            rts


credits_esc_exit
          >>> ushortax
          pla               ; dmp return addr
          pla 
          jsr smart_stop_music

credits_exit
           jsr disable_shr

           >>> ushortax
           lda #$90
           stal $e0c022 
           stal $00c010
    
           rts




disable_shr     
             php     
             >>> ushorta  
             ldal $e1c029
             and #%0011 1111
             stal $E1C029
             ldal $00c051
             plp
             rts

enable_shr
            php
            >>> ushorta
            ldal $e1c029
            ora #%1100 0000
            stal $e1c029
            plp
            rts



images_mem_loc  equ   $0020000

image_list
:imgloc0       adrl  images_mem_loc
:imgloc1       adrl  images_mem_loc + $8000
:imgloc2       adrl  images_mem_loc + $10000
:imgloc3       adrl  images_mem_loc + $18000
:imgloc4       adrl  images_mem_loc + $20000
:imgloc5       adrl  images_mem_loc + $28000
:imgloc6       adrl  images_mem_loc + $30000
:imgloc7       adrl  images_mem_loc + $38000
:imgloc8       adrl  images_mem_loc + $40000
:imgloc9       adrl  images_mem_loc + $48000
:imgloc10      adrl  images_mem_loc + $50000
:imgloc11      adrl  images_mem_loc + $58000
:imgloc12      adrl  images_mem_loc + $60000
:imgloc13      adrl  images_mem_loc + $68000
:imgloc14      adrl  images_mem_loc + $70000
:imgloc15      adrl  images_mem_loc + $78000

imgloc_list dw :imgloc0,:imgloc1,:imgloc2,:imgloc3,:imgloc4,:imgloc5,:imgloc6,:imgloc7,:imgloc8,:imgloc9,:imgloc10
            dw :imgloc11,:imgloc12,:imgloc13,:imgloc14,:imgloc15

