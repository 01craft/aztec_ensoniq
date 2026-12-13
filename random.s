
; Random gen
; R1              EQU $03CC 
; R2              EQU $03CD 
; R3              EQU $03CE 
; R4              EQU $03CF    

R4  db 0
R3  db 0
R2  db 0
R1  db 0

RANDOM          
                ROR R4           ; Bit 25 to carry 
                LDA R3           ; Shift left 8 bits 
                STA R4 
                LDA R2 
                STA R3 
                LDA R1 
                STA R2 
                LDA R4           ; Get original bits 17-24 
                ROR              ; Now bits 18-25 in ACC 
                ROL R1           ; R1 holds bits 1-7 
                EOR R1           ; Seven bits at once 
                ROR R4           ; Shift right by one bit 
                ROR R3 
                ROR R2 
                ROR 
                STA R1 
                RTS

INITRAND       
                phk
                plb
                LDAL $00004E          ; Seed the random number generator 
                STA R1           ; based on delay between keypresses 
                STA R3 
                LDAL $00004F 
                STA R2 
                STA R4 
                LDX #$20         ; Generate a few random numbers 
INITLOOP        JSR RANDOM       ; to kick things off 
                DEX 
                BNE INITLOOP 
                RTS


*** from dagen brock's flapple bird

** Register preservation
_sX               dw    0
_sY               dw    0
_sA               dw    0
_storeReg         sta   _sA
                  stx   _sX
                  sty   _sY
                  rts
_loadReg          lda   _sA
                  ldx   _sX
                  ldy   _sY
                  rts

**************************************************
* Awesome PRNG thx to White Flame (aka David Holz)
**************************************************
GetRand
                  lda   _randomByte
                  beq   :doEor
                  asl
                  bcc   :noEor
:doEor            eor   #$1d
:noEor            sta   _randomByte
                  rts
_randomByte       db    0

GetRandLow
                  lda   _randomByte2
                  beq   :doEor
                  asl
                  bcc   :noEor
:doEor            eor   #$1d
:noEor            sta   _randomByte2
                  cmp   #$80
                  bcs   :hot
                  lda   #$0
                  rts
:hot              lda   #$04
                  rts

_randomByte2      db    0

; General 8bit * 8bit = 8bit multiply
; Multiplies "num1" by "num2" and returns result in .A

; by White Flame (aka David Holz) 20030207

; Input variables:
;   num1 (multiplicand)
;   num2 (multiplier), should be small for speed
;   Signedness should not matter

; .X and .Y are preserved
; num1 and num2 get clobbered

; Instead of using a bit counter, this routine ends when num2 reaches zero, thus saving iterations.
mult_num1    db   0
mult_num2    db   0

multiply
 lda #$00
 beq :enterLoop

:doAdd
 clc
 adc mult_num1

]loop
 asl mult_num1
:enterLoop ;For an accumulating multiply (.A = .A + num1*num2), set up num1 and num2, then enter here
 lsr mult_num2
 bcs :doAdd
 bne ]loop

rts