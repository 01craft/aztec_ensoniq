CH         equ  $24
CV         equ  $25


             >>> SHORTAX
             >>> SHORTM
             >>> SHORTX
             jmp helpscreen

do_cout
             >>> push_axy_s
           ;  sei
             lda #$00
             pha
             plb 
             jsl jmp_cout

            

             clc 
             xce
             >>> pull_axy_s
             lda #$0E
             pha
             plb
           ;  cli
             rts


do_cout2
             stal $0000E0  ; store byte to plot in zp
             phb
             >>> push_axy_s
             lda #$00
             pha
             plb 
             jsl jmp_cout

            
              
            ;  clc 
            ;  xce
             >>> full16AX
             >>> SHORTM
             >>> pull_axy_s
             plb
             rts


do_pr3
             phb
             >>> push_axy_s
             lda #$00
             pha
             plb
             jsl jmp_pr3
             clc
             xce
             >>> pull_axy_s
             plb
             rts




helpscreen
            sei
            clc
            xce

            lda #$0E
            pha
            plb

            >>> LONGAX
            lda #help_lines_80
            sta ldline1+1
            inc A
            sta ldline2+1
            lda #help_text_80
            sta text_scrn_loc

            >>> SHORTAX        
            ldal $00c051   ; enable text
            jsr do_pr3
            
            jsr plot_txt_80  

            cli

:exit
            stal $00c010
           
            jmp exit_helpscrn






titletext

screen1          
            sei
            clc
            xce

            lda #$0E
            pha
            plb

            lda #$90
            stal $00c022
         
            >>> full16AX
            ldx title_ntp_loc 
            ldy title_ntp_loc+2
            lda #0       ; no track double
            jsl $0f0000  ;NTP Prepare
            lda #255
            jsl $0f0000 + 21 ;NTPsetplayvolume
            lda #1       ; don't loop
            jsl $0f0003  ;NTPplay

            lda #title_text_1_lines 
            sta ldline1+1
            inc A
            sta ldline2+1
            lda #title_text_1
            sta text_scrn_loc

            >>> SHORTAX        
            ldal $00c051   ; enable text
            jsr do_pr3
            
            jsr plot_txt_80  

            cli


:gitkey1    ldal $00c000
            ; pha
            ; jsr flash_shr
            ; pla
            bpl :gitkey1
            and #$7F
            stal $00c010


screen2

            >>> LONGAX
            lda #title_text_2_lines 
            sta ldline1+1
            inc A
            sta ldline2+1
            lda #title_text_2
            sta text_scrn_loc
            >>> SHORTAX
            jsr plot_txt_80


            stal $00c010
:gitkey     ldal $00c000
            bpl :gitkey
          
            cmp #"a"
            bcs :gocap
            bra :check
:gocap      sec
            sbc #$20
:check      
            cmp #"S"
            beq :go_S
            cmp #"R"
            beq :go_R
            cmp #"C"
            beq :go_C
            stal $00c010
            bra :gitkey
          

:go_S 

            >>> full16AX
            ldx main_ntp1_loc 
            ldy main_ntp1_loc+2
            lda #0       ; no track double
            jsl $0f0000  ;NTP Prepare
            lda #255
            jsl $0f0000 + 21 ;NTPsetplayvolume
            lda #1       ; don't loop
            jsl $0f0003  ;NTPplay
            >>> SHORTAX
          ;  >>> addr2stack,$1B;$22
            bra cdscreen
:go_R

            jsr smart_stop_music

            >>> full16AX
            lda #0
            jsl $0f0000 + 21
            ldx main_ntp1_loc 
            ldy main_ntp1_loc+2
            lda #0       ; no track double
            jsl $0f0000  ;NTP Prepare
            lda #255
            jsl $0f0000 + 21 ;NTPsetplayvolume
            lda #1       ; don't loop
            jsl $0f0003  ;NTPplay
            >>> SHORTAX
            >>> addr2stack,$1B;$4A
            bra :exit

:go_C       jsr credits
            >>> SHORTAX
            stal $00c010
            jmp screen2

; :debug_keys           
;             cmp #"F"
;             bne :exit
;             jsl flash_border
;             bra :gitkey1

:exit                       
            jmp exit_titletext




cdscreen 


            >>> LONGAX
            lda #title_text_2s_lines 
            sta ldline1+1
            inc A
            sta ldline2+1
            lda #title_text_2s
            sta text_scrn_loc
            >>> SHORTAX
            jsr plot_txt_80


            stal $00c010
; :gitkey     ldal $00c000
;             bpl :gitkey
          
;             cmp #"a"
;             bcs :gocap
;             bra :check
; :gocap      sec
;             sbc #$20
; :check      
;             cmp #"S"
;             beq :go_S
;             cmp #"R"
;             beq :go_R
;             stal $00c010
;             bra :gitkey

            >>> addr2stack,$1B;$2B    

            jmp exit_titletext




menu2_text    ; "N,O menu for new or start  last game over"

:screen1          
            sei
            clc
            xce

            lda #0
            pha
            plb

            
            >>> stop_previous_sound, #6  ; in case death occurred with a fuse going
            >>> stop_previous_sound, #7

            lda #$0E
            pha
            plb
            >>> ulongax

            lda #menu2_text_lines 
            sta ldline1+1
            inc A
            sta ldline2+1
            lda #menu2_text_1
            sta text_scrn_loc

            >>> ushortax        
            ldal $00c051   ; enable text
            jsr do_pr3
            
            jsr plot_txt_80  

            cli

            stal $00c010
:gitkey     ldal $00c000
            bpl :gitkey
          
            cmp #"a"
            bcs :gocap
            bra :check
:gocap      sec
            sbc #$20
:check      
            cmp #"O"
            beq :go_O
            cmp #"N"
            beq :go_N
            stal $00c010
            bra :gitkey
          

:go_O 
            >>> addr2stack,$65;$82
            bra :exit
:go_N
            jsr smart_stop_music
            >>> SHORTAX
        
            >>> addr2stack,$65;$86
         
         
:exit
            jmp exit_menu2_text























help_text_40                                           
ht40_0     asc "________________________________________"
ht40_1     asc '_'"                                      "'Z'
ht40_2     asc '_'"            <Movement Mode>           "'Z'
ht40_3     asc '_'"                                      "'Z'
ht40_4     asc '_'" W) Walk  R) Run  J) Jump  S) Stop    "'Z'
ht40_5     asc '_'"  C) Climb A) Turn Left D) Turn Right "'Z'
ht40_6     asc '_'"   G) Crawl (Once)                    "'Z'
ht40_7     asc '_'" P) Place and light explosive         "'Z'
ht40_8     asc '_'"  T) Take  O) Open Box/Dig Trash      "'Z'
ht40_9     asc '_'"   L) Look in Box  Z) Inventory       "'Z'
ht40_10    asc '_'"    F) Enter Fight Mode               "'Z'
ht40_11    asc '_'"                                      "'Z'
ht40_12    asc '_'"            <Fight Mode>              "'Z'
ht40_13    asc '_'"                                      "'Z'
ht40_14    asc '_'" A) Step Left S) Spin D) Step Right   "'Z'
ht40_15    asc '_'"  L) Lunge (machette)                 "'Z'
ht40_16    asc '_'"   M) Strike Down (machette)          "'Z'
ht40_17    asc '_'"    SPC) Fire Pistol                  "'Z'
ht40_18    asc '_'" W), R), or J) - Return to Move Mode  "'Z'
ht40_19    asc '_'"                                      "'Z'
ht40_20    asc '_'"               (R) Return to Play     "'Z'
ht40_21    asc '_'"               (S) Save Game          "'Z'
ht40_22    asc '_'"               (Q) Quit Aztec (Reboot)"'Z'
ht40_23    asc 'LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL'   

help_lines_40 dw ht40_0,ht40_1,ht40_2,ht40_3,ht40_4,ht40_5,ht40_6,ht40_7,ht40_8,ht40_9,ht40_10,ht40_11
           dw ht40_12,ht40_13,ht40_14,ht40_15,ht40_16,ht40_17,ht40_18,ht40_19,ht40_20,ht40_21,ht40_22,ht40_23


help_text_80
ht0     asc "________________________________________________________________________________"
ht1     asc '_'"                                                                              "'Z'
ht2     asc '_'"                               <Movement Mode>                                "'Z'
ht3     asc '_'"                                                                              "'Z'
ht4     asc '_'"         W - Walk     R - Run    J - Jump      S - Stop      C - Climb        "'Z'
ht5     asc '_'"          A - Turn Left     D - Turn Right    G - Crawl (Once)                "'Z'
ht6     asc '_'"         P - Place and light explosive         T - Take                       "'Z'
ht7     asc '_'"          O - Opens Box or Digs in Trash      L - Looks in Box                "'Z'
ht8     asc '_'"         Z - Inventory                         F - Enters Fight Mode          "'Z'
ht9     asc '_'"                                                                              "'Z'
ht10    asc '_'"                                 <Fight Mode>                                 "'Z'
ht11    asc '_'"                                                                              "'Z'
ht12    asc '_'"     A - Step to Left      S - Spin Around      D - Step to Right             "'Z'
ht13    asc '_'"          L - Lunge (machette)           M - Strike Down (machette)           "'Z'
ht14    asc '_'"                           SPACE - Shoot Pistol                               "'Z'
ht15    asc '_'"                      W, R, or J - Return to Move Mode                        "'Z'
ht16    asc '_'"                                                                              "'Z'
ht17    asc '_'"                                                                              "'Z'
ht18    asc '_'"                                                                              "'Z'
ht19    asc '_'"  (R)  Return to Play                                                         "'Z'
ht20    asc '_'"  (S)  Save Game                                                              "'Z'
ht21    asc '_'"  (Q)  Quit (Reboot"')'"                                                          "'Z'
ht22    asc '_'"                                                                              "'Z'
ht23    asc 'LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL'
    asc $00

help_lines_80 dw ht0,ht1,ht2,ht3,ht4,ht5,ht6,ht7,ht8,ht9,ht10,ht11
           dw ht12,ht13,ht14,ht15,ht16,ht17,ht18,ht19,ht20,ht21,ht22,ht23



title_text_1
tt1_0     asc "________________________________________________________________________________"
tt1_1     asc '_'"                                                                              "'Z'
tt1_2     asc '_'"        A few weeks ago, a rumor surfaced that Professor G. Von Forster,      "'Z'
tt1_3     asc '_'"   noted tomb robber and archaeologist, had discovered the entrance to the    "'Z'
tt1_4     asc '_'"   tomb of Quetzalcoatl.                                                      "'Z'
tt1_5     asc '_'"                                                                              "'Z'
tt1_6     asc '_'"   Inside this tomb there is a jade idol worth a fortune to anyone who can    "'Z'
tt1_7     asc '_'"   steal it and return alive.                                                 "'Z'
tt1_8     asc '_'"                                                                              "'Z'
tt1_9     asc '_'"   You are now standing at the entrance to the tomb.                          "'Z'
tt1_10    asc '_'"                                                                              "'Z'
tt1_11    asc '_'"   Before you enter, remember that the tomb is guarded by terrible monsters   "'Z'
tt1_12    asc '_'"   and warriors without mercy.  Also, don't forget about Von Forster's        "'Z'
tt1_13    asc '_'"   nasty streak...  He may have left behind some deadly surprises!            "'Z'
tt1_14    asc '_'"                                                                              "'Z'
tt1_15    asc '_'"   One more thing....                                                         "'Z'
tt1_16    asc '_'"   The value of the idol is high right now, but dropping steadily.            "'Z'
tt1_17    asc '_'"                                                                              "'Z'
tt1_18    asc '_'"   The faster you return, and the greater the difficulty- the greater your    "'Z'
tt1_19    asc '_'"   reward will be.                                                            "'Z'
tt1_20    asc '_'"                                                                              "'Z'
tt1_21    asc '_'"   If you are good enough you could well become a millionaire!                "'Z'
tt1_22    asc '_'"                                                             (Press Any Key)  "'Z'
tt1_23    asc 'LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL'
    asc $00

title_text_1_lines dw tt1_0,tt1_1,tt1_2,tt1_3,tt1_4,tt1_5,tt1_6,tt1_7,tt1_8,tt1_9,tt1_10,tt1_11
           dw tt1_12,tt1_13,tt1_14,tt1_15,tt1_16,tt1_17,tt1_18,tt1_19,tt1_20,tt1_21,tt1_22,tt1_23


title_text_2
tt2_0     asc "________________________________________________________________________________"
tt2_1     asc '_'"                                                                              "'Z'
tt2_2     asc '_'"                                                                              "'Z'
tt2_3     asc '_'"                                                                              "'Z'
tt2_4     asc '_'"                                                                              "'Z'
tt2_5     asc '_'"                Your options are...                                           "'Z'
tt2_6     asc '_'"                                                                              "'Z'
tt2_7     asc '_'"                                                                              "'Z'
tt2_8     asc '_'"                  R - Resume an old game                                      "'Z'
tt2_9     asc '_'"                                                                              "'Z'
tt2_10    asc '_'"                  S - Start a new game                                        "'Z'
tt2_11    asc '_'"                                                                              "'Z'
tt2_12    asc '_'"                  C - Show Credits                                            "'Z'
tt2_13    asc '_'"                                                                              "'Z'
tt2_14    asc '_'"                  Q - Quit                                                    "'Z'
tt2_15    asc '_'"                                                                              "'Z'
tt2_16    asc '_'"                                                          Aztec (c) 1982      "'Z'
tt2_17    asc '_'"                                                          Paul Stephenson     "'Z'
tt2_18    asc '_'"                                                                              "'Z'
tt2_19    asc '_'"                                                          gS patch 2023       "'Z'
tt2_20    asc '_'"                                                          j. craft            "'Z'
tt2_21    asc '_'"                                                                              "'Z'
tt2_22    asc '_'"                                                                              "'Z'
tt2_23    asc 'LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL'
    asc $00

title_text_2_lines dw tt2_0,tt2_1,tt2_2,tt2_3,tt2_4,tt2_5,tt2_6,tt2_7,tt2_8,tt2_9,tt2_10,tt2_11
           dw tt2_12,tt2_13,tt2_14,tt2_15,tt2_16,tt2_17,tt2_18,tt2_19,tt2_20,tt2_21,tt2_22,tt2_23



menu2_text_1
m2t_0     asc "________________________________________________________________________________"
m2t_1     asc '_'"                                                                              "'Z'
m2t_2     asc '_'"                                                                              "'Z'
m2t_3     asc '_'"                                                                              "'Z'
m2t_4     asc '_'"                                                                              "'Z'
m2t_5     asc '_'"                                                                              "'Z'
m2t_6     asc '_'"                                                                              "'Z'
m2t_7     asc '_'"                         N - Start a new game                                 "'Z'
m2t_8     asc '_'"                                                                              "'Z'
m2t_9     asc '_'"                         O - Start Last Game Over                             "'Z'
m2t_10    asc '_'"                                                                              "'Z'
m2t_11    asc '_'"                         Q - Quit                                             "'Z'
m2t_12    asc '_'"                                                                              "'Z'
m2t_13    asc '_'"                                                                              "'Z'
m2t_14    asc '_'"                                                                              "'Z'
m2t_15    asc '_'"                                                                              "'Z'
m2t_16    asc '_'"                                                                              "'Z'
m2t_17    asc '_'"                                                                              "'Z'
m2t_18    asc '_'"                                                                              "'Z'
m2t_19    asc '_'"                                                                              "'Z'
m2t_20    asc '_'"                                                                              "'Z'
m2t_21    asc '_'"                                                                              "'Z'
m2t_22    asc '_'"                                                                              "'Z'
m2t_23    asc 'LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL'
    asc $00

menu2_text_lines dw m2t_0,m2t_1,m2t_2,m2t_3,m2t_4,m2t_5,m2t_6,m2t_7,m2t_8,m2t_9,m2t_10,m2t_11
           dw m2t_12,m2t_13,m2t_14,m2t_15,m2t_16,m2t_17,m2t_18,m2t_19,m2t_20,m2t_21,m2t_22,m2t_23

title_text_2s
tt2s_0     asc "________________________________________________________________________________"
tt2s_1     asc '_'"                                                                              "'Z'
tt2s_2     asc '_'"                                                                              "'Z'
tt2s_3     asc '_'"                                                                              "'Z'
tt2s_4     asc '_'"                                                                              "'Z'
tt2s_5     asc '_'"                                                                              "'Z'
tt2s_6     asc '_'"                                                                              "'Z'
tt2s_7     asc '_'"                                                                              "'Z'
tt2s_8     asc '_'"                                                                              "'Z'
tt2s_9     asc '_'"                                                                              "'Z'
tt2s_10    asc '_'"                  S - Start a new game                                        "'Z'
tt2s_11    asc '_'"                                                                              "'Z'
tt2s_12    asc '_'"                                                                              "'Z'
tt2s_13    asc '_'"             < Press a number from 1 to 8 to choose a difficulty >            "'Z'
tt2s_14    asc '_'"                                                                              "'Z'
tt2s_15    asc '_'"                                                                              "'Z'
tt2s_16    asc '_'"                                                          Aztec (c) 1982      "'Z'
tt2s_17    asc '_'"                                                          Paul Stephenson     "'Z'
tt2s_18    asc '_'"                                                                              "'Z'
tt2s_19    asc '_'"                                                          gS patch 2023       "'Z'
tt2s_20    asc '_'"                                                          j. craft            "'Z'
tt2s_21    asc '_'"                   "' '"                                                          "'Z'
tt2s_22    asc '_'"                                                                              "'Z'
tt2s_23    asc 'LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL'
    asc $00

title_text_2s_lines dw tt2s_0,tt2s_1,tt2s_2,tt2s_3,tt2s_4,tt2s_5,tt2s_6,tt2s_7,tt2s_8,tt2s_9,tt2s_10,tt2s_11
           dw tt2s_12,tt2s_13,tt2s_14,tt2s_15,tt2s_16,tt2s_17,tt2s_18,tt2s_19,tt2s_20,tt2s_21,tt2s_22,tt2s_23

menu_text_2
mt2_0     asc "________________________________________________________________________________"
mt2_1     asc '_'"                                                                              "'Z'
mt2_2     asc '_'"                                                                              "'Z'
mt2_3     asc '_'"                                                                              "'Z'
mt2_4     asc '_'"                                                                              "'Z'
mt2_5     asc '_'"                                                                              "'Z'
mt2_6     asc '_'"                                                                              "'Z'
mt2_7     asc '_'"                                                                              "'Z'
mt2_8     asc '_'"                Intro Text 2                                                  "'Z'
mt2_9     asc '_'"                                                                              "'Z'
mt2_10    asc '_'"                                                                              "'Z'
mt2_11    asc '_'"                                                                              "'Z'
mt2_12    asc '_'"                                                                              "'Z'
mt2_13    asc '_'"                                                                              "'Z'
mt2_14    asc '_'"                                                                              "'Z'
mt2_15    asc '_'"                                                                              "'Z'
mt2_16    asc '_'"                                                                              "'Z'
mt2_17    asc '_'"                                                                              "'Z'
mt2_18    asc '_'"                                                                              "'Z'
mt2_19    asc '_'"                                                                              "'Z'
mt2_20    asc '_'"                                                                              "'Z'
mt2_21    asc '_'"                                                                              "'Z'
mt2_22    asc '_'"                                                                              "'Z'
mt2_23    asc 'LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL'
    asc $00

menu_text_2_lines dw mt2_0,mt2_1,mt2_2,mt2_3,mt2_4,mt2_5,mt2_6,mt2_7,mt2_8,mt2_9,mt2_10,mt2_11
           dw mt2_12,mt2_13,mt2_14,mt2_15,mt2_16,mt2_17,mt2_18,mt2_19,mt2_20,mt2_21,mt2_22,mt2_23



idol_text_1
it1_0     asc "________________________________________________________________________________"
it1_1     asc '_'"                                                                              "'Z'
it1_2     asc '_'"                                                                              "'Z'
it1_3     asc '_'"                                                                              "'Z'
it1_4     asc '_'"                                                                              "'Z'
it1_5     asc '_'"                   You've managed to escape with the idol!                    "'Z'
it1_6     asc '_'"                                                                              "'Z'
it1_7     asc '_'"                                                                              "'Z'
it1_8     asc '_'"                                                                              "'Z'
it1_9     asc '_'"                     Based on the difficulty acquiring it,                    "'Z'
it1_10    asc '_'"                                                                              "'Z'
it1_11    asc '_'"                           it is worth $                                      "'Z'
it1_12    asc '_'"                                                                              "'Z'
it1_13    asc '_'"                                                                              "'Z'
it1_14    asc '_'"                                                                              "'Z'
it1_15    asc '_'"                                                                              "'Z'
it1_16    asc '_'"                                                                              "'Z'
it1_17    asc '_'"                                                                              "'Z'
it1_18    asc '_'"                                                                              "'Z'
it1_19    asc '_'"                                                                              "'Z'
it1_20    asc '_'"                                                                              "'Z'
it1_21    asc '_'"                                                                              "'Z'
it1_22    asc '_'"                                                             (Press Any Key)  "'Z'
it1_23    asc 'LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL'
    asc $00

idol_text_1_lines dw it1_0,it1_1,it1_2,it1_3,it1_4,it1_5,it1_6,it1_7,it1_8,it1_9,it1_10,it1_11
           dw it1_12,it1_13,it1_14,it1_15,it1_16,it1_17,it1_18,it1_19,it1_20,it1_21,it1_22,it1_23








; title_text_1
; tt1_0     asc "________________________________________________________________________________"
; tt1_1     asc '_'"                                                                              "'Z'
; tt1_2     asc '_'"                                                                              "'Z'
; tt1_3     asc '_'"                                                                              "'Z'
; tt1_4     asc '_'"                                                                              "'Z'
; tt1_5     asc '_'"  ## # # ##       #       #       ##                          #               "'Z'
; tt1_6     asc '_'" #   # # # #     # # ### ###     #   ### ##  # # ### ###  ##     ### ##   #   "'Z'
; tt1_7     asc '_'"  #  ### ##      ### #    #      #   # # # # # # ##  #    #   #  # # # #      "'Z'
; tt1_8     asc '_'"   # # # # #     # # #    ##     #   ### # #  #  ### #   ##   ## ### # #  #   "'Z'
; tt1_9     asc '_'" ##  # # # #     # #              ##                                          "'Z'
; tt1_10    asc '_'"                                                                              "'Z'
; tt1_11    asc '_'"                                                                              "'Z'
; tt1_12    asc '_'"                                                                              "'Z'
; tt1_13    asc '_'"                                                                              "'Z'
; tt1_14    asc '_'"     ___      ___  __   __   __      __   __   __        ___  __  ___  __     "'Z'
; tt1_15    asc '_'"    |__   /\   |  |  \ /  \ / _`    |__) |__) /  \    | |__  /  `  |  /__`    "'Z'
; tt1_16    asc '_'"    |    /~~\  |  |__/ \__/ \__>    |    |  \ \__/ \__/ |___ \__,  |  .__/    "'Z'
; tt1_17    asc '_'"                                                                              "'Z'
; tt1_18    asc '_'"                                                                              "'Z'
; tt1_19    asc '_'"                                                                              "'Z'
; tt1_20    asc '_'"                                                                              "'Z'
; tt1_21    asc '_'"                                                                              "'Z'
; tt1_22    asc '_'"                                                                              "'Z'
; tt1_23    asc 'LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL'
;     asc $00

; title_text_1_lines dw tt1_0,tt1_1,tt1_2,tt1_3,tt1_4,tt1_5,tt1_6,tt1_7,tt1_8,tt1_9,tt1_10,tt1_11
;            dw tt1_12,tt1_13,tt1_14,tt1_15,tt1_16,tt1_17,tt1_18,tt1_19,tt1_20,tt1_21,tt1_22,tt1_23




************************

text_scrn_loc  dw 0
text_scrn_lines dw 0


plot_txt_80

             php
             >>> ulongx
             >>> ushorta
             mx %10

             lda #15
             jsr do_cout2
             lda #27
             jsr do_cout2



             ldy #0
]outer 
             ldx #0
             lda TEXTLINES_H,Y
             sta :stachar1+2
             sta :stachar0+2
             lda TEXTLINES_L,Y
             sta :stachar1+1
             sta :stachar0+1
             
             phy
             tya
             asl
             tay

ldline1      lda text_scrn_lines,Y  ;smc
             sta :loadchar1+1
             sta :loadchar0+1
ldline2      lda text_scrn_lines+1,Y ;smc
             sta :loadchar1+2
             sta :loadchar0+2
             ply


]inner 
             
:loadchar1   lda text_scrn_loc,X
:check1      cmp #"&"
             bne :check2
             lda #' '
             bra :stachar1
:check2      cmp #"+"
             bne :stachar1
             lda #'&'

:stachar1    stal $010400
             inx
:loadchar0   lda text_scrn_loc,X
             cmp #"&"
             bne :stachar0
             lda #' '
:stachar0    stal $000400
             inx
             
             inc :stachar1+1
             inc :stachar0+1                       
             cpx #0080
             bne ]inner
             iny
             cpy #0024
             bne ]outer  

             plp

             rts           
             


; plot_txt_40
;              lda #$0E
;              pha
;              plb
          
;              >>> full16AX
;              >>> SHORTM
;              mx %10

;              lda #15
;              jsr do_cout2
;              lda #27
;              jsr do_cout2



;              ldy #0
; ]outer 
;              ldx #0
;              lda TEXTLINES_H,Y
;              sta :stachar+2
;              lda TEXTLINES_L,Y
;              sta :stachar+1
             
;              phy
;              tya
;              asl
;              tay

;              lda help_lines_40,Y
;              sta :loadchar+1
;              lda help_lines_40+1,Y
;              sta :loadchar+2
;              ply


; ]inner 
; :loadchar    lda help_text_40,X
; :stachar     stal $000400,X
;              inx
;              cpx #0040
;              bne ]inner
;              iny
;              cpy #0024
;              bne ]outer
             
             
                



TEXTLINES_H
    db	$04	;0
    db	$04	;1
    db	$05	;2
    db	$05	;3
    db	$06	;4
    db	$06	;5
    db	$07	;6
    db	$07	;7
    db	$04	;8
    db	$04	;9
    db	$05	;10
    db	$05	;11
    db	$06	;12
    db	$06	;13
    db	$07	;14
    db	$07	;15
    db	$04	;16
    db	$04	;17
    db	$05	;18
    db	$05	;19
    db	$06	;20
    db	$06	;21
    db	$07	;22
    db	$07	;23

TEXTLINES_L
    db	$00	;0
    db	$80	;1
    db	$00	;2
    db	$80	;3
    db	$00	;4
    db	$80	;5
    db	$00	;6
    db	$80	;7
    db	$28	;8
    db	$a8	;9
    db	$28	;10
    db	$a8	;11
    db	$28	;12
    db	$a8	;13
    db	$28	;14
    db	$a8	;15
    db	$50	;16
    db	$d0	;17
    db	$50	;18
    db	$d0	;19
    db	$50	;20
    db	$d0	;21
    db	$50	;22
    db	$d0	;23




