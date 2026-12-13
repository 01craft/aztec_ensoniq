; ProDOS 8 entry, also used by GS/OS Finder via System/P8.
; The resident part lives above the original engine and below its jump table.
              dsk AZTEC.SYSTEM
              org $2000
              mx %11
              sec
              jsr $fe1f
              bcc :gs
              jsr $fb39
              ldx #0
:msg          lda needGS,x
              beq :wait
              jsr $fded
              inx
              bne :msg
:wait         jsr $fd0c
              jsr $bf00
              db $65
              dw bye
bye           db 4,0,0,0,0,0,0
needGS        asc "APPLE IIGS REQUIRED",00
:gs           clc
              xce
              rep #$30
              mx %00
              ldx #resident
              ldy #$a000
              lda #last-resident-1
              mvn $00,$00
              jmp $a000
resident      putbin kernel
last          equ *
