            org $0E0000

            jmp apply_all_patches


oJML = $DC
oJSR = $20
oJSL = $22
oJMP = $4C
oJMPL = $5C ; LONG
oCLI = $58
oSEI = $78
oSEC = $38
oCLC = $18
oXCE = $FB
oRTS = $60
oRTL = $6B
oNOP = $EA
oBRK = $00
oPHA = $48
oPHX = $DA
oPHY = $5A
oLDA = $A9
oLDAz = $A5


fight_face    = $AF7   ; minus = left, plus = right
bite_size     = $8FC   ; "COMP" - size of monster that "bit" you

patch_bytes4    MAC
               ldx #0
]loop         
               ldal ]1,X      ; patch byte address, X
               stal ]2,X      ; location to apply patch
               inx
               cpx #4
               bne ]loop
done           rts
               <<<

patch_bytes2   MAC
               ldx  #0
]loop         
               ldal ]1,X      ; patch byte address, X
               stal ]2,X      ; location to apply patch
               inx
               cpx ]3
               bne ]loop
done           rts
               <<<
push_axy_s     MAC      ; push 3 registers and status
               
               
               phx
               phy      
               pha
               php

               <<<

pull_axy_s     MAC     ; pull 3 registers and status
               plp
               pla
               ply
               plx
              
               <<<
               
push_axy_s_e     MAC      ; push 3 registers and status
               
               
            ;   sei
               phx
               phy      
               pha
               php
               clc
               xce

            ;   cli
               <<<

pull_axy_s_e     MAC     ; pull 3 registers and status
               plp
               pla
               ply
               plx
               
              ;  >>> SHORTAX
               <<<

* ; put 16 bit address onto stack- 
* usage ; >>> addr2stack,$65;$82-1  for address $6582
addr2stack     MAC      
               lda #]1
               pha
               lda #]2-1
               pha 
               <<< 



ushortax       MAC
               SEP #%00110000
               <<<

ushorta        MAC
               SEP %00100000
               <<<

ushortx        MAC
               SEP %00010000
               <<<

ulonga         MAC
               REP %00100000

ulongx         MAC
               REP %00010000

ulongax        MAC
               REP %00110000
               <<<



title_ntp_loc   adrl   #$00100000
main_ntp1_loc   adrl   #$00140000
main_ntp2_loc   adrl   #$001E0000 



apply_all_patches


:set_txt        lda #$90
                stal $00c022

:disable_shr          

                ldal $e1c029
                and #%0011 1111
                stal $E1C029
                  
         
                >>> SHORTAX
             



:getkey         
                ldal $E0C000
                BPL :apply_patches
                stal $E0C010
                cmp #"q"
                beq no_ntp
                cmp #"Q"
                beq no_ntp




:apply_patches

                >>> SHORTAX
                jsr patch_set_80
              ;  jsl loc_set_80

                jsr patch_quit
                jsr patch_jmp_table
                jsr patch_VBL
                jsr patch_monster_move
                jsr patch_lit_fuse
                jsr patch_shoot_gun
                jsr patch_collision
                jsr patch_explosion
                jsr patch_c030
                jsr patch_machette
                jsr patch_machetteD
                jsr patch_step
                jsr patch_step2 ; run
                jsr patch_jump
                jsr patch_bigshot ; shot a big enemy?
                jsr patch_oof ; player hurt by monster
                jsr patch_patch_rwts
                jsr patch_patch_keybd
                jsr patch_helpscrn
                jsr patch_titletext
                jsr patch_menu2_text
          ;      jsr patch_bitten
                jsr patch_block
                jsr patch_stream
                jsr patch_deadkey
                jsr patch_deadkeyjsr
                jsr patch_stoleidol
                jsr patch_fall_vbl
                jsr patch_monsterkill
             ;   jsr patch_junglewalk
                jsr INITRAND


                ldal $e0c02f ; seed rnd
                stal seed

              
                jsr patch_ending





                >>> SHORTAX

                  >>> emu8AX

                
exit_patcher 




                LDA #0
                phb
                plb
                rtl

no_ntp
                ; >>> emu8AX
                ; jsr patch_VBL
                ; >>> full16AX
                ; lda #0
                ; jsl $0f0006
                ; >>> emu8AX
                bra exit_patcher



* (New) Strategy:
* Game runs in emulation mode (seemingly required at least for CFFA3K to work)
* Disable interrupts before jumping to higher bank for sound routines (ensures an interrupt can not fire 
* while in emulation mode in a higher bank, which would equal certain destruction)
* Once in higher bank, disable emulation mode, THEN enable interrupts
* (Do higher bank sound stuff)
* Jump back to game, and re-enable emulation mode (so takes a 6 byte patch instead of 4)


vcounter = #140
vcounterH = #160

temp            db 0

bytes_patch_VBL  db  oJMP, <jmp_vbl, >jmp_vbl ;, oRTS
loc_patch_VBL   equ $6F99  ; $1965
patch_VBL       >>> patch_bytes2, bytes_patch_VBL;loc_patch_VBL; #3



wait_VBL     
                
                >>> push_axy_s



                clc
                xce
                >>> ushortax
                lda #0
                pha
                plb
                cli    ; ONLY allow (sound) interrupts during frame wait


             ;   lda #$F0
             ;   stal $0008D0  ; DEBUG - force have idol


]wait1
                ldal $e0C019
                bmi ]wait1

]wait2
                ldal $e0C019
                bpl ]wait2


                jsr ambient
                lda #0
                pha
                plb
                >>> ushortax
    
]wait3
                ldal $e0C019
                bmi ]wait3

]wait4
                ldal $e0C019
                bpl ]wait4
               

                >>> pull_axy_s

                lda #0
                pha
                plb 
              
                >>> SHORTAX

                cli
                 jmpl jmp_vbl+5
              
             ;   jmpl $00196B
                 jmpl $006F96
             
                       




bytes_set_80      db   oJSR, #$00, #$C3, oRTL
loc_set_80        equ  $00B500
patch_set_80      >>> patch_bytes2, bytes_set_80; loc_set_80; #4


bytes_fall_vbl    db  oJMP, <jmp_fall_vbl, >jmp_fall_vbl
loc_fall_vbl      equ $16DC
patch_fall_vbl    >>> patch_bytes2, bytes_fall_vbl; loc_fall_vbl; #3

fall_tmp       db   0 
fall_vbl 
                
               
                clc
                xce
                >>> ushortax
                cli
                >>> push_axy_s

]wait3
                ldal $e0C019
                bmi ]wait3

* ]wait4
*                 ldal $e0C019
*                 bpl ]wait4

exit_fall_vbl
                  >>> pull_axy_s
                  ldal $0009C2
                  sta fall_tmp
                  bit fall_tmp
                 
                  jmpl jmp_fall_vbl + 5



bytes_monster_move db  oJMP, <jmp_monster_move, >jmp_monster_move
loc_monster_move   equ  $0CF4
patch_monster_move  >>> patch_bytes2, bytes_monster_move; loc_monster_move; #3

exit_monster_move         ; replace instructions, jump back to next actual instruction


                >>> ushortax
                lda #0
                pha
                plb
              
                >>> pull_axy_s
               
               
                ldal $0008F5   ; (lda OPNUM)
                tax
                ldal $000e30,X   ; (LDA LEVOP,X)
                tay
                 

                jmpl jmp_monster_move+5

                jmpl $000CF8   ; was 0CFA

bytes_patch_rwts db  oJMP,  <jmp_patch_rwts, >jmp_patch_rwts
loc_patch_rwts   equ $03D9
patch_patch_rwts >>> patch_bytes2, bytes_patch_rwts; loc_patch_rwts; #3


patch_rwts    ; be sure to be in emulation mode with no interrupts when aztec's RWTS is called

                sei
                >>> emu8AX  
              
                jmp $B7B5  ; original destination of $00 03D9



                



patch_c030
                ; explosion "BANG"
                lda #$EA
                stal $005312
                stal $005313
                stal $005314 

                ; ??
                stal $001135
                stal $001136
                stal $001137

                stal $00030C
                stal $00030D
                stal $00030E

                rts

; crude patch for keyboard routine to turn lower case letters to caps
bytes_patch_keybd db oJMP, <jmp_patch_keybd, >jmp_patch_keybd
loc_patch_keybd   equ $1057 
patch_patch_keybd >>> patch_bytes2, bytes_patch_keybd; loc_patch_keybd; #3
; this one stays in bank 0 


; force use of return to exit from death  (thanks qkumba i'll do it your way)
bytes_deadkey    db $20, $00, $B4
loc_patch_deadkey equ $656B
patch_deadkey    >>> patch_bytes2, bytes_deadkey; loc_patch_deadkey; #3

bytes_deadkeyjsr db $AD, $00, $C0, $10, $FB, $C9, $8D, $D0, $F7, $A9, $8D, $60
loc_patch_deadkeyjsr equ $B400
patch_deadkeyjsr >>> patch_bytes2, bytes_deadkeyjsr; loc_patch_deadkeyjsr; #12

;old
; 656B: LDA $C000	AD 00 C0
; 656E: CMP #$8D   C9 8D   (8D= return)
; 6570: BNE $656B  D0 F9  

;new
; 656B: 20 59 01 JSR $0159

; 159: AD 00 C0 10 FB C9 8D D0 F7 A9 8D 60
; LDA $C000
; BPL $0159
; CMP #$8D 
; BNE $0159
; LDA #$8D
; RTS 


bytes_lit_fuse  db   oJMP, <jmp_lit_fuse, >jmp_lit_fuse
loc_lit_fuse    equ  $53DF
patch_lit_fuse  >>> patch_bytes4, bytes_lit_fuse;loc_lit_fuse

exit_lit_fuse                 ; replace instructions, jump back to next actual instruction

                lda #0
                pha
                plb
                >>> pull_axy_s
                lda  #$80
                stal $0008E4
            
                jmpl jmp_lit_fuse + 5



;bytes_shoot_gun  db   oJMPL, <snd_shoot_gun, >snd_shoot_gun, #^snd_shoot_gun, oCLI
bytes_shoot_gun  db   oJMP, <jmp_shoot_gun, >jmp_shoot_gun, 
loc_shoot_gun    equ  $1413
patch_shoot_gun  >>> patch_bytes2, bytes_shoot_gun;loc_shoot_gun; #3

; replace instructions, restore registers
exit_shoot_gun

                lda #0
                pha
                plb
                >>> pull_axy_s
                ldal $0009C3
                stal $0008C3
              
               ;jmpl $001419
                jmpl jmp_shoot_gun + 5


bytes_collision  db  oJMPL, <snd_collision, >snd_collision, #^snd_collision
loc_collision    equ $190D  ; where bells normally sound
patch_collision  >>> patch_bytes4, bytes_collision; loc_collision

exit_collision
               ; sei
               ; >>> emu8AX
                lda #0
                pha
                plb
                >>> pull_axy_s_e
              
                jmpl $001913


bytes_block    db oJMP, <jmp_block, >jmp_block
loc_block      equ $5CC4
patch_block    >>> patch_bytes2, bytes_block; loc_block; #3


exit_block
               >>> ushortax
               lda #0
               pha
               plb
               >>> pull_axy_s
          ;     cli

               ldal $0008CA
               tax
               jmpl jmp_block + 5



bytes_stream   db oJMP, <jmp_stream, >jmp_stream
loc_stream     equ $505C
patch_stream   >>> patch_bytes2, bytes_stream; loc_stream; #3


exit_stream 

               >>> SHORTAX
               lda #0
               pha
               plb
               >>> pull_axy_s_e

               ldal $0008DB
               tay 
               jmpl jmp_stream + 5 ; ($505F)

; bytes_bitten  db oJMP, <jmp_bitten, >jmp_bitten
; loc_bitten    equ $61A7  ; SMALLBITE
; patch_bitten  >>> patch_bytes2, bytes_bitten; loc_bitten; #3


; bitten
;                sei
;                clc 
;                xce
               
;                pha
;                php
               
;                ldal $0009ED  ; (LIVES)
;                dec A
;                stal $0009ED
;                jsr flash_border
;                plp
;                pla
;                jmpl jmp_bitten + 5 
;                ; return to $61AA



bytes_explosion  db  oJMP, <jmp_explosion, >jmp_explosion
loc_explosion    equ $5218  ; EXPLO
patch_explosion  >>> patch_bytes2, bytes_explosion; loc_explosion; #3

exit_explosion

               >>> SHORTAX

                lda #0
                pha
                plb
                >>> pull_axy_s
                ldal $0008EB
                tax
                cpx #$02
              
                jmpl jmp_explosion + 5


bytes_monsterkill db oJMP, <jmp_monsterkill, >jmp_monsterkill
loc_monsterkill   equ $6080
patch_monsterkill >>> patch_bytes2, bytes_monsterkill; loc_monsterkill; #3

exit_monsterkill
                lda #0
                pha
                plb

                >>> pull_axy_s
                pha
                txa
                stal $0008C3
                pla

                jmpl jmp_monsterkill + 5 



bytes_machette  db oJMP, <jmp_machette, >jmp_machette
loc_machette    equ $1309  ; LUN2 lunge
patch_machette  >>> patch_bytes2, bytes_machette;loc_machette; #3



exit_machette

                 lda #0
                 pha
                 plb

                 >>> pull_axy_s_e
                 lda #$46
                 stal $0009F2
               ;  >>> emu8AX
               
                 jmpl $00130E

;bytes_machetteD  db  oJMPL, <snd_machetteD, >snd_machetteD, #^snd_machetteD
bytes_machetteD  db oJMP, <jmp_machetteD, >jmp_machetteD
loc_machetteD    equ $1330  ; downstroke
patch_machetteD  >>> patch_bytes2, bytes_machetteD; loc_machetteD; #3

tempm             db   0
exit_machetteD

                  lda #0
                  pha
                  plb

                 >>> pull_axy_s_e

                 ldal tempm

                 bit $08D1
               
                 bvs :branchB
:branchA         
                 jmpl jmp_machetteD + 5
                ; jmpl $001335  
:branchB        
                 jmpl jmp_machetteD + 10
                ; jmpl $001336

* step (for walking)
;bytes_step  db  oJMPL, <snd_step, >snd_step, #^snd_step
bytes_step   db  oJMP, <jmp_step, >jmp_step
loc_step    equ $10FD   
patch_step  >>> patch_bytes2, bytes_step;loc_step; #3


exit_step

                   lda #0
                   pha
                   plb
                 >>> pull_axy_s
                
                   jmpl jmp_step + 5 
                 ;  jmpl $001105  ; (DECFRAM)


* step2 (for running)
;bytes_step2 db  oJMPL, <snd_step, >snd_step, #^snd_step
bytes_step2 db  oJMP, <jmp_step2, >jmp_step2
loc_step2    equ $1135 ;  
patch_step2 >>> patch_bytes2, bytes_step2;loc_step2; #3


exit_step2


                   lda #0
                   pha
                   plb
                   >>> pull_axy_s
                   ldal $0009C5
                   dec A 
                   stal $0009C5
                
                   jmpl jmp_step2 + 5

                 ;  jmpl $00113B  ; (DECFRAM)


* jump
;bytes_jump  db  oJMPL, <snd_jump, >snd_jump, #^snd_jump
bytes_jump  db  oJMP, <jmp_jump, >jmp_jump
loc_jump    equ $1149 ;  
;patch_jump  >>> patch_bytes4, bytes_jump;loc_jump
patch_jump  >>> patch_bytes2, bytes_jump; loc_jump; #3


exit_jump     

                   lda #0
                   pha
                   plb

                 >>> pull_axy_s
                 
                 jmpl jmp_jump + 5
                               
              ;   jmpl $001159



* bigshot - big monster shot
bytes_bigshot  db  oJMPL, <snd_bigshot, >snd_bigshot, #^snd_bigshot
loc_bigshot    equ $6065 ;  
patch_bigshot  >>> patch_bytes4, bytes_bigshot;loc_bigshot



exit_bigshot
                ;sei
                ;>>> emu8AX
                  ldal $0008F5     ; load monster type?
                  stal $040001


                  lda #0
                  pha
                  plb
                  >>> pull_axy_s
                  lda #$80
                  stal $000E80,X
                  
                  jmpl $00606A


* oof - player hit by foe
bytes_oof  db  oJMP, <jmp_oof, >jmp_oof
loc_oof    equ $619C ;  
patch_oof  >>> patch_bytes2, bytes_oof; loc_oof; #3


exit_oof

                  >>> SHORTAX

                  ldal $0008F5     ; load monster type?
                  stal $040000

                  lda #0
                  pha
                  plb 
                  >>> pull_axy_s_e
                  ldal $0008FC
                  cmp #$F
                  
                  jmpl jmp_oof + 5
                  jmpl $0061A1
                  


* helpscreen
bytes_helpscrn  db oJMP, <jmp_helpscrn, >jmp_helpscrn
loc_helpscrn    equ $5600 ; HELPER in source
patch_helpscrn  >>> patch_bytes2, bytes_helpscrn; loc_helpscrn; #3

exit_helpscrn
                   >>> SHORTAX
                   lda #0
                   pha
                   plb

                 ;  >>> pull_axy_s_e  

                   jmpl jmp_helpscrn + 5              


* titletext - opening walls of text
bytes_titletext  db oJMP, <jmp_titletext, >jmp_titletext
loc_titletext   equ $1B00 ; OVERSEER (COLDSTART) in source
patch_titletext  >>> patch_bytes2, bytes_titletext; loc_titletext; #3

exit_titletext
                   >>> SHORTAX
                   lda #0
                   pha
                   plb

                 ;  >>> pull_axy_s_e  

                   jmpl jmp_titletext + 5   

* enable 80col
bytes_pr3      db oJMP, <jmp_pr3, >jmp_pr3
loc_pr3       


bytes_stoleidol  db oJMP, <jmp_stoleidol, >jmp_stoleidol, oNOP, oNOP, oNOP, oNOP, oNOP, oNOP, oNOP, oNOP
loc_stoleidol    equ $6547 
patch_stoleidol  >>> patch_bytes2, bytes_stoleidol; loc_stoleidol; #11

exit_stoleidol
                  >>> ushortax
                  lda #0
                  pha
                  plb
                  >>> pull_axy_s

                  jmpl jmp_stoleidol + 10


bytes_junglewalk db oJMP, <jmp_junglewalk, >jmp_junglewalk
loc_junglewalk   equ $1B50
patch_junglewalk >>> patch_bytes2, bytes_junglewalk; loc_junglewalk; #3


exit_junglewalk
                 >>> ushortax
                 lda #0
                 pha
                 plb
                 >>> pull_axy_s
                 cli

                 lda #$19
                 ldx #0
                 jmpl jmp_junglewalk + 5

bytes_quit  db  oJMPL, <game_quit, >game_quit, #^game_quit
loc_quit    equ $91E0 ;  
patch_quit  >>> patch_bytes2, bytes_quit; loc_quit; #4


* menu2_text - New game or Repeat last game menu
bytes_menu2_text  db oJMP, <jmp_menu2_text, >jmp_menu2_text
loc_menu2_text   equ $6577 ; OVERSEER (COLDSTART) in source
patch_menu2_text  >>> patch_bytes2, bytes_menu2_text; loc_menu2_text; #3

exit_menu2_text
                   >>> SHORTAX
                   lda #0
                   pha
                   plb


                 ;  >>> pull_axy_s_e  

                   jmpl jmp_menu2_text + 5




game_quit
                  ; jmpl $00C700  ; original quit
                  jsr prodos_restore
                  
                  lda #0
                  pha
                  plb
                  
               
               ;   jmpl $0022e1
    
                   jsr $BF00     ; MLI
                   dfb $65
                   da :QuitParm
                      bcs   :Error
                      brk   $00
:Error                brk   $00

:QuitParm             dfb   4
                      dfb   0
                      da    $0000
                      dfb   0
                      da    $0000



prodos_restore
                ldx #0
]loop           ldal prodos_bf,X
                stal $00BF00,X
                inx 
                bne ]loop
                rts


prodos_bf
                 db $4C, $B7, $BF, $4C, $9E, $FC, $4C, $42, $D7, $4C, $0C, $E0, $4C, $D5, $DF, $00
                 db $A3, $DE, $A3, $DE, $A3, $DE, $A3, $DE, $A3, $DE, $0A, $C5, $00, $D0, $0A, $C7
                 db $A3, $DE, $A3, $DE, $A3, $DE, $00, $FF, $A3, $DE, $0A, $C5, $00, $D0, $0A, $C7
                 db $70, $06, $E0, $60, $DB, $5B, $F1, $71, $BF, $00, $00, $00, $00, $00, $00, $00
                 db $00, $28, $43, $29, $41, $50, $50, $4C, $45, $20, $20, $08, $78, $4C, $B7, $BF
                 db $8D, $8B, $C0, $4C, $D8, $FF, $00, $00, $CF, $00, $00, $00, $00, $00, $00, $00
                 db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $01
                 db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00
                 db $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $01, $00, $00
                 db $B6, $2E, $2D, $06, $07, $00, $00, $00, $B3, $FE, $00, $55, $FA, $12, $0C, $4C
                 db $4D, $00, $E0, $F0, $05, $8D, $82, $C0, $D0, $0B, $AD, $F5, $BF, $4D, $00, $D0
                 db $F0, $03, $AD, $83, $C0, $68, $40, $08, $78, $38, $6E, $9B, $BF, $8E, $9E, $BF
                 db $AE, $00, $E0, $AD, $00, $D0, $2C, $8B, $C0, $2C, $8B, $C0, $28, $4C, $00, $DE
                 db $AD, $8D, $BF, $F0, $0D, $30, $08, $4A, $90, $0D, $AD, $81, $C0, $B0, $08, $AD
                 db $83, $C0, $A9, $01, $8D, $8D, $BF, $AD, $88, $BF, $40, $2C, $8B, $C0, $2C, $8B
                 db $C0, $4C, $3A, $DF, $4C, $6F, $00, $00, $00, $00, $04, $00, $00, $05, $00, $24



* ending (patch after game ends... restore interrupts)
bytes_ending db  oJMPL, <ending_patch, >ending_patch, #^ending_patch
loc_ending    equ $5686 ;  
patch_ending >>> patch_bytes4, bytes_ending;loc_ending


ending_patch 
                  clc     ; need to go to native mode so interrupt can return back to non 0 bank
                  xce
                  cli

               ;   >>> emu8AX

                  stal $0008ea
                  lda #$0C

                  jmpl $00568B



;            org $9AD0
; $9AD0
jmp_loc        equ  $00B500
patch_jmp_table
                  >>> LONGAX

                  ldx #0
]loop             ldal pjmp_table1,X
                  stal jmp_loc,X
                  inx
                  inx
                  cpx #102     ; 101 bytes of pjmp table 1
                  bne ]loop

                  ldx #0
]loop             ldal pjmp_table2,X
                  stal jmp_loc+$100,X
                  inx
                  inx
                  cpx #150    ; apprx 16 routines
                  bne ]loop


                  >>> SHORTAX
              
                  rts


pjmp_table1
pjmp_vbl          db  oSEI, oJMPL, <wait_VBL, >wait_VBL, #^wait_VBL, oSEC, oXCE, oJMP, $96, $6F 
pjmp_step         db  oSEI, oJMPL, <snd_step, >snd_step, #^snd_step, oSEC, oXCE, oJMP, $05, $11 
pjmp_step2        db  oSEI, oJMPL, <snd_step, >snd_step, #^snd_step, oSEC, oXCE, oJMP, $3B, $11 
pjmp_jump         db  oSEI, oJMPL, <snd_jump, >snd_jump, #^snd_jump, oSEC, oXCE, oJMP, $59, $11
pjmp_monster_move db  oSEI, oJMPL, <monster_move_sound, >monster_move_sound, #^monster_move_sound, oSEC, oXCE, oJMP, $F8, $0C
pjmp_machette     db  oSEI, oJMPL, <snd_machette, >snd_machette, #^snd_machette, oSEC, oXCE, oJMP, $0E, $13               
pjmp_machetteD    db  oSEI, oJMPL, <snd_machetteD, >snd_machetteD, #^snd_machetteD, oSEC, oXCE, oJMP, $35, $13, oSEC, oXCE, oJMP, $36, $13 
pjmp_oof          db  oSEI, oJMPL, <snd_oof, >snd_oof, #^snd_oof, oSEC, oXCE, oJMP, $A1, $61
pjmp_shoot_gun    db  oSEI, oJMPL, <snd_shoot_gun, >snd_shoot_gun, #^snd_shoot_gun, oSEC, oXCE, oJMP, $19, $14
pjmp_patch_rwts   db  oSEI, oSEC, oXCE, oJMP, $B5, $B7
**

pjmp_table2
pjmp_helpscrn     db  oSEI, oJMPL, <helpscreen, >helpscreen, #^helpscreen, oSEC, oXCE, oJMP, $05, $56
pjmp_cout         db  oSEI, oSEC, oXCE, oLDAz, $E0, oJSR, $ED, $FD, oCLC, oXCE, oRTL ;$00, $00, oRTL
pjmp_pr3          db  oSEI, oSEC, oXCE, oLDA, $03, oJSR, $95, $FE, oCLC, oXCE, oRTL
pjmp_titletext    db  oSEI, oJMPL, <titletext, >titletext, #^titletext, oSEC, oXCE, oRTS
pjmp_menu2_text   db  oSEI, oJMPL, <menu2_text, >menu2_text, #^menu2_text, oSEC, oXCE,  oRTS
;pjmp_bitten       db  oSEI, oJMPL, <bitten, >bitten, #^bitten, oSEC, oXCE, oJMP, $AA, $61 
pjmp_block        db oSEI, oJMPL, <snd_block, >snd_block, #^snd_block, oSEC, oXCE, oJMP, $C7, $5C
pjmp_stream       db oSEI, oJMPL, <snd_stream, >snd_stream, #^snd_stream, oSEC, oXCE, oJMP, $5F, $50
pjmp_lit_fuse      db oSEI, oJMPL, <snd_lit_fuse, >snd_lit_fuse, #^snd_lit_fuse, oSEC, oXCE, oJMP, $E4, $53
pjmp_stoleidol    db oSEI, oLDA, $0F, oJSR, $30, $1F,  oJMPL, <stoleidol, >stoleidol, #^stoleidol, oSEC, oXCE, oJSR, $A1, $56, oJMP, $4F, $65
pjmp_junglewalk   db oSEI, oJMPL, <snd_junglewalk, >snd_junglewalk, #^snd_junglewalk, oSEC, oXCE, oJMP, $54, $1B
pjmp_explosion    db oSEI, oJMPL, <snd_explosion, >snd_explosion, #^snd_explosion, oSEC, oXCE, oJMP, $1D, $52
pjmp_fall_vbl     db oSEI, oJMPL, <fall_vbl, >fall_vbl, #^fall_vbl, oSEC, oXCE, oJMP, $DF, $16
pjmp_monsterkill  db oSEI, oJMPL, <snd_monsterkill, >snd_monsterkill, #^snd_monsterkill, oSEC, oXCE, oJMP, $83, $60
pjmp_patch_keybd  ; just add this code here for speed in bank 0, no need for jump to 0E
                 lda $c000
                 cmp #$E1
                 bcc :cont
                 sec
                 sbc #$20
:cont            jmp $105A
pplaceholder      db 2
                  db 2,2,2,2,2,2,2,2,2,2,2,3 

          put soundfx.s
          put soundfx_list.s
          put textscreen.s
          put stoleidol.s
          put credits.s
          put credits_text.s
          put flash_border.s
          mx %11
          put ../common/misc2
        ;  put ../common/random
          put random
          put ../common/util_primm
          put ../common/p8util
          use ../Util.Macs



            org $B500
            ; $B500 - $B5A0 free, 160 bytes
            ; 10 bytes per table entry 

jmp_table1
jmp_vbl          db  oSEI, oJMPL, <wait_VBL, >wait_VBL, #^wait_VBL, oSEC, oXCE, oJMP, $96, $6F
jmp_step         db  oSEI, oJMPL, <snd_step, >snd_step, #^snd_step, oSEC, oXCE, oJMP, $05, $11
jmp_step2        db  oSEI, oJMPL, <snd_step, >snd_step, #^snd_step, oSEC, oXCE, oJMP, $3B, $11 
jmp_jump         db  oSEI, oJMPL, <snd_jump, >snd_jump, #^snd_jump, oSEC, oXCE, oJMP, $59, $11
jmp_monster_move db  oSEI, oJMPL, <monster_move_sound, >monster_move_sound, #^monster_move_sound, oSEC, oXCE, oJMP, $F8, $0C
jmp_machette     db  oSEI, oJMPL, <snd_machette, >snd_machette, #^snd_machette, oSEC, oXCE, oJMP, $0E, $13               
jmp_machetteD    db  oSEI, oJMPL, <snd_machetteD, >snd_machetteD, #^snd_machetteD, oSEC, oXCE, oJMP, $35, $13, oSEC, oXCE, oJMP, $36, $13
jmp_oof          db  oSEI, oJMPL, <snd_oof, >snd_oof, #^snd_oof, oSEC, oXCE, oJMP, $A1, $61
jmp_shoot_gun    db  oSEI, oJMPL, <snd_shoot_gun, >snd_shoot_gun, #^snd_shoot_gun, oSEC, oXCE, oJMP, $19, $14
jmp_patch_rwts   db  oSEI, oSEC, oXCE, oJMP, $B5, $B7
**
jmp_table2
          org $B600
         
jmp_helpscrn     db  oSEI, oJMPL, <helpscreen, >helpscreen, #^helpscreen, oSEC, oXCE, oJMP, $05, $56
jmp_cout         db  oSEI, oSEC, oXCE, oLDAz, $E0, oJSR, $ED, $FD, oCLC, oXCE, oRTL ;$00, $00, oRTL  ; calls to bank 0 from hi bank need emulation bit cleared before return... i think
jmp_pr3          db  oSEI, oSEC, oXCE, oLDA, $03, oJSR, $95, $FE, oCLC, oXCE, oRTL
jmp_titletext    db  oSEI, oJMPL, <titletext, >titletext, #^titletext, oSEC, oXCE, oRTS
jmp_menu2_text   db  oSEI, oJMPL, <menu2_text, >menu2_text, #^menu2_text, oSEC, oXCE, oRTS
;jmp_bitten       db  oSEI, oJMPL, <bitten, >bitten, #^bitten, oSEC, oXCE, oJMP, $AA, $61 
jmp_block        db oSEI, oJMPL, <snd_block, >snd_block, #^snd_block, oSEC, oXCE, oJMP, $C7, $5C
jmp_stream       db oSEI, oJMPL, <snd_stream, >snd_stream, #^snd_stream, oSEC, oXCE, oJMP, $5F, $50
jmp_lit_fuse     db oSEI, oJMPL, <snd_lit_fuse, >snd_lit_fuse, #^snd_lit_fuse, oSEC, oXCE, oJMP, $E4, $53
jmp_stoleidol    db oSEI, oLDA, $0F, oJSR, $30, $1F,  oJMPL, <stoleidol, >stoleidol, #^stoleidol, oSEC, oXCE, oJSR, $A1, $56, oJMP, $4A, $65
jmp_junglewalk   db oSEI, oJMPL, <snd_junglewalk, >snd_junglewalk, #^snd_junglewalk, oSEC, oXCE, oJMP, $54, $1B
jmp_explosion    db oSEI, oJMPL, <snd_explosion, >snd_explosion, #^snd_explosion, oSEC, oXCE, oJMP, $1D, $52
jmp_fall_vbl     db oSEI, oJMPL, <fall_vbl, >fall_vbl, #^fall_vbl, oSEC, oXCE, oJMP, $DF, $16
jmp_monsterkill  db oSEI, oJMPL, <snd_monsterkill, >snd_monsterkill, #^snd_monsterkill, oSEC, oXCE, oJMP, $83, $60
jmp_patch_keybd  ; just add this code here for speed in bank 0, no need for jump to $0E
                 lda $c000
                 cmp #$E1
                 bcc :cont
                 sec
                 sbc #$20
:cont            jmp $105A

placeholder      db 2
                 db 2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,2,3 

