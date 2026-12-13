; jsr vidhdcheck when you want to activate the vidhd text mode from your prodos 8 app
; jmp to 'quit' to deactivate the vidhd and do a prodos quit
                      dsk AZTECGS.SYSTEM
                      org $2000
vidhdcheck

                      jmp   prepare_env
                      

; vars
keyBufferRestoreFlag  db    0
vidhdSlot             db    0
txtvidhdSlot          db    0
is_iigs               db    0
pinitAddr             dw    0
pwriteAddr            dw    0
slotgetkeyAddr        dw    0
debugMode             db    0      ; for command held at startup, to show extra info

; user settings bytes
user_txt_colors              db   0
user_border_color            db   0
user_adb_bits                db   0
user_language_bits           db   0

adb_code                     db   0    ; stores character used for injecting keystrokes
COUTSAVE   EQU    $06
*** random generator zero page locs
; R1             EQU   $DA
; R2             EQU   $DB
; R3             EQU   $DC
; R4             EQU   $DD


prepare_env
                      jsr   HOME

;                      jsr   check_vidhd
                      jsr   check_apple_iigs
;                      jsr   check_key_buffer

                      jsr   counterwaitgs
                      jsr   backup_colors
                      jmp   postcheck_setup

backup_colors        ; store user's text/bg colors to restore on exit
                     lda $c022
                     sta user_txt_colors
                     lda $c034
                     and #%0000 1111 
                     sta user_border_color ; need bits 0-3

                     stz $c034


                      rts                         ; to calling program/code

check_vidhd

                      stz   $c00b                 ; disable slot 3 80 col. so we can find the vidhd if Your Card isn't set
                      jsr   HasVidHDCard

                      bcs   :found_vidhd
                      bra   :didnt_find_v

:didnt_find_v         jsr   PRIMM
                      asc   "A VidHD card was not detected.",$8D,$8D
                      asc   "Be sure card is in slot 3 for a ROM 01",$8D
                      asc   "and set to Your Card if not in 3.",$8D,$00

                      jmp   failcheck_exit

:found_vidhd
                      txa
                      sta   vidhdSlot
                      sta   enable_vidhd_txt+2    ; smc detected slot Cn -> 
                      sec
                      sbc   #$10                  ; subtract $10 for ascii byte format #              
                      sta   txtvidhdSlot

                    ;   DEBUG MESSAGE
                      lda   debugMode
                      beq   :found_vidhd_end
                      jsr   PRIMM
                      asc   "VidHD: detected slot ",$00
                      lda   txtvidhdSlot
                      jsr   $FDED
                      jsr   PRIMM
                      asc   $8D,$8A,00
                      jsr wait_for_key

:found_vidhd_end      rts

check_apple_iigs

                      lda   $FE1F
                      cmp   #60
                      beq   :notgs
                      inc   is_iigs
                      rts

:notgs                jsr   PRIMM
                      asc   "This program requires an Apple IIgs.",$8D,$00
                      jmp   failcheck_exit


; Check if the adb keyboard buffer is enabled in the control panel settings by reading BRAM.
; If not, enable it by setting the adb keyboard buffer bit (to be turned back off on exit)
check_key_buffer
                      clc
                      xce
                      rep   #$30
                      mx    %00
                      pea   #$0000
                      pea   #$002B                ; keyboard buffering byte
                      ldx   ##$0C03               ; Tool call - BRAM read
                      jsl   $e10000
                      pla
                      beq   :enable_key_buffer
                      jmp   :done_key_check

:enable_key_buffer
                      >>> emu8AX
                      lda #8
                      sta CV
                      jsr PRIMM
                      asc $8D,"  Please enable Keyboard Buffering in",$8D
                      asc "  the Control Panel, and relaunch.",$00

                      jsr wait_for_key
                      jmp :goquit

                      inc   keyBufferRestoreFlag  ; so we can turn it back off on exit


:done_key_check
                      >>> emu8AX
                      rts


******************************************************
* enable vidhd text modes and SMC vidhd slot related routines 
******************************************************
enable_vidhd_txt
                     jsr   $C300                 ; <- smc (high byte)


slotprep             ; SMC for slot specific fw routines (pinit, cout, etc)
                     lda vidhdSlot
                     sta pascalinit+2
                     sta :pascalwritejsr+2
                     sta fwgetkey+2
                     sta :COUTjsr+2
                     sta :COUTjsrunsafe+2
                     sta primmcout+2

                     lda #$19
                     sta pascalinit+1
                     lda #$1C
                     sta :pascalwritejsr+1
                     lda #$05
                     sta fwgetkey+1
                     lda #$07
                     sta :COUTjsr+1
                     sta :COUTjsrunsafe+1
                     sta primmcout+1





                      lda debugMode
                      beq :cont

                      ; DEBUG message
                      jsr   PRIMM
                      asc   $8D,$8D,"VidHD Enabled in slot ",$00
                      lda   txtvidhdSlot
                      jsr   $FDED
                      lda   #$8D
                      jsr   $FDED
                      jsr   $FDED

                      jsr   PRIMM
                      asc   $8D,$8D,"Press any key to continue. "
                      asc   $8D,$8D,$00

                      jsr wait_for_key

                      bra :cont ; just return 

]getkey               lda   $c000
                      cmp   #"q"
                      beq   :goquit
                      cmp   #"Q"
                      beq   :goquit
                      cmp   #$80
                      bcs   :cont
                      bra   ]getkey

:goquit
                      sta   $c010
                      jsr   HOME            ; This is necessary for QUIT to work because ???
                      jmp   quit_app

:cont                 sta   $c010
                      rts

failcheck_exit
                      pla
                      pla
                      sta   $c010
                      jsr   PRIMM
                      asc   $8D,$8D,"Press Q to exit...",$00
]getkey               lda   $c000
                      clc
                      adc   #$20
                      cmp   #"q"
                      bne   :sta  
                      jmp   quit_app
:sta                  sta   $c010 
                      bra   ]getkey




option_fastload     dw    0                
                     
                    

postcheck_setup
;                     jsr enable_vidhd_txt
                     jsr $c300

:diskload

                     lda MOD_KEY_REG  ; skip disk loading if option key is held
                     bit #%0100 0000
                     beq :no_optionkey
:optionkey_held     
                     inc option_fastload                     
                ;     jmp :exit_diskload


:no_optionkey
                     bit #%1000 0000     ; show text file loading if command held
                     bne :commandkey_held
                     jmp :standard_launch

:commandkey_held 
                    ; jsr enable_vidhd_txt
                     
                     jsr HOME
                     jsr PRIMM
                     asc $8D,"Loading.......",$8D,$00
                     jsr file_loader
                     jsr PRIMM
                     asc $8D,$8D,"Loading complete.  Press Any Key",$00
                     jsr wait_for_key
                     jmp :exit_diskload

flag_standard_launch db   0
:standard_launch     ; standard launch option



:fileload            jsr file_loader
                    

:exit_diskload


backup_language      ; store user's language bits to restore on exit
                     lda $c02b
                     sta user_language_bits


setup
                    ;  lda #12         ; form feed - clear screen
                    ;  jsr slotCOUT
                    ;  sta $c010

;                     jsr pascalinit              ; Pascal INIT rom function- also does a PR#3 equivalanet 
                     
;                     lda #$86                    ; pascal disable cursor
;                    jsr pascalwrite

;;                     lda #$1B                    ; mousetext on
;                     jsr pascalwrite
;                     jsr slotCOUT

                     
                     jsr main         


; quit routine called by the main program to deactivate vidHD text fw, and ProDOS bye
quit_app



:restore_user_states
                    ;  lda user_txt_colors
                    ;  sta $c022
                     
                    ;  lda $c034
                    ;  and #%1111 0000
                    ;  clc
                    ;  adc user_border_color
                    ;  sta $c034

                    ;  lda user_language_bits
                    ;  sta $c02b


                    ;   lda   vidhdSlot
                    ;   beq   :exitno80restore

:exit80restore
;                      stz   $C00C                 ; exit vidhd fw
;                      stz   $c00A                 ; restore stock 80 column fw


:exitno80restore
                      sta   $c010

:chk_buffer_flg                                   ; if we turned the adb key buffer on, turn it back off please
                      lda   keyBufferRestoreFlag
                      beq   :prodosbye            ; 0 = buffer was on from the start

:disable_key_buffer

                      lda   #$05                  ; adb clear modes
                      sta   $c026
                      lda   #30                   ; pause a bit
                      jsr   WAIT
                      jsr   vblwaitgs
                      lda   #%0001 0000           ; adb keyboard buffer bit
                      sta   $c026

:prodosbye


:check_shift           lda MOD_KEY_REG            ; if SHIFT key held, jump to prodos quit
                       bit #%0000 0001            ; instead of loading game
                       bne :mli_quit 


                      ldx #0
]loop                 lda :aztec_load,X
                      sta $2000,X
                      inx
                      cpx #49
                      bne ]loop

                      lda #0
                      sta $E1C029                 ; disable SHR

                      jmp $2000                   ; jump to game loader now @ $2000
                      

:aztec_load
                      putbin AZTEC.LOAD#ff0000 ; toss in qkumba's system loader to start game

:mli_quit                             
                      jsr   MLI
                      dfb   $65
                      da    :QuitParm
                      bcs   :Error
                      brk   $00
:Error                brk   $00

:QuitParm             dfb   4
                      dfb   0
                      da    $0000
                      dfb   0
                      da    $0000




counterwaitgs         lda   $e0c02e
                      cmp   #200
                      bne   counterwaitgs
                      rts

           


** BASIC TEXT PLOT ROUTINES
HOME 
                     sei
                     jsr $FC58
                     cli
                     rts

; Slot specific ROM subroutines (SMC'd)
pascalinit
                     jsr $0000
                     rts
pascalwrite
                     sei
:pascalwritejsr      jsr $0000
                     cli
                     rts

fwgetkey             jsr $0000
                     rts

; Guard against vidHD COUT crash by adjusting CV cursor when it is < 0  > 134
slotCOUT
                     
                     sta COUTSAVE        ; save A (it contains the character to be printed)            

:checkY              lda CV
                     cmp #134
                     bcs :max             
                     cmp #1
                     bcc :min
                     bra :doCOUT
:max               
                    ;  lda $c022       ; optionally show color indicator for out of bounds
                    ;  pha 
                    ;  adc $0F
                    ;  sta $c022
                    ;  lda #50
                    ;  jsr WAIT
                    ;  pla
                    ;  sta $c022
                    ;  rts

                     lda #134
                     sta CV
                     bra :doCOUT
                     
:min               
                     lda #0
                     sta CV
:doCOUT 

                     lda COUTSAVE      ; restore A (character to be printed)
                     sei
:COUTjsr             jsr $c307         ; smc basd on vidHD slot
:abort               cli
:return              rts


slotCOUTunsafe
                     sei
:COUTjsrunsafe       jsr $c307
                     cli
                     rts







                     put ../common/hw_vidhd.s
                     put main
                     put file_loader
 



                     ; support stuff
                     put ../common/adb_inject
                     put ../common/adb_codes
                     put ../common/misc2
                     put ../common/util_primm
                     use ../common/rom
                     use Macros
                     put ../common/random
                     put ../common/p8util
