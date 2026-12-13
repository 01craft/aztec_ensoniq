* file loader


; Xslinger memory map (until we can 'load it right')



; 002000 - ????       main SYS executable

; 020000 - 030000     place to load static "images" like the controls screen

; 030000 - 040000     fonts/objects for menus

; 040000 - 050000     "background" RAM bank for screen items (one screen =~32k)

; 060000 - 070000     background RAM bank 2 (for expansion)

; 0F0000 - 100000     ninjatracker player

; 100000 - 1A0000     game streaming samples (main ntp "song")
;       100000 - XXXXXX MAIN.NTP


; 1A0000 - 1F0000     ntp songs
;       1A0000 - XXXXXX SONG1.NTP
;       XXXXXX - XXXXXX SONG2.NTP  (etc)
   

ntpplayer_loc   adrl   #$000F0000
title_ntp_loc   adrl   #$00100000
main_ntp1_loc   adrl   #$00140000
main_ntp2_loc   adrl   #$001E0000
credits_ntp_loc adrl   #$000A0000
patcher_loc     adrl   #$000E0000
shr_images_loc  adrl   #$00020000    ; start here, 2 images per bank

splash_screen_loc  adrl  #$00E12000

; file paths
path_splash_screen  str  "TITLESCRN"
path_title_ntp      str  "SND.DATA/TITLE.NTP"
path_credits_ntp    str  "SND.DATA/CREDITS.NTP"
path_main_ntp1_blob str  "SND.DATA/AZTEC1.NTP"
path_main_ntp2_blob str  "SND.DATA/AZTEC2.NTP"
path_patcher        str  "PATCHER"

path_list_images
:img0       str "ART/ENTRANCE.SHR"
:img1       str "ART/GUARD1.SHR"
:img2       str "ART/BOOM.SHR"
:img3       str "ART/BIGSNAKE.SHR"
:img4       str "ART/JAGUAR.SHR"
:img5       str "ART/PROFESSOR.SHR"
:img6       str "ART/TREX.SHR"
:img7       str "ART/LIGHTFIRE.SHR"
:img8       str "ART/WATERROOM.SHR"
:img9       str "ART/IDOL1.SHR"
:img10      str "ART/IDOL1.SHR"
:img11      str "ART/IDOL2.SHR"
:img12      str "ART/IDOL3.SHR"
:img13      str "ART/IDOL4.SHR"


img_path_list dw :img0,:img1,:img2,:img3,:img4,:img5,:img6,:img7,:img8,:img9,:img10,:img11,:img12,:img13


display_path  MAC
              >>> full16AX
              ldx #]1
              jsr coutPString
              >>> emu8AX
              lda #$8D
              jsr slotCOUT
              >>> full16AX
              <<<


file_loader

          ;  rts
          
            >>> full16AX


            ; load shr splash screen (comment out this block to see startup loading text)
            >>> shorta
            ldal $e1c029
            ora #%0100 0000
            stal $e1c029
            lda #0          ; set text screen solid black
            stal $e0c022
            >>> longa




          ;  >>> display_path,path_splash_screen
            ldy #path_splash_screen
            lda splash_screen_loc
            ldx splash_screen_loc+2
            jsr LoadFileHere
            bcc :no_err
            jmp :err
            
:no_err
           ; enable SHR. putting it here to go right after it's loaded
           ; maybe later there can be a nicer fadey routine

            >>> shorta
            ldal $E1C029 
            ora #%11000000
            stal $E1C029
            
            
            ;rts
          ;  jmp load_data ; DEBUG skip big song load while testing
           
load_songs      ; load main ntp song "blob" (includes game samples) plus put other ntp songs in RAM

            >>> full16AX

            >>> display_path,ntp_path

            lda ntpplayer_loc
            ldx ntpplayer_loc+2
            jsr LoadNTPPlayerLocal





            ; load main ntps
            lda option_fastload     ; to speed debugging, skip loading of main song if option was held
            beq :cnt
            jmp :skip_main_song

:cnt
            >>> display_path,path_title_ntp
            ldy #path_title_ntp
            lda title_ntp_loc 
            ldx title_ntp_loc+2
            jsr LoadFileHere
            bcs :err

            jsr start_title_ntp


            >>> display_path,path_credits_ntp
            ldy #path_credits_ntp
            lda credits_ntp_loc 
            ldx credits_ntp_loc+2
            jsr LoadFileHere
            bcs :err



            >>> display_path,path_main_ntp1_blob
            ldy #path_main_ntp1_blob
            lda main_ntp1_loc 
            ldx main_ntp1_loc+2
            jsr LoadFileHere
            bcs :err
        
            >>> display_path,path_main_ntp2_blob
            ldy #path_main_ntp2_blob
            lda main_ntp2_loc 
            ldx main_ntp2_loc+2
            jsr LoadFileHere
            bcs :err


:skip_main_song
            bra :song_loaded

:err        ldx #:song_error
            jmp :error_exit


        
:error_exit  rts




:song_loaded

load_images     ; SHR images for credits, etc
                ; worst code ever to load the list into 32k increments of RAM

            lda option_fastload
            beq :load_img
            jmp load_data
:load_img
            stz shr_images_loc   ; shr images start at $020000
            lda #$0002
            sta shr_images_loc+2

            ldx #0
]loop       lda img_path_list,X
            sta :disp_path+5
            sta :path+1

            phx 

:disp_path  >>> display_path, :img0  ;smc
:path       ldy #:img0               ;smc
:shr_locL   lda shr_images_loc
:shr_locH   ldx shr_images_loc+2
            jsr LoadFileHere
            bcs :err
            plx
            lda shr_images_loc
            bne :incB
            lda #$8000
            sta shr_images_loc
            inx
            inx
            cpx #28
            bcc ]loop
            bra load_data
:incB       inc shr_images_loc+2
            stz shr_images_loc
            inx
            inx
            cpx #28
            bcc ]loop

load_data       ; load other data needed for game



            >>> display_path,path_patcher
            ldy #path_patcher
            lda patcher_loc
            ldx patcher_loc+2
            jsr LoadFileHere
            bcc loader_done
            jmp :err

loader_done


; :start_ntp
;             >>> full16AX
;             ldx main_ntp1_loc 
;             ldy main_ntp1_loc+2
;             lda #0       ; no track double
;             jsl $0f0000  ;NTP Prepare
;             lda #255
;             jsl $0f0000 + 21 ;NTPsetplayvolume
;             lda #1       ; don't loop
;             jsl $0f0003  ;NTPplay

;             ldx #60000
; ]loop       dex
;             bne ]loop

            >>> emu8AX

 
* :set_txt        lda #$90          ; comment out later
*                 stal $00c022    
          
            rts


start_title_ntp             ; loader only
;             >>> full16AX
;             ldx title_ntp_loc 
;             ldy title_ntp_loc+2
;             lda #0       ; no track double
;             jsl $0f0000  ;NTP Prepare
;             lda #255
;             jsl $0f0000 + 21 ;NTPsetplayvolume
;             lda #1       ; don't loop
;             jsl $0f0003  ;NTPplay
           

                rts




*******************************************************************************
* NinjaTrackerPlus Hooks
*
; NTPprepare			jml 0
; NTPplay             jml 3
; NTPstop             jml 6
; NTPgetvuptr         jml 9
; NTPgete8ptr         jml 12
; NTPforcesongpos     jml 15
; NTPgetsongpos       jml 18
; NTPsetplayvolume    jml 21
; NTPstreamsound      jml 24

*******************************************************************************
* LoadNTPPlayer2 (mm-less version)
*
* Allocate 64K Block
* Load NTP Player at start of block
* Patch NTP Player Hooks, so they can be used to play thing
*
LoadNTPPlayerLocal mx %00

		bra :yes

:failed_to_load
		rts
:yes

		; AX contains the pointer to memory!!
		sta |NTPPlayerAddress
		stx |NTPPlayerAddress+2

		ldy #ntp_path
		jsr LoadFileHere	  	; AX target memory address, Y path to file
		bcs :failed_to_load

	; Since the NTP Player Loaded, go ahead and patch up the NTP Player
	; Hooks that we can use to play music and stuff

		sep #$20
		lda |NTPPlayerAddress+2
		pha
		plb
		ldx #NTPprepare

		; We are being fancy here, we fetch the address where the JMP
		; in the NTP will go, and stuff it into our JML, this will shave
		; 3 cycles off of each call

		; B is in the bank with the ntp player

		; DP addressing always accesses bank 0 (as far as the CPU is concerned)

		ldy |$0001    ;patch up the NTPprepare
		sty <1,x
		sta <3,x

		ldy |$0001+3  ;patch up the NTPplay
		sty <1+4,x
		sta <3+4,x

		ldy |$0001+6  ;patch up the NTPstop
		sty <1+8,x
		sta <3+8,x

		ldy |$0001+9  ;patch up the NTPstop
		sty <1+12,x
		sta <3+12,x

		ldy |$0001+12  ;patch up the NTPgetvuptr
		sty <1+16,x
		sta <3+16,x

		ldy |$0001+15  ;patch up the NTPgete8ptr
		sty <1+20,x
		sta <3+20,x

		ldy |$0001+18  ;patch up the NTPforcesongpos
		sty <1+24,x
		sta <3+24,x

		ldy |$0001+21  ;patch up the NTPgetsongpos
		sty <1+28,x
		sta <3+28,x

		ldy |$0001+24  ;patch up the NTPstreamsound
		sty <1+32,x
		sta <3+32,x

		phk
		plb

		rep #$31

		rts

ntp_path str "NTPPLAYERA"  ; note paths are pascal strings

