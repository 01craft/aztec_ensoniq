full16AX             MAC
                     clc
                     xce
                     rep #$30       ; 16 bit
                     <<<

emu8AX               MAC
                     sec
                     xce
                     sep #$30 
                     <<<
* Register size macros

longa    MAC                ;16 bit accumulator & memory
         rep #$20
         <<<
;
longr    MAC                ;16 bit all registers
         rep #$30
         <<<
;
longx    MAC                ;16 bit index registers
         rep #$10
         <<<
;
shorta   MAC                ;8 bit accumulator & memory
         sep #$20
         <<<
;
shortr   MAC                ;8 bit all registers
         sep #$30
         <<<
;
shortx   MAC                ;8 bit index registers
         sep #$10
         <<<

emu_mode MAC                ; enable emulation mode
         sec
         xce
         <<<

native_mode   MAC             ; enable native mode
              clc
              xce
              <<<