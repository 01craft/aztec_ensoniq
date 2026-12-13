; Resident SYS loader. No drive firmware, absolute paths or raw disk writes.
              org $a000
              mx %00
              jmp start
              jmp doQuit             ; $A003, either CPU mode
              jmp sector             ; $A006, emulated RWTS
              jmp saveGame           ; $A009, after the game's SAVEONE

              jmp helpKey            ; $A00C
              jmp startFrames        ; $A00F

              mx %11
helpKey       jsr $56e7
              cmp #$e1
              bcc :done
              and #$df
:done         rts
; Help returns via HOTSTART, which abandons the pending input frames.
startFrames   ldx #$ff
              txs
              jmp $6f96
              mx %00

; MVN operands are source,destination. Always return with DB=0.
copy          mac
              ldx #]1
              ldy #]2
              lda #]3-1
              mvn ]4,]5
              phk
              plb
              <<<
start         cld
              sep #$30
              mx %11
              sec
              xce
              lda $c022
              sta oldText
              lda $c034
              sta oldBorder
              lda $c036
              sta oldSpeed
              ora #$80
              sta $c036
              lda $c029
              sta oldVideo
              lda $c035
              sta oldShadow
              ora #$08             ; inhibit aux->SHR shadow during ROM COUT
              sta $c035
              jsr $c300
              clc
              xce
              rep #$30
              mx %00
              ldal $e1002c
              sta oldVector
              ldal $e1002e
              sta oldVector+2
; Ask the IIgs Memory Manager to own the complete contiguous game region
; before writing into it. GS/OS may have resident memory above bank 1.
              ldx #$0201             ; TLStartUp
              jsl $e10000
              ldx #$0203             ; MTStartUp
              jsl $e10000
              pea 0
              pea $1000
              ldx #$2003             ; GetNewID, private to this game
              jsl $e10000
              plx
              bcs memFail
              txa
              sta userID
              pea 0
              pea 0
              pea $0026             ; 38 banks, $0A through $2F inclusive
              pea 0
              pha
              pea $c003
              pea $000a
              pea 0
              ldx #$0902
              jsl $e10000
              plx
              ply
              bcs memFail
              sep #$30
              mx %11
              sec
              xce
              stz $c034
              stz $c022
              lda #$41             ; keep IIgs bank latch enabled for ProDOS Toolbox calls
              sta $c029
              lda #<packPath
              ldx #>packPath
              ldy #$e1
              jsr loadFile
              lda #<savePath
              ldx #>savePath
              ldy #$28
              jsr loadFile
              jmp boot
memFail       sta lastError
              sep #$30
              mx %11
              sec
              xce
              ldx #<needMem
              ldy #>needMem
              jmp report
needMem       asc "AZTEC NEEDS FREE BANKS $0A-$2F",00
needFile      asc "CANNOT LOAD ",00
saveFailed    asc "COULD NOT WRITE AZTEC.SAVE",00

; Stream 8K at a time, using the read count to bound each transfer.
loadFile      sta openName
              stx openName+1
              sty loadBank
              stz target
              stz target+1
              cpy #$e1
              bne :regular
              lda #$20
              sta target+1
              lda #4
              bra :size
:regular      lda #$50               ; $28:5000..8FFF = save image
              sta target+1
              lda #2
:size         sta chunks
              jsr $bf00
              db $c8
              dw openPB
              bcc :opened
              jmp badFile
:opened       lda ref
              sta dataRef
              sta closeRef
:read         jsr $bf00
              db $ca
              dw dataPB
              bcs badFile
              clc
              xce
              rep #$30
              mx %00
              lda actual
              cmp #$2000
              bne :short
              ldx #$4000
              ldy target
              dec
loadMove      mvn $00,$00
loadBank      equ loadMove+1
              phk
              plb
              sty target
              tya
              bne :next
              inc loadBank           ; low byte only changes here
:next         dec chunks
              sep #$30
              mx %11
              sec
              xce
              bne :read
; AZTEC.DATA starts with the 32K splash. Display it while streaming the
; remaining 38 banks from the very same open ProDOS reference.
              lda loadBank
              cmp #$e1
              bne :close
              lda #$c1
              sta $c029
              lda #$0a
              sta loadBank
              stz target+1
              lda #$30               ; $130 reads of 8K
              sta chunks
              inc chunks+1
              bra :read
:close        jsr $bf00
              db $cc
              dw closePB
              bcs badFile
              rts
:short        sep #$30
              mx %11
              sec
              xce
              lda #$4c
badFile       sta lastError
              stz closeRef
              jsr $bf00
              db $cc
              dw closePB
              ldx #<needFile
              ldy #>needFile
report        stx :print+1
              sty :print+2
              lda #$01             ; text mode with bank latch enabled
              sta $c029
              bit $c051
              lda #$f0
              sta $c022
              jsr $fc58
              ldx #0
:print        lda $ffff,x
              beq :detail
              jsr $fded
              inx
              bra :print
:detail       lda openName
              sta :get+1
              lda openName+1
              sta :get+2
              ora :get+1
              beq :done
              ldx #0
:get          lda $ffff,x
              cpx #0
              bne :char
              sta :len+1
              inx
              bra :get
:char         ora #$80
              jsr $fded
:len          cpx #0
              beq :done
              inx
              bra :get
:done         jsr $fd8e
              lda lastError
              jsr $fdda
              jsr $fd0c
              jmp leave

; Install the same bank-zero image as the original two-stage boot.
; Sector $13:E has a four-byte header before the $0300 routines.
boot          sei
              clc
              xce
              rep #$30
              mx %00
              ldal $285000
              cmp #$5a41
              bne :clean
              >>> copy,$5100;$4000;$400;$28;$26
              >>> copy,$5500;$0000;$1000;$28;$27
              >>> copy,$6500;$b000;$1000;$28;$27
; Track $20 also contains code and the font. Only $9200..96FF is maze state.
              >>> copy,$7700;$0200;$500;$28;$28
              sep #$20
              mx %10
              lda #$ff
              stal $2825df
              rep #$20
              mx %00
:clean        >>> copy,$3e04;$0300;$c5;$27;$00
              >>> copy,$2000;$0400;$100;$28;$00
              >>> copy,$2400;$0800;$800;$28;$00
              >>> copy,$1000;$1000;$1000;$28;$00
              >>> copy,$b000;$4000;$5000;$27;$00
              >>> copy,$0000;$9000;$1000;$28;$00
              sep #$30
              mx %11
              lda #0
              sta $c010
              jsl $0e0000
              phk
              plb
              sec
              xce
              jmp $043f

; Track x 4096 + sector x 256 selects a page of the in-memory disk.
; Preserve X (maze generation uses it), Y, P, DB and emulation mode.
sector        php
              sei
              phx
              phy
              phb
              clc
              xce
              lda $0324
              cmp #35
              bcs :end
              lsr
              lsr
              lsr
              lsr
              clc
              adc #$26
              sta :from+2
              sta :to+1
              lda $0324
              asl
              asl
              asl
              asl
              ora $0325
              sta offset+1
              lda $032c
              cmp #2
              rep #$30
              mx %00
              beq :write
              ldx offset
              ldy $0328
              lda #$00ff
:from         mvn $00,$00
              bra :done
:write        ldx $0328
              ldy offset
              lda #$00ff
:to           mvn $00,$00
:done         sep #$30
              mx %11
:end          sec
              xce
              plb
              ply
              plx
              plp
              clc
              rts

; Persist only the save sectors, independent of the installed game files.
saveGame      sei
              clc
              xce
              rep #$30
              mx %00
              >>> copy,$4000;$9000;$4000;$00;$28
              stz $4000
              >>> copy,$4000;$4001;$3fff;$00;$00
              >>> copy,$4000;$4100;$400;$26;$00
              >>> copy,$0000;$4500;$1000;$27;$00
              >>> copy,$b000;$5500;$1000;$27;$00
              >>> copy,$0200;$6700;$500;$28;$00
              lda #$5a41
              sta $4000
              sep #$30
              mx %11
              sec
              xce
              jsr $bf00
              db $c8
              dw openPB
              bcs :fail
              lda ref
              sta writeRef
              sta closeRef
              jsr $bf00
              db $cb
              dw writePB
              php
              jsr $bf00
              db $cc
              dw closePB
              bcs :badClose
              plp
              bcc :restore
              bra :fail
:badClose     plp
:fail         lda #$0b
              sta $c034
              jsr $fc58
              ldx #0
:err          lda saveFailed,x
              beq :wait
              jsr $fded
              inx
              bra :err
:wait         jsr $fd0c
              stz $c034
:restore      clc
              xce
              rep #$30
              mx %00
              >>> copy,$9000;$4000;$4000;$28;$00
              sep #$30
              mx %11
              sec
              xce
              jmp $5600

doQuit        sei
              clc
              xce
              rep #$30
              mx %00
              phk
              plb
; NTPstop only knows about music and re-enables interrupts before
; returning. Stop the tracker timer *and* every independent PCM voice
; while masked, and drain the DOC queue before releasing its handler.
              sep #$20
              mx %10
:ready        lda $c03c
              bmi :ready
              ldal $e100ca
              and #$0f
              sta $c03c
              stz $c03f
              ldx #$bf
:halt         txa
              sta $c03e
              lda #3
              sta $c03d
              dex
              cpx #$a0
              bcs :halt
:drain        lda $c03c
              bmi :drain
              lda #$e0
              sta $c03e
              lda $c03d
              stz $c03e
              lda $c03d
              bpl :drain
              ldal $e100ca
              and #$0f
              ora #$60
              sta $c03c
              rep #$20
              mx %00
              lda oldVector
              stal $e1002c
              lda oldVector+2
              stal $e1002e
leave         clc
              xce
              rep #$30
              mx %00
              lda userID
              beq :done
              pha
              ldx #$1102             ; DisposeAll for this ID alone
              jsl $e10000
              lda userID
              pha
              ldx #$2103             ; DeleteID
              jsl $e10000
:done         sec
              xce
              mx %11
              ldx #$ff
              txs
              lda oldShadow
              sta $c035
              lda oldVideo
              sta $c029
              lda oldSpeed
              sta $c036
              lda oldText
              sta $c022
              lda oldBorder
              sta $c034
              bit $c051
              bit $c010
              jsr $fc58
              jsr $bf00
              db $65
              dw quitPB
              jmp $ff69
oldText       db 0
oldBorder     db 0
oldShadow     db 0
oldSpeed      db 0
oldVideo      db 0
oldVector     adrl 0
userID        dw 0
lastError     dw 0
offset        dw 0
target        dw 0
chunks        dw 0
packPath      str "AZTEC.DATA"
savePath      str "AZTEC.SAVE"
openPB        db 3
openName      dw 0
              dw $ac00
ref           db 0
closePB       db 1
closeRef      db 0
dataPB        db 4
dataRef       db 0
              dw $4000,$2000
actual        dw 0
writePB       db 4
writeRef      db 0
              dw $4000,$4000,0
quitPB        db 4,0,0,0,0,0,0
