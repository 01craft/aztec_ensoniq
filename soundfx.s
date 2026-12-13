
; Size Start of the sound, beginning on this page of Sound RAM
; $100 $00 ; $01
; $200 $00 ; $02
; $400 $00 ; $04
; $800 $00 ; $08
; $1000 $00 ; $10
; $2000 $00 ; $20
; $4000 $00 ; $40
; $8000 $00 ; $80
; $02;$03;$04...$FB;$FC;$FD;$FE;$FF
; $04;$06;$08...$F6;$F8;$FA;$FC;$FE
; $08;$0C;$10...$EC;$F0;$F4;$F8;$FC
; $10;$18;$20...$D8;$E0;$E8;$F0;$F8
; $20;$30;$40...$B0;$C0;$D0;$E0;$F0
; $40;$60;$80 ;$A0;$C0;$E0
; $80;$C0
seed   db   $AA

rand
        lda seed
        beq :doEor
        asl
        beq :noEor ;if the input was $80, skip the EOR
        bcc :noEor
:doEor  eor #$1d
:noEor  sta seed

        rts




smart_stop_music
            
            >>> push_axy_s
            

            ldal $0f0000 + $7B04    ; ntp playing boolean offset
            beq :exit              ; not playing if 0

            >>> full16AX
            lda #0
            jsl $0f0000 + 6

:exit
            >>> pull_axy_s
            rts

            mx %11





freq_nudge1       dw  0      ; for adding random frequency changes to certain sounds 



SOUND_REG_FREQ_LOW      =        #$00
SOUND_REG_FREQ_HIGH     =        #$20
SOUND_REG_VOLUME        =        #$40
SOUND_REG_POINTER       =        #$80
SOUND_REG_CONTROL       =        #$A0
SOUND_REG_SIZE          =        #$C0

SOUND_HALTED            =        1
SOUND_STARTED           =        0

SOUND_MODE_ONE_SHOT     =        #$02
SOUND_MODE_SWAP         =        #$06

SOUND_RIGHT             =        #$10
SOUND_LEFT              =        #$00

SOUND_CONTROL_REG       =    $e0c03c
SOUND_DATA_REG          =    $e0c03d
SOUND_ADDR_LOW          =    $e0c03e
SOUND_ADDR_HIGH         =    $c03f
SOUND_SYSTEM_VOLUME     =    $e100ca

SOUND_SIZE_256  =  #$00
SOUND_SIZE_512  =  #$09
SOUND_SIZE_1024 =  #$12
SOUND_SIZE_2048 =  #$1B
SOUND_SIZE_4096 =  #$24
SOUND_SIZE_8192 =  #$2D 
SOUND_SIZE_16384 = #$36
SOUND_SIZE_32768 = #$3F

playerX = $0009C3   ; (0 - 26)
playerY = $0009C4    ; (0 - ~79?)
SCRATCH1 = $FE
SCRATCH2 = $FF
***********
* for DOC RAM based samples - 2 macros cause Merlin only supports 8 parameters
*
* setup_DOC_sound 
* ]1 = even oscillator  (next odd oscillator is implied, all sounds are 2 osc stereo)
* ]2 = sound freq low   ]3 = sound freq high
* ]4 = even vol  ]5 = odd vol
* ]6 = sound pointer in DOCRAM
* ]7 = sound size 
*
* play_DOC_sound
* ]1 = even oscillator (next odd implied)
* ]2 = even sound reg control parameter ]3 = odd sound reg control parameter
* 

*ex.   >>> setup_DOC_sound #0; #$C0; #$C0; #$F0; SOUND_SIZE_2048; #%0001 0000; #%0000 0010
************
stop_previous_sound MAC

                    >>> ushorta
                    phb
                    lda #0
                    pha
                    plb
                    ldal $E100CA                ; Volume according to the beep
                    and #$0F
                    sta SOUND_CONTROL_REG
:stop_previous_sound
:busy 		        lda SOUND_CONTROL_REG
 		              bmi :busy
                    lda SOUND_REG_CONTROL + ]1                        
                    sta SOUND_ADDR_LOW
                    lda #%0000 0011
                    sta SOUND_DATA_REG
                    inc SOUND_ADDR_LOW
                    sta SOUND_DATA_REG
                    plb
                    <<<

setup_DOC_sound     MAC 

                    phb                         ; gotta store data bank & chat it to db 0
                    lda #0
                    pha
                    plb

                    lda SOUND_REG_FREQ_LOW + ]1   
                    sta SOUND_ADDR_LOW 
                    lda ]2                      ; frequency (low byte)
                    sta SOUND_DATA_REG
                    inc SOUND_ADDR_LOW          
                    sta SOUND_DATA_REG            
                    lda SOUND_REG_FREQ_HIGH + ]1   
                    sta SOUND_ADDR_LOW
                    lda ]3                      ; frequency (high byte)
                    sta SOUND_DATA_REG
                    inc SOUND_ADDR_LOW
                    sta SOUND_DATA_REG
                    lda SOUND_REG_VOLUME + ]1     
                    sta SOUND_ADDR_LOW 
                    ldal ]4                      ; VOL 1                    
                    sta SOUND_DATA_REG
                    inc SOUND_ADDR_LOW
                    ldal ]5                      ; VOL 2
                    sta SOUND_DATA_REG
                    lda SOUND_REG_POINTER + ]1    
                    sta SOUND_ADDR_LOW
                    lda ]6                      ; for sound at $n000
                    sta SOUND_DATA_REG
                    inc SOUND_ADDR_LOW
                    sta SOUND_DATA_REG

                    lda SOUND_REG_SIZE + ]1       
                    sta SOUND_ADDR_LOW
                    lda ]7                      ; size of sample
                    sta SOUND_DATA_REG
                    inc SOUND_ADDR_LOW
                    sta SOUND_DATA_REG
                    <<<

play_DOC_sound      MAC
                    lda SOUND_REG_CONTROL + ]1    
                    sta SOUND_ADDR_LOW    
                    lda ]2                 
                    sta SOUND_DATA_REG   
                    inc SOUND_ADDR_LOW   
                    lda ]3             
                    sta SOUND_DATA_REG   

                    plb                   ; pull data bank we were called from            
                    <<<



******************** DOC RAM SOUNDS ***************************


p1_pan_L            db       0
p1_pan_R            db       0
p2_pan_L            db       0
p2_pan_R            db       0

sound_player_step1     ; osc 08 + 09
               ;     >>> stop_previous_sound, #8
                    jsr set_player_vol
                    >>> setup_DOC_sound, #8; #$60; #$01; sound1_vol_R; sound1_vol_L; #$A0; SOUND_SIZE_4096
                   ; >>> setup_DOC_sound, #8; #$60; #$01; #$DD; #$DD; #$A0; SOUND_SIZE_4096
                    >>> play_DOC_sound,  #8; #%0001 0010; #%0000 0010
                    
                    rts

sound_player_step2     ; osc 08 + 09
                ;    >>> stop_previous_sound, #8
                    jsr set_player_vol
                    >>> setup_DOC_sound, #8; #$60; #$01; sound1_vol_R; sound1_vol_L; #$C0; SOUND_SIZE_4096
                    >>> play_DOC_sound,  #8; #%0001 0010; #%0000 0010

                    rts




sound_bump_vol_1    db     255
sound_bump_vol_2    db     255
sound_bump          ; OSC 10 + 11
                    >>> setup_DOC_sound, #10; #$FF; #$00; sound_bump_vol_1; sound_bump_vol_2; #$D8; SOUND_SIZE_1024
                    >>> play_DOC_sound,  #10; #%0001 0010; #%0000 0010
                    rts



sound_fuse_vol_1    db     $FF
sound_fuse_vol_2    db     $FF 
snd_lit_fuse          ; OSC 6 + 7   - continuous until stopped
                    phk
                    plb

                    jsr set_player_vol
                    >>> push_axy_s
                    >>> setup_DOC_sound, #6; #$C0; #$00; player_sound_L; player_sound_R; #$F0; SOUND_SIZE_2048
                    >>> play_DOC_sound,  #6; #%0001 0000; #%0000 0000
                    jmp exit_lit_fuse





************** NTP+ Streaming Sounds 
stream_total_oscs = #21
stream_slots   =  #7
stream_buffers    db    $e0,$e2,$e4,$e6,$e8,$ea,$ec      ; $e0,$e2,$e4,$e6,$e8,$ea
stream_osc        db    #10,#13,#16,#19,#22,#25,#28
stream_index      db    0


stream_select      ; choose next oscillator/buffer for streamed sound
                   ; puts buffer/osc slot in X
                   
                   phk
                   plb
                   

                   inc stream_index
                   lda stream_index
                   cmp stream_slots
                   bcc :cont
                   stz stream_index
                   lda stream_index
:cont             
                   tax
                   rts

streamsound        EQU   NinjaTrackerPlus + 24
; streamsound
; Streams a sound from memory through DOC ram. Can be used to play sound effects alongside music.
; input: X=address low, Y=address high of pointer to data structure (see below)
; output: -
;
; data structure
; 4 bytes pointer to sample in ram
; 4 bytes length of sample in ram
; 2 bytes freq to play
; 1 byte page of a 512 byte buffer in sound ram (the page has to be aligned on a 512 byte boundary, like $00 or $02 or $04 etc.)
; 1 byte first oscillator to use (0-29) (the first one is used for streaming purposes, the next play the sound)
; 1 byte number of playing oscillators (1-30)
; for each playing osc:
; 1 byte volume (0-255)
; 1 byte channel (0-7 placed in the upper 4 bits, example: $00 for left, $10 for right)
;                       jmp streamsound
;NTPstreamsound          =   NinjaTrackerPlus+24
; BASIC PLAYER - loads songs at $10/0000


extra_sound_streamer  MAC   ; ]1 = struct address  ]2 = first oscillator

                  
                   ; SMC sound structures to play with next stream buffer/osc
                   php
                   >>> ushortax
                   mx %11
                   lda ]2   ; forced buffer location
                   sta ]1+10
                   lda ]3     ; forced osc
                   sta ]1+11

                   >>> ulongax
                   mx %00
                   ldx #]1
                   ldy #^]1
                   jsl $0f0018 ;streamsound
                   ;>>> SHORTAX
                   plp
                   >>> SHORTAX
                   <<<    

round_robin_streamer   MAC   ; ]1 = struct address
             
                   ; SMC sound structures to play with next stream buffer/osc
                   php
                   >>> ushortax
                   mx %11
                   jsr stream_select
                   lda stream_buffers,X
                   sta ]1+10
                   lda stream_osc,X
                   sta ]1+11

                   >>> full16AX
                   mx %00
                   ldx #]1
                   ldy #^]1
                   jsl $0f0018 ;streamsound
                   plp
                   >>> SHORTAX
                   mx %11
                   <<<    




stop_all_osc_reg       db        0
stop_all_streaming_sound
                    >>> SHORTAX
                    
                    ldal $E100CA
                    and #$0F
                    sta SOUND_CONTROL_REG
                    lda SOUND_REG_CONTROL
                    clc
                    adc stream_osc         ; first oscillator in list of streaming oscs
                    sta stop_all_osc_reg
                    ldx stream_total_oscs  ; total # of oscillators used for streaming
]loop
:busy               lda SOUND_CONTROL_REG
                    bmi :busy
                    lda stop_all_osc_reg
                    sta SOUND_ADDR_LOW
                    lda #3                  ; halt osc bits
                    sta SOUND_DATA_REG
                    inc SOUND_ADDR_LOW
                    sta SOUND_DATA_REG
                    inc stop_all_osc_reg
                    dex
                    bne ]loop
                   
                    
                    rts


sound_dispatch

* read movement of each monster
* if location is onscreen, use horizontal position to set pan (left/right osc vol) of monster move sound
* OR randomly use monster growl sound if they have one
* if location is offscreen, use another table to determine if monster is 1 screen off to left or right and use low vol hard panned sound
* use MSEQ (until better method is found) ( Monster# X 8 ) is first frame of that monster
* use this to choose which individual monster is in which slot 

* if player is attacked (hit), use similar technique to trigger attack sound

* 31 = trex
* 28 = crocodile
* 60 = scorpion
* 67 = jaguar
* 6c = cobra
* 2e = small spider 
* 2b = big spider
* 64 = small snake
* 5c = moving floor?
* 0c = aztec warrior (no blowdart)
* 08 = aztec blowdart warrior
* 27 = plant trap head, 36 = plant body


monster_type 
mt0    = 64   ; small snake
mt1    = 2e   ; small spider
mt2    = 60   ; scorpion
mt3    = 6c   ; cobra
mt4    = 2b   ; big spider
mt5    = 67   ; jaguar
mt6    = 28   ; crocodile
mt7    = 31   ; t-rex
mt8    = 0c   ; aztec warrior
mt9    = 08   ; aztec blowdart warrior 
mt10   = 5c   ; moving floor
mt11   = 27   ; plant trap head
mt12   = 36   ; plant trap body
mt13   = FF   ; plant trap tentacle
mt14   = FF   ; plant trap tentacle



monster_max_vols db #200,#175,#175,#180,#200,#225,#220,#225,#200,#200,#160,#150,#150,#150,#150
vol_small_snake = 200
vol_small_spider = 175
vol_scorpion = 175
vol_cobra = 180
vol_big_spider = 200
vol_jaguar = 225
vol_crocodile = 220
vol_trex = 225
vol_aztec_warrior = 200
vol_aztec_blowdart = 200
vol_plant_trap = 160
vol_moving_floor = 150






sound_struct
snd_pointer            adrl 0000 0000
snd_size               adrl 0000 0000
snd_freq               dw $0000
:buffer                db $00
:stream_osc            db 00
:play_osc              db 2
sound1_vol_R            db $A0
:osc1_ch               db $00
sound1_vol_L            db $A0 
:osc2_ch               db $10 

                       adrl $0010 12DC ; 00/987B : DC 12 10 00 

sound_struct_2
:snd_pointer            adrl 0000 0000
:snd_size               adrl 0000 0000
:snd_freq               dw $0000
:buffer                db $00
:stream_osc            db 00
:play_osc              db 2
sound2_vol_R           db $A0
osc1_ch_2              db $00
sound2_vol_L           db $A0 
osc2_ch_2              db $10 

sound_struct_3
:snd_pointer            adrl 0000 0000
:snd_size               adrl 0000 0000
:snd_freq               dw $0000
:buffer                db $00
:stream_osc            db 00
:play_osc              db 2
sound3_vol_R           db $A0
osc1_ch_3              db $00
sound3_vol_L           db $A0 
osc2_ch_3              db $10 



set_sound_struct       MAC
                       phk
                       plb
                       php
                       >>> ulongax
                       ldx monster_struct_offset
                       lda ]2 
                       sta ]1 + 2
                       lda ]3 
                       sta ]1 
                       lda ]4     ; length
                       sta ]1 + 4
                       lda ]5    ; pitch
                       sta ]1 + 8
                       plp
                       >>> ushortax
                       <<<
                  ; ex:     >>> play_snd_monsters, sound_struct; #$0014; #$6e3f; #14272; #$00E0

set_sound_struct_vp    MAC      ; variable pitch version
                       phk
                       plb
                       php
                       >>> ulongax
                       ldx monster_struct_offset
                       lda ]2 
                       sta ]1 + 2
                       lda ]3 
                       sta ]1 
                       lda ]4     ; length
                       sta ]1 + 4
                       lda ]5    ; pitch
                       adc ]6
                       sta ]1 + 8
                       plp
                       >>> ushortax
                       
                       <<<
; ex:     >>> play_snd_monsters, sound_struct; #$0014; #$6e3f; #14272; #$00E0; #$0030  (add $0030 to pitch)




startbank1 = #$00140000 ; main_ntp1_loc ; #$00100000      ; current hard coded RAM bank where we load the ntp file
startbank2 = #$001E0000 ;main_ntp2_loc ; #$00180000

*----------Monster sound play routines 

 = 200

monster_vol      db     0
vol_tmp          db     0

monster_move_sound

                        >>> push_axy_s

                        clc
                        xce
                        >>> ushortax
                        mx %11

                        cli

                        phk
                        plb

                        

                      ;  jsr INITRAND                    
detect_type 
                        ldal $0008F5 ; OPNUM 
                        sta my_opnum

            ; determine type of monster in current opponent slot                        
                        lda my_opnum
                        asl
                        asl
                        asl
                        tax
                        ldal $000F20,X ; MSEQ0 table - load 1st sprite byte of monster in question                        

                        ldy #14
]loop                                
                        cmp monster_types,Y
                        beq :found
                        dey
                        beq :go_exit_move_sound
                        bra ]loop

:go_exit_move_sound     jmp exit_move_sound         

:found                  sty my_monster_type

check_move_count        ; use a counter to prevent monster from sounding every single frame
                        ldx my_opnum
                        inc monster_counts,X       ; inc individual opponent counter
                        lda monster_counts,X 
                        cmp monster_type_count,Y   ; compare to specific monster type's movement counter
                        bcs :count_exceeded
                        jmp exit_move_sound
:count_exceeded
                        stz monster_counts,X

                        ldal $000EE0,X ; XOLD value - monster location
                        sta monster_xpos

                        lda monster_max_vols,y
                        sta monster_vol

pan_decide              ; 0 --< 23 <-- 46 $10 = middle, $26 = right border,  $0 = left border

                        lda monster_xpos
                        adc #6
                        sta monster_xpos   ; adjusted to be from 0 - 46

                        bmi :offscreen_left
                        cmp #46
                        bcs :offscreen_right

:onscreen_left          
                        lda monster_vol
                        sbc monster_xpos
                        ; sbc monster_xpos
                        sta sound1_vol_L
:onscreen_right
                        lda #46
                        sbc monster_xpos
                        sta vol_tmp
                        lda monster_vol
                        sbc vol_tmp
                        sta sound1_vol_R

                        bra :exit_pan                      


:offscreen_left         
                        lda #255
                        sbc monster_xpos
                        sta vol_tmp
                        lda monster_vol
                        sbc vol_tmp
                       ; lsr 
                        sta sound1_vol_L
                        lda #0
                        sta sound1_vol_R
                        bra :exit_pan
:offscreen_right
                        lda #0
                        sta sound1_vol_L
                        lda monster_vol
                        sbc monster_xpos
                       ; lsr
                        sta sound1_vol_R

:exit_pan
                   
sound_decide
                        >>> LONGAX

                  
                        lda my_monster_type
                        asl                   ; * 64 to reach table offset
                        asl
                        asl
                        asl
                        asl
                        asl
                        sta monster_struct_offset

                        bra :cont 
                        ; ; ----------  for debugging, to isolate certain monsters
                        lda my_monster_type
                        cmp #6
                        beq :cont
                        cmp #7
                        beq :cont
                        cmp #3
                        beq :cont
                        cmp #8
                        beq :cont
                        cmp #13
                        beq :cont
                        cmp #14
                        beq :cont
                        ; ;------------------------

                         jmp exit_move_sound

:cont
                      
; snd_small_snake 

;                         >>> set_sound_struct, sound_struct; #^snd_pntr_cobra_move2; #<snd_pntr_cobra_move2; #snd_len_cobra_move2; #$00F0
;                         >>> round_robin_streamer, sound_struct
; :go_exit_move_sound     jmp exit_move_sound

move_types   
                        ; jmp :normal_move    ; debug, skip randoms
:random_sound
:random_check1 
                        rep #$30
                        mx %00
                        lda monster_struct_offset
                        clc
                        adc #41
                        tax
                        >>> SHORTM
                        lda monster_snd_struct,X
                        sta SCRATCH1
                        >>> SHORTX
                        mx %11

                        jsr RANDOM
                       ; lda R1
                        cmp SCRATCH1
                        bcs :random_check2
                        clc
                        >>> LONGAX
                        lda monster_struct_offset
                        clc
                        adc #8
                        sta monster_struct_offset
                        ;tax
                        ;sta monster_struct_offset
                        jmp :play_sound

:random_check2
                        jmp :normal_move ; DEBUG

                        rep #$30
                        mx %00
                        lda monster_struct_offset
                        clc
                        adc #42
                        tax
                        >>> SHORTM
                        lda monster_snd_struct,X
                        sta SCRATCH1 
                        >>> SHORTX   

                        jsr RANDOM
                       ; lda R1
                        cmp SCRATCH1
                        bcs :normal_move
                        clc
                        >>> LONGAX
                        lda monster_struct_offset
                        clc
                        adc #16
                      ;  tax
                        sta monster_struct_offset
                        jmp :play_sound


:normal_move 

                        ; >>> set_sound_struct, sound_struct; #^snd_pntr_trex_move1; #<snd_pntr_trex_move1; #snd_len_trex_move1; #$00D0
                        rep #$30
                        mx %00
                        ; lda my_monster_type
                        ; asl
                        ; asl
                        ; asl
                        ; asl
                        ; asl
                        ; asl 
                        
                        ; sta monster_struct_offset
                        lda monster_struct_offset
                        clc
                        adc #40 
                        tax
                        >>> SHORTM
                        lda monster_snd_struct,X
                        sta SCRATCH1
                        >>> SHORTX
                        jsr RANDOM
                        cmp SCRATCH1
                        bcs exit_move_sound
                        >>> LONGAX
                        lda monster_struct_offset
                        
                        


:play_sound
                        >>> set_sound_struct, sound_struct; monster_snd_struct,X; monster_snd_struct+2,X; monster_snd_struct+4,X; monster_snd_struct+6,X
                        >>> round_robin_streamer, sound_struct

                       

exit_move_sound
                        >>> SHORTAX
                        mx %11
                        SEP   %00110000 
                        jmp exit_monster_move



; mt0    = 64   ; small snake
; mt1    = 2e   ; small spider
; mt2    = 60   ; scorpion
; mt3    = 6c   ; cobra
; mt4    = 2b   ; big spider
; mt5    = 67   ; jaguar
; mt6    = 28   ; crocodile
; mt7    = 31   ; t-rex
; mt8    = 0c   ; aztec warrior
; mt9    = 08   ; aztec blowdart warrior 
; mt10   = 5c   ; moving floor
; mt11   = 27   ; plant trap head
; mt12   = 36   ; plant trap body
; mt13   = FF   ; plant trap tentacle
; mt14   = FF   ; plant trap tentacle


monster_snd_struct      ; 64 byte blocks (5 rows of 4 words each, + 16 bytes)
                        ; move1 sound pointer, length, pitch...
                        ; move2 sound (can be repeated for monsters with fewer sounds, or using a different length or pointer offset)
                        ; move3 sound
                        ; attack sound (hurts player)
                        ; hurt sound   (player hurts it)
                        ; change ouf of 256 for move1  (offset 40)
                        ; chance out of 256 for move2  (offset 41)
                        ; chance out of 256 for move3  (offset 42)
                        ; frame that move1 should go with - 0 for any (offset 43)
                        ; frame that move2 should go with - 0 for any (offset 44)
                        ; frame that move3 should go with - 0 for any (offset 45)
* 0 snake
                   dw   #^snd_pntr_cobra_move1, #<snd_pntr_cobra_move1, #snd_len_cobra_move1, $00D0
                   dw   #^snd_pntr_cobra_move2, #<snd_pntr_cobra_move2, #snd_len_cobra_move2, $00D0
                   dw   #^snd_pntr_cobra_move1, #<snd_pntr_cobra_move1, #snd_len_cobra_move1, $00D0
                   dw   #^snd_pntr_cobra_attack1,#<snd_pntr_cobra_attack1,#snd_len_cobra_attack1,$00D0 
                   dw   #^snd_pntr_cobra_hurt,  #<snd_pntr_cobra_hurt,  #snd_len_cobra_hurt,  $00D0
                   db   #240,#245,#0,#0,#0,#0,#0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
                  ;  dw   #^snd_pntr_snake_move1, #<snd_pntr_snake_move1, #snd_len_snake_move1, $00D0
                  ;  dw   #^snd_pntr_snake_move2, #<snd_pntr_snake_move2, #snd_len_snake_move2, $00D0
                  ;  dw   #^snd_pntr_snake_move1, #<snd_pntr_snake_move1, #snd_len_snake_move1, $00D0
                  ;  dw   #^snd_pntr_snake_attack,#<snd_pntr_snake_attack,#snd_len_snake_attack,$00D0 
                  ;  dw   #^snd_pntr_snake_hurt,  #<snd_pntr_snake_hurt,  #snd_len_snake_hurt,  $00D0
                  ;  dw   #30,#0
* 1 small spider
                   dw   #^snd_pntr_spider_move1, #<snd_pntr_spider_move1, #snd_len_spider_move1, $00C0
                   dw   #^snd_pntr_spider_move1, #<snd_pntr_spider_move1, #snd_len_spider_move1, $00C2
                   dw   #^snd_pntr_spider_move1, #<snd_pntr_spider_move1, #snd_len_spider_move1, $00C3
                   dw   #^snd_pntr_spider_attack1,#<snd_pntr_spider_attack1,#snd_len_spider_attack1,$00C0 
                   dw   #^snd_pntr_small_splat,  #<snd_pntr_small_splat,  #snd_len_small_splat,  $00C0
                   db   #230,#5,#30,#0,#0,#0,#0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

* 2 scorpion
                   dw   #^snd_pntr_spider_move1, #<snd_pntr_spider_move1, #snd_len_spider_move1, $00E0
                   dw   #^snd_pntr_spider_move1, #<snd_pntr_spider_move1, #snd_len_spider_move1, $00E2
                   dw   #^snd_pntr_spider_move1, #<snd_pntr_spider_move1, #snd_len_spider_move1, $00E3
                   dw   #^snd_pntr_spider_attack1,#<snd_pntr_spider_attack1,#snd_len_spider_attack1,$00E0 
                   dw   #^snd_pntr_small_splat,  #<snd_pntr_small_splat,  #snd_len_small_splat,  $00E0
                   db   #230,#5,#30,#0,#0,#0,#0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

* 3 cobra
                   dw   #^snd_pntr_cobra_move1, #<snd_pntr_cobra_move1, #snd_len_cobra_move1, $00D0
                   dw   #^snd_pntr_cobra_move2, #<snd_pntr_cobra_move2, #snd_len_cobra_move2, $00D0
                   dw   #^snd_pntr_cobra_move1, #<snd_pntr_cobra_move1, #snd_len_cobra_move1, $00D0
                   dw   #^snd_pntr_cobra_attack1,#<snd_pntr_cobra_attack1,#snd_len_cobra_attack1,$00D0 
                   dw   #^snd_pntr_cobra_hurt,  #<snd_pntr_cobra_hurt,  #snd_len_cobra_hurt,  $00D0
                   db   #40,#10,#0,#0,#0,#0,#0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

* 4 big spider
                   dw   #^snd_pntr_spider_move1, #<snd_pntr_spider_move1, #snd_len_spider_move1, $00BA
                   dw   #^snd_pntr_spider_move1, #<snd_pntr_spider_move1, #snd_len_spider_move1, $00BB
                   dw   #^snd_pntr_spider_move1, #<snd_pntr_spider_move1, #snd_len_spider_move1, $00BC
                   dw   #^snd_pntr_spider_attack1,#<snd_pntr_spider_attack1,#snd_len_spider_attack1,$00BA 
                   dw   #^snd_pntr_small_splat,  #<snd_pntr_small_splat,  #snd_len_small_splat,  $00A8
                   db   #230,#5,#30,#0,#0,#0,#0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0


* 5  jaguar

                   dw   #^snd_pntr_jaguar_move1, #<snd_pntr_jaguar_move1, #snd_len_jaguar_move1, $00F0
                   dw   #^snd_pntr_jaguar_growl1, #<snd_pntr_jaguar_growl1, #snd_len_jaguar_growl1, $00D8
                   dw   #^snd_pntr_jaguar_move1, #<snd_pntr_jaguar_move1, #snd_len_jaguar_move1, $00F0
                   dw   #^snd_pntr_jaguar_attack1,#<snd_pntr_jaguar_attack1,#snd_len_jaguar_attack1,$00D0 
                   dw   #^snd_pntr_jaguar_hurt,  #<snd_pntr_jaguar_hurt,  #snd_len_jaguar_hurt,  $00C0
                   db   #70,#25,#30,#0,#0,#0,#0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0               



*6 - crocodile
                   dw   #^snd_pntr_crocodile_move1, #<snd_pntr_crocodile_move1, #snd_len_crocodile_move1, $00D0
                   dw   #^snd_pntr_crocodile_move2, #<snd_pntr_crocodile_move2, #snd_len_crocodile_move2, $00D0
                   dw   #^snd_pntr_crocodile_move1, #<snd_pntr_crocodile_move1, #snd_len_crocodile_move1, $00D8
                   dw   #^snd_pntr_crocodile_attack,#<snd_pntr_crocodile_attack,#snd_len_crocodile_attack,$00D0 
                   dw   #^snd_pntr_crocodile_hurt,  #<snd_pntr_crocodile_hurt,  #snd_len_crocodile_hurt,  $00D0
                   db   #240,#10,#240,#0,#0,#0,#0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
*7 - trex
                   dw   ^snd_pntr_trex_move1, <snd_pntr_trex_move1, snd_len_trex_move1, $00D0
                   dw   #^snd_pntr_trex_growl1, #<snd_pntr_trex_growl1, #snd_len_trex_growl1, $00D0
                   dw   #^snd_pntr_trex_growl2, #<snd_pntr_trex_growl2, #snd_len_trex_growl2, $00E0
                   dw   #^snd_pntr_trex_growl1, #<snd_pntr_trex_growl1, #snd_len_trex_growl1, $00D0
                   dw   #^snd_pntr_trex_hurt, #<snd_pntr_trex_hurt, #snd_len_trex_hurt, $0090
                   db   #240,#005,#5,#0,#0,#0,#0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
*8 guard

                   dw   #^snd_pntr_guard_move1, #<snd_pntr_guard_move1, #snd_len_guard_move1, $00C0
                   dw   #^snd_pntr_guard_move2, #<snd_pntr_guard_move2, #snd_len_guard_move2, $00C0
                   dw   #^snd_pntr_guard_move1, #<snd_pntr_guard_move1, #snd_len_guard_move1, $00C0
                   dw   #^snd_pntr_guard_move1, #<snd_pntr_guard_move1, #snd_len_guard_move1, $00C0
                   dw   #^snd_pntr_guard_hurt, #<snd_pntr_guard_hurt, #snd_len_guard_hurt, $00F0
                   db   #30,#0,#0,#0,#0,#0,#0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
*9 Blowdart Guard
                   dw   #^snd_pntr_guard_move1, #<snd_pntr_guard_move1, #snd_len_guard_move1, $0120
                   dw   #^snd_pntr_guard_move2, #<snd_pntr_guard_move2, #snd_len_guard_move2, $0120
                   dw   #^snd_pntr_guard_move1, #<snd_pntr_guard_move1, #snd_len_guard_move1, $0120
                   dw   #^snd_pntr_guard_move1, #<snd_pntr_guard_move1, #snd_len_guard_move1, $0120
                   dw   #^snd_pntr_guard_hurt, #<snd_pntr_guard_hurt, #snd_len_guard_hurt, $00E5
                   db   #30,#0,#0,#0,#0,#0,#0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0

*10 moving floor
                   dw   #^snd_pntr_stone_slide_move1, #<snd_pntr_stone_slide_move1, #snd_len_stone_slide_move1, $00D0
                   dw   #^snd_pntr_stone_slide_move1, #<snd_pntr_stone_slide_move1, #snd_len_stone_slide_move1, $00D0
                   dw   #^snd_pntr_stone_slide_move1, #<snd_pntr_stone_slide_move1, #snd_len_stone_slide_move1, $00D0
                   dw   #^snd_pntr_cobra_attack1,#<snd_pntr_cobra_attack1,#snd_len_cobra_attack1,$00D0 
                   dw   #^snd_pntr_stone_slide_hurt,  #<snd_pntr_stone_slide_hurt,  #snd_len_stone_slide_hurt,  $00D0
                   db   #200,#0,#0,#0,#0,#0,#0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
                  ;  dw   #^snd_pntr_floor_move1, #<snd_pntr_floor_move1, #snd_len_floor_move1, $00D0
                  ;  dw   #^snd_pntr_floor_move2, #<snd_pntr_floor_move2, #snd_len_floor_move2, $00D0
                  ;  dw   #^snd_pntr_floor_move1, #<snd_pntr_floor_move1, #snd_len_floor_move1, $00D0
                  ;  dw   #^snd_pntr_floor_attack,#<snd_pntr_floor_attack,#snd_len_floor_attack,$00D0 
                  ;  dw   #^snd_pntr_floor_hurt,  #<snd_pntr_floor_hurt,  #snd_len_floor_hurt,  $00D0
                  ;  dw   #30,#0
*11 head
                   dw   #^snd_pntr_plant_bite, #<snd_pntr_plant_bite, #snd_len_plant_bite, $0120
                   dw   #^snd_pntr_tentacle_move1, #<snd_pntr_tentacle_move1, #snd_len_tentacle_move1, $00D2
                   dw   #^snd_pntr_tentacle_move1, #<snd_pntr_tentacle_move1, #snd_len_tentacle_move1, $00D3
                   dw   #^snd_pntr_plant_bite,     #<snd_pntr_plant_bite,     #snd_len_plant_bite,     $0090 
                   dw   #^snd_pntr_small_splat2,  #<snd_pntr_small_splat2,  #snd_len_small_splat2,  $00D0
                   db   #100,#10,#10,#0,#0,#0,#0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
                  ;  dw   #^snd_pntr_planthead_move1, #<snd_pntr_planthead_move1, #snd_len_planthead_move1, $00D0
                  ;  dw   #^snd_pntr_planthead_move2, #<snd_pntr_planthead_move2, #snd_len_planthead_move2, $00D0
                  ;  dw   #^snd_pntr_planthead_move1, #<snd_pntr_planthead_move1, #snd_len_planthead_move1, $00D0
                  ;  dw   #^snd_pntr_planthead_attack,#<snd_pntr_planthead_attack,#snd_len_planthead_attack,$00D0 
                  ;  dw   #^snd_pntr_planthead_hurt,  #<snd_pntr_planthead_hurt,  #snd_len_planthead_hurt,  $00D0
                  ;  dw   #30,#0
*12
                   dw   #^snd_pntr_tentacle_move1, #<snd_pntr_tentacle_move1, #snd_len_tentacle_move1, $00D0
                   dw   #^snd_pntr_tentacle_move1, #<snd_pntr_tentacle_move1, #snd_len_tentacle_move1, $00D2
                   dw   #^snd_pntr_tentacle_move1, #<snd_pntr_tentacle_move1, #snd_len_tentacle_move1, $00D3
                   dw   #^snd_pntr_small_splat,     #<snd_pntr_small_splat,#snd_len_small_splat,$00D0 
                   dw   #^snd_pntr_small_splat2,  #<snd_pntr_small_splat2,  #snd_len_small_splat2,  $00D0
                   db   #240,#10,#10,#0,#0,#0,#0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
                  ;  dw   #^snd_pntr_plantbody_move1, #<snd_pntr_plantbody_move1, #snd_len_plantbody_move1, $00D0
                  ;  dw   #^snd_pntr_plantbody_move2, #<snd_pntr_plantbody_move2, #snd_len_plantbody_move2, $00D0
                  ;  dw   #^snd_pntr_plantbody_move1, #<snd_pntr_plantbody_move1, #snd_len_plantbody_move1, $00D0
                  ;  dw   #^snd_pntr_plantbody_attack,#<snd_pntr_plantbody_attack,#snd_len_plantbody_attack,$00D0 
                  ;  dw   #^snd_pntr_plantbody_hurt,  #<snd_pntr_plantbody_hurt,  #snd_len_plantbody_hurt,  $00D0
                  ;  dw   #30,#0
*13 tentacle

                   dw   #^snd_pntr_tentacle_move1, #<snd_pntr_tentacle_move1, #snd_len_tentacle_move1, $00D0
                   dw   #^snd_pntr_tentacle_move1, #<snd_pntr_tentacle_move1, #snd_len_tentacle_move1, $00D2
                   dw   #^snd_pntr_tentacle_move1, #<snd_pntr_tentacle_move1, #snd_len_tentacle_move1, $00D3
                   dw   #^snd_pntr_small_splat,     #<snd_pntr_small_splat,#snd_len_small_splat,$00D0 
                   dw   #^snd_pntr_small_splat2,  #<snd_pntr_small_splat2,  #snd_len_small_splat2,  $00D0
                   db   #20,#10,#10,#0,#0,#0,#0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
*14 tentacle

                   dw   #^snd_pntr_tentacle_move1, #<snd_pntr_tentacle_move1, #snd_len_tentacle_move1, $00CA
                   dw   #^snd_pntr_tentacle_move1, #<snd_pntr_tentacle_move1, #snd_len_tentacle_move1, $00C0
                   dw   #^snd_pntr_tentacle_move1, #<snd_pntr_tentacle_move1, #snd_len_tentacle_move1, $00C5
                   dw   #^snd_pntr_small_splat,     #<snd_pntr_small_splat,#snd_len_small_splat,$00D0 
                   dw   #^snd_pntr_small_splat2,  #<snd_pntr_small_splat2,  #snd_len_small_splat2,  $00D0
                   db   #20,#10,#10,#0,#0,#0,#0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
*15
                   dw   #^snd_pntr_tentacle_move1, #<snd_pntr_tentacle_move1, #snd_len_tentacle_move1, $00D0
                   dw   #^snd_pntr_tentacle_move1, #<snd_pntr_tentacle_move1, #snd_len_tentacle_move1, $00D2
                   dw   #^snd_pntr_tentacle_move1, #<snd_pntr_tentacle_move1, #snd_len_tentacle_move1, $00D3
                   dw   #^snd_pntr_small_splat,     #<snd_pntr_small_splat,#snd_len_small_splat,$00D0 
                   dw   #^snd_pntr_small_splat2,  #<snd_pntr_small_splat2,  #snd_len_small_splat2,  $00D0
                   db   #50,#10,#10,#0,#0,#0,#0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0
                  ;  dw   #^snd_pntr_open_move1, #<snd_pntr_open_move1, #snd_len_open_move1, $00D0
                  ;  dw   #^snd_pntr_open_move2, #<snd_pntr_open_move2, #snd_len_open_move2, $00D0
                  ;  dw   #^snd_pntr_open_move1, #<snd_pntr_open_move1, #snd_len_open_move1, $00D0
                  ;  dw   #^snd_pntr_open_attack,#<snd_pntr_open_attack,#snd_len_open_attack,$00D0 
                  ;  dw   #^snd_pntr_open_hurt,  #<snd_pntr_open_hurt,  #snd_len_open_hurt,  $00D0
                  ;  dw   #30,#0

monster_types      db   $64,$2e,$60,$6c,$2b,$67,$28,$31,$0c,$08,$5c,$27,$36,$FE,$FF
my_monster_type    dw   0
monster_struct_offset dw 0
my_opnum           db   0
monster_xpos       db   0
monster_counts     db   0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0 ; 1 per active "opponent", to keep counter between sounds
monster_type_count db   75       ; small snake   
                   db   100       ; small spider
                   db   20       ; scorpion
                   db   30      ; cobra
                   db   100       ; big spider
                   db   15       ; jaguar
                   db   15       ; crocodile
                   db   15       ; t-rex
                   db   15       ; aztec warrior
                   db   15       ; aztec blowdart warri
                   db   150       ; moving floor
                   db   100       ; plant trap head
                   db   110       ; plant trap body
                   db   115       ; plant trap tentacle
                   db   150       ; plant trap tentacle
                   db   180       




snd_m_smallsnake






*----------Streaming sound play routines

player_max_vol db  0
pitch_mod      dw  0    ; to store random amount of pitch to add to sounds

****
snd_junglewalk     ; sonud to play at initial walk down


                   
                        >>> push_axy_s

          

                        clc
                        xce
                        >>> ushortax
                        cli
                        
                        phk
                        plb

                        lda #200
                        sta sound3_vol_L
                        sta sound3_vol_R


                        stz osc1_ch_3
                        stz osc2_ch_3 
                        >>> set_sound_struct, sound_struct_3; #^snd_pntr_amazon_jungleL; #<snd_pntr_amazon_jungleL; #65535; #$0111
                        >>> extra_sound_streamer, sound_struct_3; #$dc; #0  

                        lda #$10
                        sta osc1_ch_3
                        sta osc2_ch_3   
                        >>> set_sound_struct, sound_struct_3; #^snd_pntr_amazon_jungleR; #<snd_pntr_amazon_jungleR; #65535; #$0111
                        >>> extra_sound_streamer, sound_struct_3; #$de; #3   

                        stz osc1_ch_3

                  

                         jmp exit_junglewalk














****
snd_shoot_gun
                        >>> push_axy_s
                        clc
                        xce
                        >>> SHORTAX
                        cli
                        
                        phk
                        plb

                        lda #228
                        sta player_max_vol
                        jsr set_player_vol

                        >>> set_sound_struct, sound_struct; #^snd_pntr_pistol_357; #<snd_pntr_pistol_357; #snd_len_pistol_357; #$00E0
                        >>> round_robin_streamer, sound_struct
                   
                        jmp exit_shoot_gun     


****
snd_collision
                        
                        >>> push_axy_s_e
                        clc
                        xce
                        >>> SHORTAX
                        cli

                        phk
                        plb

                        lda #220
                        sta player_max_vol
                        jsr set_player_vol

                        >>> set_sound_struct, sound_struct; #^snd_pntr_body_drop; #<snd_pntr_body_drop; #snd_len_body_drop; #$0110
                        >>> round_robin_streamer, sound_struct
                        jmp exit_collision 



****
snd_oof
                        >>> push_axy_s_e
                        clc
                        xce
                        >>> SHORTAX
                        cli

                        phk
                        plb

                        lda #$B0
                        sta player_max_vol
                        jsr set_player_vol

                        jsr GetRand
                        lsr
                        lsr
                        lsr

                        sta pitch_mod  ; 16 bit var, fine to use low byte

                        ldal $0008FC   ; monster size
                        cmp #$F
                        beq :bigoof
                        cmp #7
                        beq :medoof

:smalloof            
                        ldx #2
                        jsr flash_border                        
                        >>> set_sound_struct_vp, sound_struct; #^snd_pntr_uughh; #<snd_pntr_uughh; #snd_len_uughh; #$0180; pitch_mod
                        bra :snd_oof_exit
:medoof            
                        ldx #3
                        jsr flash_border
                        >>> set_sound_struct_vp, sound_struct; #^snd_pntr_uughh; #<snd_pntr_uughh; #snd_len_uughh; #$0140; pitch_mod

                        bra :snd_oof_exit
:bigoof            
                        ldx #4
                        jsr flash_border
                        >>> set_sound_struct_vp, sound_struct; #^snd_pntr_player_death; #<snd_pntr_player_death; 12000; #$00D0; pitch_mod
                   

:snd_oof_exit           >>> round_robin_streamer, sound_struct
                        jmp exit_oof




****
snd_explosion

                        jsr set_player_vol ; PLACEHOLDER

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

                        stz osc1_ch_2
                        stz osc2_ch_2 
                        >>> set_sound_struct, sound_struct_2; #^snd_pntr_explosion_classic5L; #<snd_pntr_explosion_classic5L; #65535; #$0111
                        >>> extra_sound_streamer, sound_struct_2; #$dc; #0
                        mx %11
                        lda #$10
                        sta osc1_ch_2
                        sta osc2_ch_2 
                        >>> set_sound_struct, sound_struct_2; #^snd_pntr_explosion_classic5R; #<snd_pntr_explosion_classic5R; #65535; #$0110
                        >>> extra_sound_streamer, sound_struct_2; #$de; #3

                        stz osc1_ch_2
                        
                        jmp exit_explosion 



****


snd_machette
                        
                        >>> push_axy_s_e
                        clc
                        xce
                        >>> SHORTAX
                        cli

                        phk
                        plb

                        jsr RANDOM
                        and #%00011111
                        stz pitch_mod
                        stz pitch_mod+1
                        sta pitch_mod   ;(0-32 randomly added to pitch)

                        lda #$A0
                        sta player_max_vol
                        jsr set_player_vol

                        lda swing
                        bne :do_swing
                        inc swing
                        jmp exit_machette
:do_swing               stz swing

                        ldal  $E0C02F
                        bpl   machette2

machette1            

                        >>> set_sound_struct_vp, sound_struct; #^snd_pntr_light_sword_swing1; #<snd_pntr_light_sword_swing1; #snd_len_light_sword_swing1; #$0110; pitch_mod
                        >>> round_robin_streamer, sound_struct

                        jmp exit_machette


machette2  

                        >>> set_sound_struct_vp, sound_struct; #^snd_pntr_light_sword_swing2; #<snd_pntr_light_sword_swing2; #snd_len_light_sword_swing2; #$0100; pitch_mod
                        >>> round_robin_streamer, sound_struct

                      ;  >>> round_robin_streamer, snd_machette2_struct
                        jmp exit_machette


snd_machetteD  
                        
                        sta tempm 
                        
                        >>> push_axy_s_e
                        clc
                        xce
                        >>> ushortax
                        cli

                        phk
                        plb

                        lda #$A0
                        sta player_max_vol
                        jsr set_player_vol

                        >>> set_sound_struct_vp, sound_struct; #^snd_pntr_light_sword_swing1; #<snd_pntr_light_sword_swing1; #snd_len_light_sword_swing1; #$0120; pitch_mod
                        >>> round_robin_streamer, sound_struct

                        jmp exit_machetteD

swing                   db 0   ;play sound only on !=0

****
snd_block               ; when a trap blocks the doorway
 
                        >>> push_axy_s
                        clc
                        xce
                        >>> ushortax
                        cli

                        phk
                        plb

                        ldal playerX
                        cmp #13
                        bcs :right

:left                   lda #$FF
                        sta sound2_vol_L
                        lda #30
                        sta sound2_vol_R
                        bra :play
:right                  lda #$FF
                        sta sound2_vol_R
                        lda #30
                        sta sound2_vol_L

:play
                        >>> set_sound_struct, sound_struct_2; #^snd_pntr_door_slam; #<snd_pntr_door_slam; #snd_len_door_slam; #$0120
                        >>> extra_sound_streamer, sound_struct_2; #$dc; #0 



                        jmp exit_block

****
stream_pitch_start      equ #$0110
stream_pitch            dw  0

snd_stream

                        >>> push_axy_s_e
                        cli
                        phk
                        plb
                        >>> SHORTAX
                        ldal $0008DB    ; water lvl
                        sta tmp2
                        lda #$9F        ; water lvl starts here and goes down by 1
                        sec
                        sbc tmp2 ;$0008DB
                        sta water_lvl
                        >>> longa 
                        lda stream_pitch_start
                        sbc water_lvl
                      ;  adc water_lvl
                        sta stream_pitch
                        >>> shorta




                        lda #$A0
                        sta sound1_vol_L
                        lda #$D0
                        sta sound1_vol_R 
                        >>> set_sound_struct, sound_struct; #^snd_pntr_water_rush; #<snd_pntr_water_rush; #snd_len_water_rush; stream_pitch
                        >>> extra_sound_streamer, sound_struct; #$9c; #7   ; 7,8,9 oscs used 

                        jmp exit_stream


****
player_alt  db    0 
water_lvl   dw    0
tmp1        db    0
tmp2        db    0

snd_step
                       
                        >>> push_axy_s
                        clc
                        xce
                        >>> SHORTAX
                        cli

                        bit $08DA ; (BIT NOISEFLG)
                        bmi :to_exit ; (BMI DECFRAM)
                        phk
                        plb
                      

                        lda #$A0
                        sta player_max_vol
                        jsr set_player_vol



:check_water

                        ldal $0009F6   ; check if in water room
                        bpl :normal_step

                        ldal $0009C4
                        sta tmp1
                        ldal $0008DB
                        sta tmp2

                        lda #$79          ; Y for bottom floor
                        sec
                        sbc tmp1 ;$0009C4     ; player Y  (= distance from floor)
                        sta player_alt
                        lda #$9F        ; water lvl starts here and goes down by 1
                        sec
                        sbc tmp2 ;$0008DB
                        sta water_lvl
      
                        cmp player_alt
                        bcc :normal_step

                        jsr snd_splash
                        jmp exit_step

:normal_step
                        lda step
                        beq :play_step1
                        cmp #1
                        beq :to_exit
                        cmp #2
                        beq :play_step2
                        cmp #3
                        beq :to_exit
                        stz step
             

:play_step1                        
                      ;  >>> set_sound_struct, sound_struct; #^snd_pntr_stone_footstep1; #<snd_pntr_stone_footstep1; #snd_len_stone_footstep1; #$0160
                        jsr sound_player_step1
                        bra :stream
:to_exit                bra :go_exit


:play_step2
                      ;  >>> set_sound_struct, sound_struct; #^snd_pntr_stone_footstep2; #<snd_pntr_stone_footstep2; #snd_len_stone_footstep2; #$0160
                        jsr sound_player_step2
:stream            ;     >>> round_robin_streamer, sound_struct


:go_exit 

                       
                        inc step    
                        jmp exit_step 

step                    db   0 ; play every other step



****
splash_base_freq     equ #$0160
splash_freq          dw  0
splash_mod           dw  0

snd_splash      ; player walking in water


                       
:normal_step
                        lda step
                        beq :play_step1
                        stz step
                        bra :exit_splash


:play_step1
                        jsr set_player_vol
                        jsr rand
                        sta splash_mod
                        >>> full16AX
                        lda splash_base_freq
                        adc splash_mod
                        adc water_lvl
                        sta splash_freq
                        

                        >>> SHORTAX
                        >>> set_sound_struct, sound_struct; #^snd_pntr_water_footstep1; #<snd_pntr_water_footstep1; #snd_len_water_footstep1; splash_freq
                        >>> round_robin_streamer, sound_struct

                        inc step

 
              
:exit_splash
                        rts



****
snd_jump
           
                        >>> push_axy_s
                        clc
                        xce
                        >>> ushortax
                        cli
                        phk
                        plb

                        ldal $0009CC
                        bne :goLOADED

                        lda #$A0
                        sta player_max_vol
                        jsr set_player_vol

                        jsr choose_jump

                        lda #11
                        stal $0009CC
                        ldal $0009C4
                        stal $0009CD

                     


:goLOADED               jmp exit_jump

choose_jump
                        jsr GetRand
                        bmi :play_jump1
                        bra :play_jump2

                        
             

:play_jump1                        
                        >>> set_sound_struct, sound_struct; #^snd_pntr_jump1; #<snd_pntr_jump1; #snd_len_jump1; #$0190
                        bra :go_exit

:play_jump2
                        >>> set_sound_struct, sound_struct; #^snd_pntr_jump2; #<snd_pntr_jump2; #snd_len_jump2; #$0190

:go_exit              
:stream                 >>> round_robin_streamer, sound_struct
                        rts
                    
jump                    db    0 


****
snd_bigshot
                        >>> push_axy_s
                        clc
                        xce
                        >>> ushortax
                        cli
                        phk
                        plb

                        txa    ; current x should have monster "slot" "OPNUM"
:detect_type 

                        asl
                        asl
                        asl
                        tax
                        ldal $000F20,X ; MSEQ0 table - load 1st sprite byte of monster in question                        

                        ldy #14
]loop                                
                        cmp monster_types,Y
                        beq :found
                        dey
                        beq :go_exit_bigshot
                        bra ]loop

:go_exit_bigshot        jmp exit_bigshot ; no monster found? shouldn't happen if a bigshot was registered      

:found 
                        tya 
                        
                        >>> ulongax
                        ; a contains "my" monster type (0-14). should only contain "big" monsters that take multiple bullets
                       ; tya  ; put "my" monster type in a
                        asl                   ; * 64 to reach table offset
                        asl
                        asl
                        asl
                        asl
                        asl
                        sta monster_struct_offset

                        tax
                        >>> ushorta

                        jsr GetRand
                        lsr
                        lsr
                        lsr

                        sta pitch_mod  ; 16 bit var, fine to use low byte

                        >>> set_sound_struct_vp, sound_struct; monster_snd_struct+32,X; monster_snd_struct+34,X; monster_snd_struct+36,X; monster_snd_struct+38,X; pitch_mod
  
:go_exit 
:stream                 >>> round_robin_streamer, sound_struct
                        jmp exit_bigshot



snd_monsterkill
                        >>> push_axy_s
                        clc
                        xce
                        >>> ushortax
                        cli
                        phk
                        plb

                        txa    ; current x should have monster "slot" "OPNUM"
:detect_type 

                        asl
                        asl
                        asl
                        tax
                        ldal $000F20,X ; MSEQ0 table - load 1st sprite byte of monster in question                        

                        ldy #14
]loop                                
                        cmp monster_types,Y
                        beq :found
                        dey
                        beq :go_exit_monsterkill
                        bra ]loop

:go_exit_monsterkill    jmp exit_monsterkill ; no monster found? shouldn't happen if a kill was registered      

:found 
                        tya 
                        
                        cmp #8
                        beq :guard
:chk2                   cmp #9
                        beq :guard
                        jmp :notguard

:guard                  ;special for guard kill  
                        
                        jsr GetRand
                        lsr
                        lsr
                        lsr

                        sta pitch_mod  ; 16 bit var, fine to use low byte

                        >>> set_sound_struct_vp, sound_struct; #^snd_pntr_guard_kill; #<snd_pntr_guard_kill; #snd_len_guard_kill; #$00A0; pitch_mod
                        jmp :go_exit
:notguard                      
                        >>> ulongax
                        ; a contains "my" monster type (0-14). should only contain "big" monsters that take multiple bullets
                       ; tya  ; put "my" monster type in a
                        asl                   ; * 64 to reach table offset
                        asl
                        asl
                        asl
                        asl
                        asl
                        sta monster_struct_offset

                        tax
                        >>> ushorta

                        jsr GetRand
                        lsr
                        lsr
                        lsr

                        sta pitch_mod  ; 16 bit var, fine to use low byte

                        >>> set_sound_struct_vp, sound_struct; monster_snd_struct+32,X; monster_snd_struct+34,X; monster_snd_struct+36,X; monster_snd_struct+38,X; pitch_mod
  
:go_exit 
:stream                 >>> round_robin_streamer, sound_struct
                        jmp exit_monsterkill







player_sound_L        db   0
player_sound_R        db   0 

set_player_vol          ; volume for player actions
                        php
                        >>> ushorta
                        phb
                        phk
                        plb


                        ldal playerX
                        sta SCRATCH1
                        lda player_max_vol
                        sbc SCRATCH1
                        sta sound1_vol_L
                        sta player_sound_L

                        lda #38
                        sbc SCRATCH1
                        sta SCRATCH1
                        lda player_max_vol
                        sbc SCRATCH1
                        sta sound1_vol_R
                        sta player_sound_R
                        plb
                        plp
                        rts


ambient_counter        db  0 

ambient
             >>> push_axy_s
             clc
             xce
             >>> ushortax
             cli
             phk
             plb

             inc ambient_counter
             lda ambient_counter
             bne :go_exit

             jsr RANDOM

             cmp #250
             bcs :cont
:go_exit     jmp :exit_ambient
:cont
             jsr RANDOM

:snd1        cmp #50
             bcs :snd2
             jmp :as1
:snd2        cmp #100
             bcs :snd3
             jmp :as2
:snd3        cmp #150
             bcs :snd4
             jmp :as3
:snd4        cmp #200
             bcs :go_exit
             jmp :as4


:playsnd     
             jsr GetRand
             bpl :left       
             lda #40
             sta sound3_vol_L
             lda #0
             sta sound3_vol_R 
             >>> extra_sound_streamer, sound_struct_3; #$dc; #0
             jmp :exit_ambient
  
:left
             lda #40
             sta sound3_vol_L
             lda #0
             sta sound3_vol_R 
             >>> extra_sound_streamer, sound_struct_3; #$dc; #0
  
             jmp :exit_ambient



:ambient_table
:as1             >>> set_sound_struct, sound_struct_3; #^snd_pntr_ambient_whistle; #<snd_pntr_ambient_whistle; #snd_len_ambient_whistle; #$0088
                 jmp :playsnd  
:as2             >>> set_sound_struct, sound_struct_3; #^snd_pntr_ambient_droplet2; #<snd_pntr_ambient_droplet2; #snd_len_ambient_droplet2; $00D0
                 jmp :playsnd
:as3             >>> set_sound_struct, sound_struct_3; #^snd_pntr_trex_growl2; #<snd_pntr_trex_growl2; #snd_len_trex_growl2; $00E0
                 jmp :playsnd
:as4             >>> set_sound_struct, sound_struct_3; #^snd_pntr_ambient_droplet1; #<snd_pntr_ambient_droplet1; #snd_len_ambient_droplet1; $00D0
                 jmp :playsnd
              

















:exit_ambient
             >>> pull_axy_s_e
             rts