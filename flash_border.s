
; flash border when player is impacted, hit, etc


flash_border
            >>> push_axy_s
           ; ldx #2
]loop
            lda #$01
            stal $e0c034

]wait1
            ldal $e0C019
            bmi ]wait1
]wait2
            ldal $e0C019
            bpl ]wait2

            dex
            bne ]loop
            lda #0
            stal $e0c034
            >>> pull_axy_s


            rts