.segment "PRG17": absolute

L_17A000:
    MOV         $05E0,#$06                  ; 17A000/11E00506
    OR          $05FB,#$20                  ; 17A004/16FB050120
    SPRITEMAP   L_1A8EE6                     ; 17A009/1AE68E1A
    ASMCALL     $9CB3                       ; 17A00D/D0B39C // Load some palette? (Kirby's palette?)
KST7C_StarRodLand:
    ASMCALL     $9BF7                       ; 17A010/D0F79B // Get Kirby's sub-state (0=STOP, 1=WALK, 2=DASH, 3=FALL, 4=WATER_STOP, 5=WATER_WALK, 6=SWIM, 7=LEAVE_WATER)
    TABLEJMP    #8                          ; 17A013/0F08
    .word       KST7D_StarRodIdle                    ; 17A015/25A0
    .word       KST7E_StarRodBeginWalk                    ; 17A017/BEA0
    .word       KST81_StarRodDash                ; 17A019/F7A1
    .word       KST85_StarRodFall                ; 17A01B/05A4
    .word       KST93_StarRodWaterIdle                ; 17A01D/22AA
    .word       KST94_StarRodWaterWalk                ; 17A01F/7DAA
    .word       KST95_StarRodWaterSwim                ; 17A021/33AB
    .word       L_17A91C                    ; 17A023/1CA9
KST7D_StarRodIdle:
    MOV         $05E1,#$00                  ; 17A025/11E10500
    ONTICK      KirbyTick_StarRodIdle       ; 17A029/083FA017
    ASMCALL     $8015                       ; 17A02D/D01580 // Return 0 if MSB of $05E4 is set, otherwise return 1
    JEQ         L_17A03B                    ; 17A030/0A3BA0
    ASMCALL     $801F                       ; 17A033/D01F80 // Maybe set sloped pose? (first = regular, second = slope)
    .byte       $0A                         ; 17A036/0A
    .byte       $24                         ; 17A037/24
    A_JSR       $8003                       ; 17A038/180380
L_17A03B:
    ASMCALL     $A0B2                       ; 17A03B/D0B2A0 // Set Kirby's idle pose (star rod)
L_17A03E:
    HALT                                    ; 17A03E/09

;Tick callback for Kirby state $7D (star rod, idle)
KirbyTick_StarRodIdle:
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $8b4e ; MAYBE_KirbyGroundCollision
    bcc B17_a055
    ldx #$85                         ;Star rod, falling
    jmp $8ce8 ; DoStateTransition
B17_a055:
    jsr $8b1a ; KirbyCheckDPadHorizontal
    bcc B17_a05f
    ldx #$7e                         ;Star rod, walking
    jmp $8ce8 ; DoStateTransition
B17_a05f:
    jsr $8c7d ; WillGrabOntoLadder
    bcc B17_a069
    ldx #$8b                         ;Star rod, climbing
    jmp $8ce8 ; DoStateTransition
B17_a069:
    jsr $8b10 ; IsHoldingDown
    bcc B17_a073
    ldx #$89                         ;Star rod, crouching
    jmp $8ce8 ; DoStateTransition
B17_a073:
    jsr $8ae8 ; HasJustPressedA
    bcc B17_a07d
    ldx #$83                         ;Star rod, jumping
    jmp $8ce8 ; DoStateTransition
B17_a07d:
    jsr $8af2 ; HasJustPressedB
    bcc B17_a087
    ldx #$8c                         ;Star rod attack
    jmp $8ce8 ; DoStateTransition
B17_a087:
    jsr $8a15 ; WillEnterDoor
    bcc B17_a091
    ldx #$00                         ;Entering door
    jmp $8ce8 ; DoStateTransition
B17_a091:
    jsr $8b06 ; IsHoldingUp
    bcc B17_a09b
    ldx #$8d                         ;Star rod, begin flying
    jmp $8ce8 ; DoStateTransition
B17_a09b:
    jsr $8a5d ; HasSlopeStateChanged
    bcc B17_a0a5
    ldx #$7d                         ;Star rod, idle
    jmp $8ce8 ; DoStateTransition
B17_a0a5:
    jsr $8957 ; TryDiscardCopyAbility
    bcc B17_a0af
    ldx #$01                         ;Discarding ability
    jmp $8ce8 ; DoStateTransition
B17_a0af:
    jmp $805b ; KirbyFinalize
B17_SetStarRodKirbyIdlePose:
    jsr $8ffb ; SlopeStateToIndex
    pha
    asl a
    adc #$00
    sta OBJ_pose+1
    pla
    rts

KST7E_StarRodBeginWalk:
    MOV         REG,$05F8                   ; 17A0BE/1CF805
    JEQ         KST7F_StarRodWalk                ; 17A0C1/0AC8A0
    ASMCALL     $DE4B                       ; 17A0C4/D04BDE // Play sound effect
    .byte       $31                         ; 17A0C7/31
KST7F_StarRodWalk:
    MOV         $05E1,#$01                  ; 17A0C8/11E10501
    MOV         $05BF,#$00                  ; 17A0CC/11BF0500
    ONTICK      $17A161                     ; 17A0D0/0861A117
    ASMCALL     $8015                       ; 17A0D4/D01580 // Return 0 if MSB of $05E4 is set, otherwise return 1
    JEQ         L_17A0E2                    ; 17A0D7/0AE2A0
    ASMCALL     $801F                       ; 17A0DA/D01F80 // Maybe set sloped pose? (first = regular, second = slope)
    .byte       $0A                         ; 17A0DD/0A
    .byte       $24                         ; 17A0DE/24
    A_JSR       $8003                       ; 17A0DF/180380
L_17A0E2:
    ASMCALL     $9B96                       ; 17A0E2/D0969B
L_17A0E5:
    TABLEJMP    #15                         ; 17A0E5/0F0F
    .word       L_17A105                    ; 17A0E7/05A1
    .word       L_17A105                    ; 17A0E9/05A1
    .word       L_17A105                    ; 17A0EB/05A1
    .word       L_17A125                    ; 17A0ED/25A1
    .word       L_17A130                    ; 17A0EF/30A1
    .word       L_17A135                    ; 17A0F1/35A1
    .word       L_17A135                    ; 17A0F3/35A1
    .word       L_17A135                    ; 17A0F5/35A1
    .word       L_17A140                    ; 17A0F7/40A1
    .word       L_17A130                    ; 17A0F9/30A1
    .word       L_17A14B                    ; 17A0FB/4BA1
    .word       L_17A14B                    ; 17A0FD/4BA1
    .word       L_17A14B                    ; 17A0FF/4BA1
    .word       L_17A156                    ; 17A101/56A1
    .word       L_17A130                    ; 17A103/30A1
L_17A105:
    ASMCALL     $8FF5                       ; 17A105/D0F58F // Return (frame_counter & 3)
    TABLEJMP    #4                          ; 17A108/0F04
    .word       L_17A112                    ; 17A10A/12A1
    .word       L_17A116                    ; 17A10C/16A1
    .word       L_17A11A                    ; 17A10E/1AA1
    .word       L_17A11E                    ; 17A110/1EA1
L_17A112:
    ASMCALL     $8FDC, WAIT #10             ; 17A112/DADC8F // Set pose (respect facing)
    .byte       $10                         ; 17A115/10
L_17A116:
    ASMCALL     $8FDC, WAIT #8              ; 17A116/D8DC8F // Set pose (respect facing)
    .byte       $12                         ; 17A119/12
L_17A11A:
    ASMCALL     $8FDC, WAIT #10             ; 17A11A/DADC8F // Set pose (respect facing)
    .byte       $14                         ; 17A11D/14
L_17A11E:
    ASMCALL     $8FDC, WAIT #8              ; 17A11E/D8DC8F // Set pose (respect facing)
    .byte       $12                         ; 17A121/12
L_17A122:
    A_JMP       L_17A112                    ; 17A122/1712A1

L_17A125:
    ASMCALL     $8FDC, WAIT #6              ; 17A125/D6DC8F // Set pose (respect facing)
    .byte       $16                         ; 17A128/16
L_17A129:
    INC2POSE    WAIT #6                     ; 17A129/96
    INC2POSE    WAIT #6                     ; 17A12A/96
    DEC2POSE    WAIT #6                     ; 17A12B/A6
    DEC2POSE    WAIT #6                     ; 17A12C/A6
    A_JMP       L_17A129                    ; 17A12D/1729A1

L_17A130:
    ASMCALL     $8FDC                       ; 17A130/D0DC8F // Set pose (respect facing)
    .byte       $1C                         ; 17A133/1C
    HALT                                    ; 17A134/09

L_17A135:
    ASMCALL     $8FDC, WAIT #4              ; 17A135/D4DC8F // Set pose (respect facing)
    .byte       $10                         ; 17A138/10
L_17A139:
    INC2POSE    WAIT #3                     ; 17A139/93
L_17A13A:
    INC2POSE    WAIT #4                     ; 17A13A/94
L_17A13B:
    DEC2POSE    WAIT #3                     ; 17A13B/A3
L_17A13C:
    DEC2POSE    WAIT #4                     ; 17A13C/A4
L_17A13D:
    A_JMP       L_17A139                    ; 17A13D/1739A1

L_17A140:
    ASMCALL     $8FDC, WAIT #4              ; 17A140/D4DC8F // Set pose (respect facing)
    .byte       $16                         ; 17A143/16
L_17A144:
    INC2POSE    WAIT #4                     ; 17A144/94
    INC2POSE    WAIT #4                     ; 17A145/94
    DEC2POSE    WAIT #4                     ; 17A146/A4
    DEC2POSE    WAIT #4                     ; 17A147/A4
    A_JMP       L_17A144                    ; 17A148/1744A1

L_17A14B:
    ASMCALL     $8FDC, WAIT #3              ; 17A14B/D3DC8F // Set pose (respect facing)
    .byte       $10                         ; 17A14E/10
L_17A14F:
    INC2POSE    WAIT #2                     ; 17A14F/92
    INC2POSE    WAIT #3                     ; 17A150/93
    DEC2POSE    WAIT #2                     ; 17A151/A2
    DEC2POSE    WAIT #3                     ; 17A152/A3
    A_JMP       L_17A14F                    ; 17A153/174FA1

L_17A156:
    ASMCALL     $8FDC, WAIT #3              ; 17A156/D3DC8F // Set pose (respect facing)
    .byte       $16                         ; 17A159/16
L_17A15A:
    INC2POSE    WAIT #3                     ; 17A15A/93
    INC2POSE    WAIT #3                     ; 17A15B/93
    DEC2POSE    WAIT #3                     ; 17A15C/A3
    DEC2POSE    WAIT #3                     ; 17A15D/A3
    A_JMP       L_17A15A                    ; 17A15E/175AA1

B17_a161:
    jsr $8765 ; $8765
    jsr $95cd ; SetKirbyPosition
    jsr $8bfa ; $8bfa
    bcc B17_a171
    ldx #$7d
    jmp $8ce8 ; DoStateTransition
B17_a171:
    jsr $8b4e ; MAYBE_KirbyGroundCollision
    bcc B17_a17b
    ldx #$85
    jmp $8ce8 ; DoStateTransition
B17_a17b:
    jsr $8a6c ; IsKirbyVelXZero
    bcc B17_a185
    ldx #$7d
    jmp $8ce8 ; DoStateTransition
B17_a185:
    jsr $8a78 ; $8a78
    bcc B17_a18f
    ldx #$82
    jmp $8ce8 ; DoStateTransition
B17_a18f:
    jsr $8a86 ; $8a86
    bcc B17_a199
    ldx #$80
    jmp $8ce8 ; DoStateTransition
B17_a199:
    jsr $8c7d ; WillGrabOntoLadder
    bcc B17_a1a3
    ldx #$8b
    jmp $8ce8 ; DoStateTransition
B17_a1a3:
    jsr $8b10 ; IsHoldingDown
    bcc B17_a1ad
    ldx #$89
    jmp $8ce8 ; DoStateTransition
B17_a1ad:
    jsr $8ae8 ; HasJustPressedA
    bcc B17_a1b7
    ldx #$83
    jmp $8ce8 ; DoStateTransition
B17_a1b7:
    jsr $8af2 ; HasJustPressedB
    bcc B17_a1c1
    ldx #$8c
    jmp $8ce8 ; DoStateTransition
B17_a1c1:
    jsr $8a5d ; HasSlopeStateChanged
    bcc B17_a1cb
    ldx #$7f
    jmp $8ce8 ; DoStateTransition
B17_a1cb:
    jsr $8a15 ; WillEnterDoor
    bcc B17_a1d5
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_a1d5:
    jsr $8b06 ; IsHoldingUp
    bcc B17_a1df
    ldx #$8d
    jmp $8ce8 ; DoStateTransition
B17_a1df:
    jsr $8957 ; TryDiscardCopyAbility
    bcc B17_a1e9
    ldx #$01
    jmp $8ce8 ; DoStateTransition
B17_a1e9:
    jmp $805b ; KirbyFinalize


KST80_StarRodBeginDash:
    ASMCALL     $DE4B                       ; 17A1EC/D04BDE // Play sound effect
    .byte       $37                         ; 17A1EF/37
    ASMCALL     $9952                       ; 17A1F0/D05299 // Create or replace kirby particle (slots 3 through 5) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
    .byte       $00                         ; 17A1F3/00
    .byte       $00                         ; 17A1F4/00
    .byte       $01                         ; 17A1F5/01
    .byte       $00                         ; 17A1F6/00
KST81_StarRodDash:
    MOV         $05E1,#$02                  ; 17A1F7/11E10502
    ONTICK      $17A213                     ; 17A1FB/0813A217
    ASMCALL     $8015                       ; 17A1FF/D01580 // Return 0 if MSB of $05E4 is set, otherwise return 1
    JEQ         L_17A20D                    ; 17A202/0A0DA2
    ASMCALL     $801F                       ; 17A205/D01F80 // Maybe set sloped pose? (first = regular, second = slope)
    .byte       $0A                         ; 17A208/0A
    .byte       $24                         ; 17A209/24
    A_JSR       $8003                       ; 17A20A/180380
L_17A20D:
    ASMCALL     $9BAA                       ; 17A20D/D0AA9B
    A_JMP       L_17A0E5                    ; 17A210/17E5A0

B17_a213:
    jsr $8781 ; $8781
    jsr $95cd ; SetKirbyPosition
    jsr $8bfa ; $8bfa
    bcc B17_a223
    ldx #$7d
    jmp $8ce8 ; DoStateTransition
B17_a223:
    jsr $8b4e ; MAYBE_KirbyGroundCollision
    bcc B17_a22d
    ldx #$85
    jmp $8ce8 ; DoStateTransition
B17_a22d:
    jsr $8a78 ; $8a78
    bcc B17_a237
    ldx #$82
    jmp $8ce8 ; DoStateTransition
B17_a237:
    jsr $8a4a ; $8a4a
    bcc B17_a241
    ldx #$7e
    jmp $8ce8 ; DoStateTransition
B17_a241:
    jsr $8c7d ; WillGrabOntoLadder
    bcc B17_a24b
    ldx #$8b
    jmp $8ce8 ; DoStateTransition
B17_a24b:
    jsr $8b10 ; IsHoldingDown
    bcc B17_a255
    ldx #$89
    jmp $8ce8 ; DoStateTransition
B17_a255:
    jsr $8ae8 ; HasJustPressedA
    bcc B17_a25f
    ldx #$83
    jmp $8ce8 ; DoStateTransition
B17_a25f:
    jsr $8af2 ; HasJustPressedB
    bcc B17_a269
    ldx #$8c
    jmp $8ce8 ; DoStateTransition
B17_a269:
    jsr $8a5d ; HasSlopeStateChanged
    bcc B17_a273
    ldx #$81
    jmp $8ce8 ; DoStateTransition
B17_a273:
    jsr $8a15 ; WillEnterDoor
    bcc B17_a27d
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_a27d:
    jsr $8b06 ; IsHoldingUp
    bcc B17_a287
    ldx #$8d
    jmp $8ce8 ; DoStateTransition
B17_a287:
    jsr $8957 ; TryDiscardCopyAbility
    bcc B17_a291
    ldx #$01
    jmp $8ce8 ; DoStateTransition
B17_a291:
    jmp $805b ; KirbyFinalize


KST82_StarRodSkid:
    MOV         $05E1,#$03                  ; 17A294/11E10503
    ASMCALL     $DE4B                       ; 17A298/D04BDE // Play sound effect
    .byte       $31                         ; 17A29B/31
    ONTICK      $17A2AC                     ; 17A29C/08ACA217
    ASMCALL     $8FDC                       ; 17A2A0/D0DC8F // Set pose (respect facing)
    .byte       $1E                         ; 17A2A3/1E
    ASMCALL     $9952                       ; 17A2A4/D05299 // Create or replace kirby particle (slots 3 through 5) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
    .byte       $00                         ; 17A2A7/00
    .byte       $00                         ; 17A2A8/00
    .byte       $01                         ; 17A2A9/01
    .byte       $00                         ; 17A2AA/00
    HALT                                    ; 17A2AB/09

B17_a2ac:
    jsr $879d ; $879d
    jsr $95cd ; SetKirbyPosition
    jsr $8bfa ; $8bfa
    bcc B17_a2bc
    ldx #$7d
    jmp $8ce8 ; DoStateTransition
B17_a2bc:
    jsr $8b4e ; MAYBE_KirbyGroundCollision
    bcc B17_a2c6
    ldx #$85
    jmp $8ce8 ; DoStateTransition
B17_a2c6:
    jsr $8a6c ; IsKirbyVelXZero
    bcc B17_a2d0
    ldx #$7d
    jmp $8ce8 ; DoStateTransition
B17_a2d0:
    jsr $8ae8 ; HasJustPressedA
    bcc B17_a2da
    ldx #$83
    jmp $8ce8 ; DoStateTransition
B17_a2da:
    jsr $8af2 ; HasJustPressedB
    bcc B17_a2e4
    ldx #$8c
    jmp $8ce8 ; DoStateTransition
B17_a2e4:
    jmp $805b ; KirbyFinalize


KST83_StarRodJump:
    MOV         $05E1,#$04                  ; 17A2E7/11E10504
    ONTICK      $17A30C                     ; 17A2EB/080CA317
    MOV         VAR0,#$00                   ; 17A2EF/0D0000
    ASMCALL     $885C                       ; 17A2F2/D05C88 // Set Kirby's Y velocity
    .word       $FB80                       ; 17A2F5/80FB
    ASMCALL     $DE4B                       ; 17A2F7/D04BDE // Play sound effect
    .byte       $04                         ; 17A2FA/04
    WAIT        #30                         ; 17A2FB/061E
KST84_StarRodJumpPeak:
    ASMCALL     $885C                       ; 17A2FD/D05C88 // Set Kirby's Y velocity
    .word       $FF50                       ; 17A300/50FF
    ONTICK      $17A316                     ; 17A302/0816A317
    WAIT        #5                          ; 17A306/0605
L_17A308:
    ASMCALL     $884D                       ; 17A308/D04D88 // Zero Kirby's Y velocity
    HALT                                    ; 17A30B/09

B17_a30c:
    jsr $8a40 ; $8a40
    bcc B17_a316
    ldx #$84
    jmp $8ce8 ; DoStateTransition
B17_a316:
    ldy #$0f
    jsr $87ba ; MAYBE_KirbyGravity
    jsr $9c5a ; SetKirbyDirection
    jsr $8112 ; GetKirbyVelXAbs
    jsr $873e ; $873e
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $8bd3 ; $8bd3
    bcc B17_a334
    ldx #$85
    jmp $8ce8 ; DoStateTransition
B17_a334:
    jsr $8c61 ; $8c61
    bcc B17_a33e
    ldx #$85
    jmp $8ce8 ; DoStateTransition
B17_a33e:
    jsr $8bab ; $8bab
    bcc B17_a348
    ldx #$7c
    jmp $8ce8 ; DoStateTransition
B17_a348:
    jsr $8c7d ; WillGrabOntoLadder
    bcc B17_a352
    ldx #$8b
    jmp $8ce8 ; DoStateTransition
B17_a352:
    jsr $8af2 ; HasJustPressedB
    bcc B17_a35c
    ldx #$8c
    jmp $8ce8 ; DoStateTransition
B17_a35c:
    jsr $89d9 ; HasJustEnteredWater
    bcc B17_a366
    ldx #$92
    jmp $8ce8 ; DoStateTransition
B17_a366:
    jsr $8a15 ; WillEnterDoor
    bcc B17_a370
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_a370:
    jsr $8b06 ; IsHoldingUp
    bcc B17_a37a
    ldx #$8d
    jmp $8ce8 ; DoStateTransition
B17_a37a:
    jsr $a383 ; $a383
    jsr $a391 ; $a391
    jmp $805b ; KirbyFinalize
    
B17_a383:
    lda OBJ_var0+1
    inc OBJ_var0+1
    and #$07
    asl a
    adc #$44
    jmp $8fcf ; $8fcf
B17_a391:
    lda OBJ_pose+1
    sec
    sbc #$44
    tax
    ldy $a3b6,x
    beq B17_a3a5
    lda $a3a6,x
    ldx #$02
    jmp $9c72 ; GetKirbyHitbox
B17_a3a5:
    rts 

;a3a6
.byte $C6,$C6,$CD,$D4,$DB,$E2,$E9,$F0
.byte $F7,$FE,$F0,$E9,$E2,$DB,$D4,$CD
;a3b6
.byte $A3,$A3,$A3,$A3,$A3,$A3,$A3,$A3
.byte $A3,$A3,$A3,$A3,$A3,$A3,$A3,$A3
.byte $04,$00,$00,$F6,$FF,$0C,$08,$04
.byte $08,$00,$F8,$FF,$0A,$0A,$04,$F8
.byte $FF,$F8,$FF,$0A,$0A,$04,$0A,$00
.byte $00,$00,$08,$0C,$04,$F6,$FF,$00
.byte $00,$08,$0C,$04,$08,$00,$08,$00
.byte $0A,$0A,$04,$F8,$FF,$08,$00,$0A
.byte $0A,$04,$00,$00,$0A,$00,$0C,$08
.byte $04,$00,$00,$0A,$00,$0C,$08


KST85_StarRodFall:
    MOV         $05E1,#$05                  ; 17A405/11E10505
    ONTICK      $17A428                     ; 17A409/0828A417
    ASMCALL     $8015                       ; 17A40D/D01580 // Return 0 if MSB of $05E4 is set, otherwise return 1
    JEQ         L_17A41B                    ; 17A410/0A1BA4
    ASMCALL     $801F                       ; 17A413/D01F80 // Maybe set sloped pose? (first = regular, second = slope)
    .byte       $0A                         ; 17A416/0A
    .byte       $24                         ; 17A417/24
    A_JSR       $8003                       ; 17A418/180380
L_17A41B:
    SETPOSE     #$20                        ; 17A41B/5020
L_17A41D:
    ASMCALL     $9D82, WAIT #1              ; 17A41D/D1829D // Check if Kirby's Y velocity is negative (moving upwards)
L_17A420:
    JNE         L_17A41D                    ; 17A420/0B1DA4
    WAIT        #28                         ; 17A423/061C
L_17A425:
    A_JMP       L_17A49C                    ; 17A425/179CA4

B17_a428:
    ldy #$0f
    jsr $87ba ; MAYBE_KirbyGravity
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $8112 ; GetKirbyVelXAbs
    jsr $873e ; $873e
    jsr $95cd ; SetKirbyPosition
    jsr $9034 ; $9034
    jsr $8bab ; $8bab
    bcc B17_a449
    ldx #$7c
    jmp $8ce8 ; DoStateTransition
B17_a449:
    jsr $8bd3 ; $8bd3
    bcc B17_a453
    ldx #$85
    jmp $8ce8 ; DoStateTransition
B17_a453:
    jsr $88d5 ; $88d5
    bcc B17_a45d
    ldx #$85
    jmp $8ce8 ; DoStateTransition
B17_a45d:
    jsr $8c7d ; WillGrabOntoLadder
    bcc B17_a467
    ldx #$8b
    jmp $8ce8 ; DoStateTransition
B17_a467:
    jsr $8af2 ; HasJustPressedB
    bcc B17_a471
    ldx #$8c
    jmp $8ce8 ; DoStateTransition
B17_a471:
    jsr $89d9 ; HasJustEnteredWater
    bcc B17_a47b
    ldx #$92
    jmp $8ce8 ; DoStateTransition
B17_a47b:
    jsr $8a15 ; WillEnterDoor
    bcc B17_a485
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_a485:
    jsr $8b06 ; IsHoldingUp
    bcc B17_a48f
    ldx #$8d
    jmp $8ce8 ; DoStateTransition
B17_a48f:
    jsr $8957 ; TryDiscardCopyAbility
    bcc B17_a499
    ldx #$01
    jmp $8ce8 ; DoStateTransition
B17_a499:
    jmp $805b ; KirbyFinalize


L_17A49C:
    MOV         $05E1,#$05                  ; 17A49C/11E10505
    ASMCALL     $9EE1                       ; 17A4A0/D0E19E // Clear "landed head-first on enemy" flag
    ONTICK      $17A4AA                     ; 17A4A3/08AAA417
    SETPOSE     #$22                        ; 17A4A7/5022
    HALT                                    ; 17A4A9/09

B17_a4aa:
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $8112 ; GetKirbyVelXAbs
    jsr $873e ; $873e
    jsr $95cd ; SetKirbyPosition
    jsr $a51b ; $a51b
    jsr $940e ; $940e
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $8bab ; $8bab
    bcc B17_a4cc
    ldx #$87
    jmp $8ce8 ; DoStateTransition
B17_a4cc:
    jsr $8bd3 ; $8bd3
    bcc B17_a4d6
    ldx #$85
    jmp $8ce8 ; DoStateTransition
B17_a4d6:
    jsr $88ca ; HasLandedHeadFirstOnEnemy
    bcc B17_a4e0
    ldx #$86
    jmp $8ce8 ; DoStateTransition
B17_a4e0:
    jsr $8af2 ; HasJustPressedB
    bcc B17_a4ea
    ldx #$8c
    jmp $8ce8 ; DoStateTransition
B17_a4ea:
    jsr $8c7d ; WillGrabOntoLadder
    bcc B17_a4f4
    ldx #$8b
    jmp $8ce8 ; DoStateTransition
B17_a4f4:
    jsr $8b06 ; IsHoldingUp
    bcc B17_a4fe
    ldx #$8d
    jmp $8ce8 ; DoStateTransition
B17_a4fe:
    jsr $89d9 ; HasJustEnteredWater
    bcc B17_a508
    ldx #$92
    jmp $8ce8 ; DoStateTransition
B17_a508:
    jsr $8a15 ; WillEnterDoor
    bcc B17_a512
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_a512:
    jsr $a51b ; $a51b
    jsr $9420 ; Kirby_DamageEnemyCollision
    jmp $805b ; KirbyFinalize
B17_a51b:
    lda #$24
    ldy #$a5
    ldx #$02
    jmp $9c72 ; GetKirbyHitbox

; a524
.byte $06,$00,$00,$00,$00,$04,$08


KST86_StarRodLandHeadEnemy:
    ASMCALL     $885C                       ; 17A52B/D05C88 // Set Kirby's Y velocity
    .word       $FD40                       ; 17A52E/40FD
    ONTICK      $17A537                     ; 17A530/0837A517
    SETPOSE     #$22                        ; 17A534/5022
    HALT                                    ; 17A536/09

B17_a537:
    ldy #$0f
    jsr $87ba ; MAYBE_KirbyGravity
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $8112 ; GetKirbyVelXAbs
    jsr $873e ; $873e
    jsr $95cd ; SetKirbyPosition
    jsr $9034 ; $9034
    jsr $8bab ; $8bab
    bcc B17_a558
    ldx #$7c
    jmp $8ce8 ; DoStateTransition
B17_a558:
    jsr $8bd3 ; $8bd3
    bcc B17_a562
    ldx #$85
    jmp $8ce8 ; DoStateTransition
B17_a562:
    jsr $88c1 ; IsKirbyNotFalling
    bcc B17_a56c
    ldx #$85
    jmp $8ce8 ; DoStateTransition
B17_a56c:
    jsr $8c7d ; WillGrabOntoLadder
    bcc B17_a576
    ldx #$8b
    jmp $8ce8 ; DoStateTransition
B17_a576:
    jsr $8af2 ; HasJustPressedB
    bcc B17_a580
    ldx #$8c
    jmp $8ce8 ; DoStateTransition
B17_a580:
    jsr $89d9 ; HasJustEnteredWater
    bcc B17_a58a
    ldx #$92
    jmp $8ce8 ; DoStateTransition
B17_a58a:
    jsr $8a15 ; WillEnterDoor
    bcc B17_a594
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_a594:
    jsr $8b06 ; IsHoldingUp
    bcc B17_a59e
    ldx #$8d
    jmp $8ce8 ; DoStateTransition
B17_a59e:
    jsr $8957 ; TryDiscardCopyAbility
    bcc B17_a5a8
    ldx #$01
    jmp $8ce8 ; DoStateTransition
B17_a5a8:
    jmp $805b ; KirbyFinalize


KST87_StarRodLandHead:
    MOV         $05E1,#$05                  ; 17A5AB/11E10505
    MOV         $05E4,#$FF                  ; 17A5AF/11E405FF
    ONTICK      $17A5CC                     ; 17A5B3/08CCA517
    ASMCALL     $DE4B                       ; 17A5B7/D04BDE // Play sound effect
    .byte       $55                         ; 17A5BA/55
    ASMCALL     $9952                       ; 17A5BB/D05299 // Create or replace kirby particle (slots 3 through 5) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
    .byte       $00                         ; 17A5BE/00
    .byte       $00                         ; 17A5BF/00
    .byte       $00                         ; 17A5C0/00
    .byte       $00                         ; 17A5C1/00
    ASMCALL     $8FDC                       ; 17A5C2/D0DC8F // Set pose (respect facing)
    .byte       $22                         ; 17A5C5/22
    ASMCALL     $885C                       ; 17A5C6/D05C88 // Set Kirby's Y velocity
    .word       $FD40                       ; 17A5C9/40FD
    HALT                                    ; 17A5CB/09

B17_a5cc:
    ldy #$10
    jsr $87ba ; MAYBE_KirbyGravity
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $8bab ; $8bab
    bcc B17_a5e1
    ldx #$7c
    jmp $8ce8 ; DoStateTransition
B17_a5e1:
    jsr $8b06 ; IsHoldingUp
    bcc B17_a5eb
    ldx #$8d
    jmp $8ce8 ; DoStateTransition
B17_a5eb:
    jsr $89d9 ; HasJustEnteredWater
    bcc B17_a5f5
    ldx #$92
    jmp $8ce8 ; DoStateTransition
B17_a5f5:
    jmp $805b ; KirbyFinalize


KST88_StarRodDropThrough:
    MOV         $05E1,#$05                  ; 17A5F8/11E10505
    ONTICK      $17A609                     ; 17A5FC/0809A617
    ASMCALL     $8FDC                       ; 17A600/D0DC8F // Set pose (respect facing)
    .byte       $20                         ; 17A603/20
    WAIT        #16                         ; 17A604/0610
    A_JMP       KST7C_StarRodLand                    ; 17A606/1710A0

B17_a609:
    ldy #$0f
    jsr $87ba ; MAYBE_KirbyGravity
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jmp $805b ; KirbyFinalize


KST89_StarRodCrouch:
    MOV         $05E1,#$06                  ; 17A617/11E10506
    ASMCALL     $DE4B                       ; 17A61B/D04BDE // Play sound effect
    .byte       $0D                         ; 17A61E/0D
    ONTICK      $17A624                     ; 17A61F/0824A617
    HALT                                    ; 17A623/09

B17_a624:
    jsr $8112 ; GetKirbyVelXAbs
    jsr $9899 ; $9899
    lda #$00
    jsr $8597 ; $8597
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $8b4e ; MAYBE_KirbyGroundCollision
    bcc B17_a63f
    ldx #$85
    jmp $8ce8 ; DoStateTransition
B17_a63f:
    jsr $8ade ; IsPressingAB
    bcc B17_a649
    ldx #$8a
    jmp $8ce8 ; DoStateTransition
B17_a649:
    jsr $8980 ; $8980
    bcc B17_a653
    ldx #$88
    jmp $8ce8 ; DoStateTransition
B17_a653:
    jsr $8a36 ; IsNotHoldingDown
    bcc B17_a65d
    ldx #$7c
    jmp $8ce8 ; DoStateTransition
B17_a65d:
    jsr $a663 ; $a663
    jmp $805b ; KirbyFinalize
B17_a663:
    jsr $8ffb ; SlopeStateToIndex
    asl a
    adc #$24
    jmp $8fe6 ; SetPoseWithFacing


KST8A_StarRodSlideAttack:
    MOV         $05E1,#$07                  ; 17A66C/11E10507
    ASMCALL     $DE4B                       ; 17A670/D04BDE // Play sound effect
    .byte       $38                         ; 17A673/38
    ONTICK      $17A68A                     ; 17A674/088AA617
    ASMCALL     $9952                       ; 17A678/D05299 // Create or replace kirby particle (slots 3 through 5) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
    .byte       $00                         ; 17A67B/00
    .byte       $00                         ; 17A67C/00
    .byte       $01                         ; 17A67D/01
    .byte       $00                         ; 17A67E/00
    ASMCALL     $8710                       ; 17A67F/D01087 // Set Kirby's X velocity
    .word       $02B3                       ; 17A682/B302
    ASMCALL     $8FDC, WAIT #2              ; 17A684/D2DC8F // Set pose (respect facing)
    .byte       $2E                         ; 17A687/2E
L_17A688:
    INC2POSE                                ; 17A688/90
    HALT                                    ; 17A689/09

B17_a68a:
    jsr $8112 ; GetKirbyVelXAbs
    jsr $9899 ; $9899
    lda #$00
    jsr $8597 ; $8597
    jsr $95cd ; SetKirbyPosition
    jsr $a6bf ; $a6bf
    jsr $9420 ; Kirby_DamageEnemyCollision
    jsr $8bfa ; $8bfa
    bcc B17_a6a8
    ldx #$7d
    jmp $8ce8 ; DoStateTransition
B17_a6a8:
    jsr $8b4e ; MAYBE_KirbyGroundCollision
    bcc B17_a6b2
    ldx #$85
    jmp $8ce8 ; DoStateTransition
B17_a6b2:
    jsr $8a23 ; IsDoneSliding
    bcc B17_a6bc
    ldx #$7d
    jmp $8ce8 ; DoStateTransition
B17_a6bc:
    jmp $805b ; KirbyFinalize
B17_a6bf:
    lda OBJ_pose+1
    sec
    sbc #$2e
    tax
    lda $a6d1,x
    ldy $a6d5,x
    ldx #$02
    jmp $9c72 ; GetKirbyHitbox
;a6d1
.byte $D9,$E0,$E7,$EE,$A6,$A6,$A6,$A6
.byte $04,$FB,$FF,$08,$00,$0D,$0D,$04
.byte $05,$00,$08,$00,$0D,$0D,$01,$06
.byte $00,$05,$00,$04,$02,$01,$FA,$FF
.byte $05,$00,$04,$02

KST8B_StarRodLadder:
    MOV         $05E1,#$08                  ; 17A6F5/11E10508
    ONTICK      $17A709                     ; 17A6F9/0809A717
    ASMCALL     $86FB                       ; 17A6FD/D0FB86 // Zero Kirby's X velocity
    MOV         VAR2,#$0A                   ; 17A700/0D020A
    MOV         VAR3,#$03                   ; 17A703/0D0303
    SETPOSE     #$7A                        ; 17A706/507A
    HALT                                    ; 17A708/09

B17_a709:
    lda temp_pad1_hold
    and #$08
    beq B17_a74e
    ldx OBJ_store_x_lo+1
    lda OBJ_store_x_hi+1
    sta temp_x_hi
    lda OBJ_store_y_lo+1
    clc
    adc #$f9
    tay
    lda OBJ_store_y_hi+1
    adc #$ff
    sta temp_y_hi
    jsr $ed9c ; GetTileFlagsAND1F
    cmp #$02
    beq B17_a75a
    dec OBJ_var2+1
    bpl B17_a744
    dec OBJ_var3+1
    bpl B17_a73b
    lda #$03
    sta OBJ_var3+1
B17_a73b:
    ldx OBJ_var3+1
    lda $a7b1,x
    sta OBJ_var2+1
B17_a744:
    ldx OBJ_var3+1
    ldy $a7b5,x
    ldx #$00
    beq B17_a75e
B17_a74e:
    lda temp_pad1_hold
    and #$04
    beq B17_a75a
    ldy #$7a
    ldx #$01
    bne B17_a75e
B17_a75a:
    ldx #$02
    bne B17_a761
B17_a75e:
    sty OBJ_pose+1
B17_a761:
    txa
    pha
    lda $a7b9,x
    sta kirby_vel_y+0
    lda $a7bc,x
    sta kirby_vel_y+1
    jsr $95cd ; SetKirbyPosition
    pla
    cmp #$02
    bcs B17_a7a8
    tax
    lda OBJ_store_y_lo+1
    clc
    adc $a7bf,x
    tay
    lda OBJ_store_y_hi+1
    adc $a7c1,x
    sta temp_y_hi
    ldx OBJ_store_x_lo+1
    lda OBJ_store_x_hi+1
    sta temp_x_hi
    jsr $ed9c ; GetTileFlagsAND1F
    cmp #$01
    beq B17_a7a8
B17_a797:
    lda #$17
    sta script_bank
    lda #$10
    ldy #$a0
    ldx #$01
    jsr $cca7 ; OBJ_TryReplaceScriptPc
    jmp $805b ; KirbyFinalize
B17_a7a8:
    lda temp_pad1_hold
    and #$03
    bne B17_a797
    jmp $805b ; KirbyFinalize
; a7b1
.byte $04,$0A,$04,$0A,$79,$78,$79,$77
.byte $CD,$33,$00,$FE,$01,$00,$06,$07
.byte $00,$00

KST8C_StarRodAttack:
    MOV         $05E1,#$0C                  ; 17A7C3/11E1050C
    ONTICK      $17A7FB                     ; 17A7C7/08FBA717
    ASMCALL     $8FDC, WAIT #2              ; 17A7CB/D2DC8F // Set pose (respect facing)
    .byte       $32                         ; 17A7CE/32
L_17A7CF:
    INC2POSE    WAIT #2                     ; 17A7CF/92
L_17A7D0:
    INC2POSE    WAIT #1                     ; 17A7D0/91
L_17A7D1:
    ASMCALL     $DE4B                       ; 17A7D1/D04BDE // Play sound effect
    .byte       $47                         ; 17A7D4/47
    ASMCALL     $99EA                       ; 17A7D5/D0EA99 // Create kirby projectile (slots 6 through 8) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
    .byte       $08                         ; 17A7D8/08
    .byte       $00                         ; 17A7D9/00
    .byte       $0D                         ; 17A7DA/0D
    .byte       $00                         ; 17A7DB/00
    INC2POSE    WAIT #1                     ; 17A7DC/91
L_17A7DD:
    INC2POSE    WAIT #1                     ; 17A7DD/91
L_17A7DE:
    ASMCALL     $9952                       ; 17A7DE/D05299 // Create or replace kirby particle (slots 3 through 5) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
    .byte       $00                         ; 17A7E1/00
    .byte       $08                         ; 17A7E2/08
    .byte       $06                         ; 17A7E3/06
    .byte       $00                         ; 17A7E4/00
    INC2POSE    WAIT #1                     ; 17A7E5/91
L_17A7E6:
    ONTICK      $17A7F1                     ; 17A7E6/08F1A717
    INC2POSE    WAIT #2                     ; 17A7EA/92
L_17A7EB:
    INC2POSE    WAIT #2                     ; 17A7EB/92
L_17A7EC:
    INC2POSE    WAIT #4                     ; 17A7EC/94
L_17A7ED:
    DEC2POSE    WAIT #2                     ; 17A7ED/A2
L_17A7EE:
    A_JMP       KST7C_StarRodLand                    ; 17A7EE/1710A0

B17_a7f1:
    jsr $8af2 ; HasJustPressedB
    bcc B17_a7fb
    ldx #$8c
    jmp $8ce8 ; DoStateTransition
B17_a7fb:
    jsr $872a ; KirbyAccelX
    jsr $a827 ; $a827
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $9016 ; MAYBE_KirbyCeilingFloorCollision
    jsr $904a ; TODO_OtherKirbyMapCollision
    jsr $89d9 ; HasJustEnteredWater
    bcc B17_a817
    ldx #$92
    jmp $8ce8 ; DoStateTransition
B17_a817:
    jsr $89e6 ; HasJustLeftWater
    bcc B17_a821
    ldx #$96
    jmp $8ce8 ; DoStateTransition
B17_a821:
    jsr $a836 ; $a836
    jmp $805b ; KirbyFinalize
B17_a827:
    ldx kirby_underwater_flag
    beq B17_a82e
    ldx #$01
B17_a82e:
    ldy $a834,x
    jmp $87ba ; MAYBE_KirbyGravity
;a834
.byte $0F,$02
B17_a836:
    lda OBJ_pose+1
    sec
    sbc #$32
    tax
    ldy $a85d,x
    beq B17_a84a
    lda $a84b,x
    ldx #$07
    jmp $9c72 ; GetKirbyHitbox
B17_a84a:
    rts
;a84b
.byte $00,$00,$6F,$6F,$76,$7D,$84,$8B
.byte $8B,$84,$7D,$76,$00,$00,$00,$00
.byte $00,$00,$00,$00,$A8,$A8,$A8,$A8
.byte $A8,$A8,$A8,$A8,$A8,$A8,$00,$00
.byte $00,$00,$00,$00,$04,$00,$00,$F6
.byte $FF,$04,$04,$04,$08,$00,$F8,$FF
.byte $04,$04,$04,$F8,$FF,$F8,$FF,$04
.byte $04,$04,$08,$00,$08,$00,$04,$04
.byte $04,$F8,$FF,$08,$00,$04,$04


KST8D_StarRodHoverBegin:
    ASMCALL     $DE4B                       ; 17A892/D04BDE // Play sound effect
    .byte       $30                         ; 17A895/30
    ONTICK      $17A8A2                     ; 17A896/08A2A817
    SETPOSE     #$64, WAIT #6               ; 17A89A/5664
L_17A89C:
    INC2POSE    WAIT #6                     ; 17A89C/96
L_17A89D:
    INC2POSE    WAIT #6                     ; 17A89D/96
L_17A89E:
    INC2POSE    WAIT #6                     ; 17A89E/96
L_17A89F:
    A_JMP       L_17A91C                    ; 17A89F/171CA9

B17_a8a2:
    jsr $88b0 ; $88b0
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $8112 ; GetKirbyVelXAbs
    jsr $8758 ; $8758
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $904a ; TODO_OtherKirbyMapCollision
    jsr $9016 ; MAYBE_KirbyCeilingFloorCollision
    jsr $8a15 ; WillEnterDoor
    bcc B17_a8c7
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_a8c7:
    jmp $805b ; KirbyFinalize


KST8E_StarRodHoverRise:
    MOV         $05E1,#$0D                  ; 17A8CA/11E1050D
    ONTICK      $17A8DE                     ; 17A8CE/08DEA817
L_17A8D2:
    SETPOSE     #$6C, WAIT #4               ; 17A8D2/546C
    INC2POSE    WAIT #4                     ; 17A8D4/94
    ASMCALL     $9D72                       ; 17A8D5/D0729D // Is holding Up outside water
    JNE         L_17A8D2                    ; 17A8D8/0BD2A8
    A_JMP       L_17A91C                    ; 17A8DB/171CA9

B17_a8de:
    ldy #$08
    jsr $87ba ; MAYBE_KirbyGravity
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $8112 ; GetKirbyVelXAbs
    jsr $8758 ; $8758
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $9016 ; MAYBE_KirbyCeilingFloorCollision
    jsr $904a ; TODO_OtherKirbyMapCollision
    jsr $8af2 ; HasJustPressedB
    bcc B17_a905
    ldx #$91
    jmp $8ce8 ; DoStateTransition
B17_a905:
    jsr $89d9 ; HasJustEnteredWater
    bcc B17_a90f
    ldx #$8f
    jmp $8ce8 ; DoStateTransition
B17_a90f:
    jsr $8a15 ; WillEnterDoor
    bcc B17_a919
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_a919:
    jmp $805b ; KirbyFinalize


L_17A91C:
    MOV         $05E1,#$0D                  ; 17A91C/11E1050D
    ONTICK      $17A92E                     ; 17A920/082EA917
L_17A924:
    SETPOSE     #$6C                        ; 17A924/506C
    WAIT        #20                         ; 17A926/0614
    INC2POSE                                ; 17A928/90
    WAIT        #20                         ; 17A929/0614
    A_JMP       L_17A924                    ; 17A92B/1724A9

B17_a92e:
    ldy #$01
    jsr $87ba ; MAYBE_KirbyGravity
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $8112 ; GetKirbyVelXAbs
    jsr $8758 ; $8758
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $9016 ; MAYBE_KirbyCeilingFloorCollision
    jsr $904a ; TODO_OtherKirbyMapCollision
    jsr $894d ; IsHoldingUpOrA
    bcc B17_a955
    ldx #$8e
    jmp $8ce8 ; DoStateTransition
B17_a955:
    jsr $8af2 ; HasJustPressedB
    bcc B17_a95f
    ldx #$91
    jmp $8ce8 ; DoStateTransition
B17_a95f:
    jsr $89d9 ; HasJustEnteredWater
    bcc B17_a969
    ldx #$8f
    jmp $8ce8 ; DoStateTransition
B17_a969:
    jsr $8a15 ; WillEnterDoor
    bcc B17_a973
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_a973:
    jmp $805b ; KirbyFinalize

KST8F_StarRodHoverUnderwater:
    MOV         $05E1,#$0D                  ; 17A976/11E1050D
    ASMCALL     $988D                       ; 17A97A/D08D98 // Set Kirby's underwater flag
    ONTICK      $17A98A                     ; 17A97D/088AA917
    SETPOSE     #$6E                        ; 17A981/506E
    HALT                                    ; 17A983/09

KST90_StarRodHoverWaterSurface:
    ASMCALL     $9893                       ; 17A984/D09398 // Clear Kirby's underwater flag
    A_JMP       L_17A91C                    ; 17A987/171CA9

B17_a98a:
    ldy #$0c
    jsr $87ba ; MAYBE_KirbyGravity
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $8112 ; GetKirbyVelXAbs
    jsr $8758 ; $8758
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $9016 ; MAYBE_KirbyCeilingFloorCollision
    jsr $904a ; TODO_OtherKirbyMapCollision
    jsr $8af2 ; HasJustPressedB
    bcc B17_a9b1
    ldx #$91
    jmp $8ce8 ; DoStateTransition
B17_a9b1:
    jsr $89e6 ; HasJustLeftWater
    bcc B17_a9bb
    ldx #$90
    jmp $8ce8 ; DoStateTransition
B17_a9bb:
    jsr $8a15 ; WillEnterDoor
    bcc B17_a9c5
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_a9c5:
    jmp $805b ; KirbyFinalize

KST91_StarRodHoverSpit:
    MOV         $05E1,#$0A                  ; 17A9C8/11E1050A
    ONTICK      $17A9EB                     ; 17A9CC/08EBA917
    ASMCALL     $99EA                       ; 17A9D0/D0EA99 // Create kirby projectile (slots 6 through 8) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
    .byte       $08                         ; 17A9D3/08
    .byte       $00                         ; 17A9D4/00
    .byte       $05                         ; 17A9D5/05
    .byte       $00                         ; 17A9D6/00
    ASMCALL     $DE4B                       ; 17A9D7/D04BDE // Play sound effect
    .byte       $1A                         ; 17A9DA/1A
    ASMCALL     $8FDC, WAIT #12             ; 17A9DB/DCDC8F // Set pose (respect facing)
    .byte       $6A                         ; 17A9DE/6A
L_17A9DF:
    DEC2POSE    WAIT #4                     ; 17A9DF/A4
L_17A9E0:
    DEC2POSE    WAIT #4                     ; 17A9E0/A4
L_17A9E1:
    DEC2POSE    WAIT #4                     ; 17A9E1/A4
L_17A9E2:
    ASMCALL     $9D72                       ; 17A9E2/D0729D // Is holding Up outside water
    JNE         KST8D_StarRodHoverBegin                    ; 17A9E5/0B92A8
    A_JMP       KST7C_StarRodLand                    ; 17A9E8/1710A0

B17_a9eb:
    ldy #$01
    jsr $87ba ; MAYBE_KirbyGravity
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $8112 ; GetKirbyVelXAbs
    jsr $8758 ; $8758
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $9016 ; MAYBE_KirbyCeilingFloorCollision
    jsr $904a ; TODO_OtherKirbyMapCollision
    jsr $89d9 ; HasJustEnteredWater
    bcc B17_aa12
    ldx #$92
    jmp $8ce8 ; DoStateTransition
B17_aa12:
    jmp $805b ; KirbyFinalize


KST92_StarRodWaterEnter:
    ASMCALL     $9883                       ; 17AA15/D08398 // Set swimming flag??
    ASMCALL     $9952                       ; 17AA18/D05299 // Create or replace kirby particle (slots 3 through 5) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
    .byte       $00                         ; 17AA1B/00
    .byte       $F8                         ; 17AA1C/F8
    .byte       $04                         ; 17AA1D/04
    .byte       $00                         ; 17AA1E/00
    A_JMP       KST7C_StarRodLand                    ; 17AA1F/1710A0

KST93_StarRodWaterIdle:
    MOV         $05E1,#$00                  ; 17AA22/11E10500
    MOV         $05E4,#$FF                  ; 17AA26/11E405FF
    ONTICK      $17AA32                     ; 17AA2A/0832AA17
    ASMCALL     $A0B2                       ; 17AA2E/D0B2A0 // Set Kirby's idle pose (star rod)
    HALT                                    ; 17AA31/09

B17_aa32:
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $8b4e ; MAYBE_KirbyGroundCollision
    bcc B17_aa48
    ldx #$95
    jmp $8ce8 ; DoStateTransition
B17_aa48:
    jsr $8af2 ; HasJustPressedB
    bcc B17_aa52
    ldx #$8c
    jmp $8ce8 ; DoStateTransition
B17_aa52:
    jsr $89f7 ; $89f7
    bcc B17_aa5c
    ldx #$95
    jmp $8ce8 ; DoStateTransition
B17_aa5c:
    jsr $8b1a ; KirbyCheckDPadHorizontal
    bcc B17_aa66
    ldx #$94
    jmp $8ce8 ; DoStateTransition
B17_aa66:
    jsr $8a15 ; WillEnterDoor
    bcc B17_aa70
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_aa70:
    jsr $8957 ; TryDiscardCopyAbility
    bcc B17_aa7a
    ldx #$01
    jmp $8ce8 ; DoStateTransition
B17_aa7a:
    jmp $805b ; KirbyFinalize


KST94_StarRodWaterWalk:
    MOV         $05E1,#$01                  ; 17AA7D/11E10501
    MOV         $05E4,#$FF                  ; 17AA81/11E405FF
    ONTICK      $17AABD                     ; 17AA85/08BDAA17
    ASMCALL     $9B96                       ; 17AA89/D0969B
    TABLEJMP    #10                         ; 17AA8C/0F0A
    .word       L_17AAA2                    ; 17AA8E/A2AA
    .word       L_17AAA2                    ; 17AA90/A2AA
    .word       L_17AAA2                    ; 17AA92/A2AA
    .word       L_17AAAD                    ; 17AA94/ADAA
    .word       L_17AAB8                    ; 17AA96/B8AA
    .word       L_17AAA2                    ; 17AA98/A2AA
    .word       L_17AAA2                    ; 17AA9A/A2AA
    .word       L_17AAA2                    ; 17AA9C/A2AA
    .word       L_17AAAD                    ; 17AA9E/ADAA
    .word       L_17AAB8                    ; 17AAA0/B8AA
L_17AAA2:
    ASMCALL     $8FDC, WAIT #10             ; 17AAA2/DADC8F // Set pose (respect facing)
    .byte       $10                         ; 17AAA5/10
L_17AAA6:
    INC2POSE    WAIT #8                     ; 17AAA6/98
    INC2POSE    WAIT #10                    ; 17AAA7/9A
    DEC2POSE    WAIT #8                     ; 17AAA8/A8
    DEC2POSE    WAIT #10                    ; 17AAA9/AA
    A_JMP       L_17AAA6                    ; 17AAAA/17A6AA

L_17AAAD:
    ASMCALL     $8FDC, WAIT #6              ; 17AAAD/D6DC8F // Set pose (respect facing)
    .byte       $16                         ; 17AAB0/16
L_17AAB1:
    INC2POSE    WAIT #6                     ; 17AAB1/96
    INC2POSE    WAIT #6                     ; 17AAB2/96
    DEC2POSE    WAIT #6                     ; 17AAB3/A6
    DEC2POSE    WAIT #6                     ; 17AAB4/A6
    A_JMP       L_17AAB1                    ; 17AAB5/17B1AA

L_17AAB8:
    ASMCALL     $8FDC                       ; 17AAB8/D0DC8F // Set pose (respect facing)
    .byte       $1C                         ; 17AABB/1C
    HALT                                    ; 17AABC/09

B17_aabd:
    jsr $8112 ; GetKirbyVelXAbs
    jsr $98c3 ; GetDirectionInX
    jsr $9899 ; $9899
    tya
    clc
    adc #$0e
    tay
    lda temp_pad1_hold
    and MMC3_BANKSELECT,x
    jsr $8597 ; $8597
    jsr $95cd ; SetKirbyPosition
    jsr $8bfa ; $8bfa
    bcc B17_aae0
    ldx #$93
    jmp $8ce8 ; DoStateTransition
B17_aae0:
    jsr $8b4e ; MAYBE_KirbyGroundCollision
    bcc B17_aaea
    ldx #$95
    jmp $8ce8 ; DoStateTransition
B17_aaea:
    jsr $8a6c ; IsKirbyVelXZero
    bcc B17_aaf4
    ldx #$93
    jmp $8ce8 ; DoStateTransition
B17_aaf4:
    jsr $8af2 ; HasJustPressedB
    bcc B17_aafe
    ldx #$8c
    jmp $8ce8 ; DoStateTransition
B17_aafe:
    jsr $89f7 ; $89f7
    bcc B17_ab08
    ldx #$95
    jmp $8ce8 ; DoStateTransition
B17_ab08:
    jsr $8a15 ; WillEnterDoor
    bcc B17_ab12
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_ab12:
    jsr $8a5d ; HasSlopeStateChanged
    bcc B17_ab1c
    ldx #$94
    jmp $8ce8 ; DoStateTransition
B17_ab1c:
    jsr $89e6 ; HasJustLeftWater
    bcc B17_ab26
    ldx #$96
    jmp $8ce8 ; DoStateTransition
B17_ab26:
    jsr $8957 ; TryDiscardCopyAbility
    bcc B17_ab30
    ldx #$01
    jmp $8ce8 ; DoStateTransition
B17_ab30:
    jmp $805b ; KirbyFinalize


KST95_StarRodWaterSwim:
    MOV         $05E1,#$05                  ; 17AB33/11E10505
    MOV         $05E4,#$FF                  ; 17AB37/11E405FF
    ONTICK      $17AB6B                     ; 17AB3B/086BAB17
    MOV         REG,$05F5                   ; 17AB3F/1CF505
    TABLEJMP    #5                          ; 17AB42/0F05
    .word       L_17AB4E                    ; 17AB44/4EAB
    .word       L_17AB51                    ; 17AB46/51AB
    .word       L_17AB5F                    ; 17AB48/5FAB
    .word       L_17AB5C                    ; 17AB4A/5CAB
    .word       L_17AB5F                    ; 17AB4C/5FAB
L_17AB4E:
    SETPOSE     #$20                        ; 17AB4E/5020
    HALT                                    ; 17AB50/09

L_17AB51:
    ASMCALL     $DE4B                       ; 17AB51/D04BDE // Play sound effect
    .byte       $48                         ; 17AB54/48
    SETPOSE     #$5C, WAIT #10              ; 17AB55/5A5C
    INC2POSE    WAIT #6                     ; 17AB57/96
    INC2POSE    WAIT #10                    ; 17AB58/9A
    A_JMP       L_17AB51                    ; 17AB59/1751AB

L_17AB5C:
    SETPOSE     #$62                        ; 17AB5C/5062
    HALT                                    ; 17AB5E/09

L_17AB5F:
    ASMCALL     $DE4B                       ; 17AB5F/D04BDE // Play sound effect
    .byte       $48                         ; 17AB62/48
    SETPOSE     #$54, WAIT #10              ; 17AB63/5A54
    INC2POSE    WAIT #10                    ; 17AB65/9A
    INC2POSE    WAIT #10                    ; 17AB66/9A
    INC2POSE    WAIT #10                    ; 17AB67/9A
    A_JMP       L_17AB5F                    ; 17AB68/175FAB

B17_ab6b:
    jsr $8883 ; $8883
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $8112 ; GetKirbyVelXAbs
    jsr $874b ; $874b
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $8bab ; $8bab
    bcc B17_ab8a
    ldx #$7c
    jmp $8ce8 ; DoStateTransition
B17_ab8a:
    jsr $904a ; TODO_OtherKirbyMapCollision
    jsr $8af2 ; HasJustPressedB
    bcc B17_ab97
    ldx #$8c
    jmp $8ce8 ; DoStateTransition
B17_ab97:
    jsr $8a06 ; $8a06
    bcc B17_aba1
    ldx #$95
    jmp $8ce8 ; DoStateTransition
B17_aba1:
    jsr $89e6 ; HasJustLeftWater
    bcc B17_abab
    ldx #$96
    jmp $8ce8 ; DoStateTransition
B17_abab:
    jsr $8a15 ; WillEnterDoor
    bcc B17_abb5
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_abb5:
    jsr $8957 ; TryDiscardCopyAbility
    bcc B17_abbf
    ldx #$01
    jmp $8ce8 ; DoStateTransition
B17_abbf:
    jmp $805b ; KirbyFinalize


KST96_StarRodWaterSurface:
    ASMCALL     $9893                       ; 17ABC2/D09398 // Clear Kirby's underwater flag
    ASMCALL     $9952                       ; 17ABC5/D05299 // Create or replace kirby particle (slots 3 through 5) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
    .byte       $00                         ; 17ABC8/00
    .byte       $F8                         ; 17ABC9/F8
    .byte       $05                         ; 17ABCA/05
    .byte       $00                         ; 17ABCB/00
    A_JMP       KST83_StarRodJump                    ; 17ABCC/17E7A2

L_17ABCF:
    MOV         $05E0,#$04                  ; 17ABCF/11E00504
    SPRITEMAP   L_1B88F2                     ; 17ABD3/1AF2881B
    ASMCALL     $9CB3                       ; 17ABD7/D0B39C // Load some palette? (Kirby's palette?)
KST97_HammerLand:
    ASMCALL     $9BF7                       ; 17ABDA/D0F79B // Get Kirby's sub-state (0=STOP, 1=WALK, 2=DASH, 3=FALL, 4=WATER_STOP, 5=WATER_WALK, 6=SWIM, 7=LEAVE_WATER)
    TABLEJMP    #8                          ; 17ABDD/0F08
    .word       KST98_HammerIdle                    ; 17ABDF/EFAB
    .word       KST99_HammerBeginWalk                    ; 17ABE1/88AC
    .word       KST9C_HammerDash                    ; 17ABE3/C4AD
    .word       KSTA0_HammerFall                    ; 17ABE5/3DAF
    .word       KSTAF_HammerWaterIdle                    ; 17ABE7/3FB6
    .word       KSTB0_HammerWaterWalk                    ; 17ABE9/9AB6
    .word       KSTB1_HammerWaterSwim                    ; 17ABEB/51B7
    .word       L_17B539                    ; 17ABED/39B5
KST98_HammerIdle:
    MOV         $05E1,#$00                  ; 17ABEF/11E10500
    ONTICK      $17AC09                     ; 17ABF3/0809AC17
    ASMCALL     $8015                       ; 17ABF7/D01580 // Return 0 if MSB of $05E4 is set, otherwise return 1
    JEQ         L_17AC05                    ; 17ABFA/0A05AC
    ASMCALL     $801F                       ; 17ABFD/D01F80 // Maybe set sloped pose? (first = regular, second = slope)
    .byte       $18                         ; 17AC00/18
    .byte       $36                         ; 17AC01/36
    A_JSR       $8003                       ; 17AC02/180380
L_17AC05:
    ASMCALL     $AC7C                       ; 17AC05/D07CAC // Set Kirby's idle pose (hammer)
    HALT                                    ; 17AC08/09

;Tick callback for Kirby state $98 (hammer, idle)
B17_KirbyTick_HammerIdle:
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $8b4e ; MAYBE_KirbyGroundCollision
    bcc B17_ac1f
    ldx #$a0                         ;Hammer, falling
    jmp $8ce8 ; DoStateTransition
B17_ac1f:
    jsr $8b1a ; KirbyCheckDPadHorizontal
    bcc B17_ac29
    ldx #$99                         ;Hammer, walking
    jmp $8ce8 ; DoStateTransition
B17_ac29:
    jsr $8c7d ; WillGrabOntoLadder
    bcc B17_ac33
    ldx #$a6                         ;Hammer, climbing
    jmp $8ce8 ; DoStateTransition
B17_ac33:
    jsr $8b10 ; IsHoldingDown
    bcc B17_ac3d
    ldx #$a4                         ;Hammer, crouch
    jmp $8ce8 ; DoStateTransition
B17_ac3d:
    jsr $8ae8 ; HasJustPressedA
    bcc B17_ac47
    ldx #$9e                         ;Hammer, jumping
    jmp $8ce8 ; DoStateTransition
B17_ac47:
    jsr $8af2 ; HasJustPressedB
    bcc B17_ac51
    ldx #$a7                         ;Hammer attack
    jmp $8ce8 ; DoStateTransition
B17_ac51:
    jsr $8a15 ; WillEnterDoor
    bcc B17_ac5b
    ldx #$00                         ;Entering door
    jmp $8ce8 ; DoStateTransition
B17_ac5b:
    jsr $8b06 ; IsHoldingUp
    bcc B17_ac65
    ldx #$a9                         ;Hammer, start flying
    jmp $8ce8 ; DoStateTransition
B17_ac65:
    jsr $8a5d ; HasSlopeStateChanged
    bcc B17_ac6f
    ldx #$98                         ;Hammer, idle
    jmp $8ce8 ; DoStateTransition
B17_ac6f:
    jsr $8957 ; TryDiscardCopyAbility
    bcc B17_ac79
    ldx #$01                         ;Discarding ability
    jmp $8ce8 ; DoStateTransition
B17_ac79:
    jmp $805b ; KirbyFinalize
B17_SetHammerKirbyIdlePose:
    jsr $8ffb ; SlopeStateToIndex
    pha
    asl a
    adc #$0e
    sta OBJ_pose+1
    pla
    rts


KST99_HammerBeginWalk:
    MOV         REG,$05F8                   ; 17AC88/1CF805
    JEQ         KST9A_HammerWalk                    ; 17AC8B/0A92AC
    ASMCALL     $DE4B                       ; 17AC8E/D04BDE // Play sound effect
    .byte       $31                         ; 17AC91/31
KST9A_HammerWalk:
    MOV         $05E1,#$01                  ; 17AC92/11E10501
    MOV         $05BF,#$00                  ; 17AC96/11BF0500
    ONTICK      $17AD2E                     ; 17AC9A/082EAD17
    ASMCALL     $8015                       ; 17AC9E/D01580 // Return 0 if MSB of $05E4 is set, otherwise return 1
    JEQ         L_17ACAC                    ; 17ACA1/0AACAC
    ASMCALL     $801F                       ; 17ACA4/D01F80 // Maybe set sloped pose? (first = regular, second = slope)
    .byte       $18                         ; 17ACA7/18
    .byte       $36                         ; 17ACA8/36
    A_JSR       $8003                       ; 17ACA9/180380
L_17ACAC:
    ASMCALL     $9B96                       ; 17ACAC/D0969B
L_17ACAF:
    TABLEJMP    #15                         ; 17ACAF/0F0F
    .word       L_17ACCF                    ; 17ACB1/CFAC
    .word       L_17ACCF                    ; 17ACB3/CFAC
    .word       L_17ACCF                    ; 17ACB5/CFAC
    .word       L_17ACEF                    ; 17ACB7/EFAC
    .word       L_17ACFB                    ; 17ACB9/FBAC
    .word       L_17AD00                    ; 17ACBB/00AD
    .word       L_17AD00                    ; 17ACBD/00AD
    .word       L_17AD00                    ; 17ACBF/00AD
    .word       L_17AD0B                    ; 17ACC1/0BAD
    .word       L_17ACFB                    ; 17ACC3/FBAC
    .word       L_17AD17                    ; 17ACC5/17AD
    .word       L_17AD17                    ; 17ACC7/17AD
    .word       L_17AD17                    ; 17ACC9/17AD
    .word       L_17AD22                    ; 17ACCB/22AD
    .word       L_17ACFB                    ; 17ACCD/FBAC
L_17ACCF:
    ASMCALL     $8FF5                       ; 17ACCF/D0F58F // Return (frame_counter & 3)
    TABLEJMP    #4                          ; 17ACD2/0F04
    .word       L_17ACDC                    ; 17ACD4/DCAC
    .word       L_17ACE0                    ; 17ACD6/E0AC
    .word       L_17ACE4                    ; 17ACD8/E4AC
    .word       L_17ACE8                    ; 17ACDA/E8AC
L_17ACDC:
    ASMCALL     $8FDC, WAIT #10             ; 17ACDC/DADC8F // Set pose (respect facing)
    .byte       $1E                         ; 17ACDF/1E
L_17ACE0:
    ASMCALL     $8FDC, WAIT #8              ; 17ACE0/D8DC8F // Set pose (respect facing)
    .byte       $20                         ; 17ACE3/20
L_17ACE4:
    ASMCALL     $8FDC, WAIT #10             ; 17ACE4/DADC8F // Set pose (respect facing)
    .byte       $22                         ; 17ACE7/22
L_17ACE8:
    ASMCALL     $8FDC, WAIT #8              ; 17ACE8/D8DC8F // Set pose (respect facing)
    .byte       $20                         ; 17ACEB/20
L_17ACEC:
    A_JMP       L_17ACDC                    ; 17ACEC/17DCAC

L_17ACEF:
    ASMCALL     $8FDC, WAIT #6              ; 17ACEF/D6DC8F // Set pose (respect facing)
    .byte       $24                         ; 17ACF2/24
L_17ACF3:
    INC2POSE    WAIT #6                     ; 17ACF3/96
    INC2POSE    WAIT #6                     ; 17ACF4/96
    INC2POSE    WAIT #6                     ; 17ACF5/96
    ADDPOSE     #-6, WAIT #6                ; 17ACF6/66FA
    A_JMP       L_17ACF3                    ; 17ACF8/17F3AC

L_17ACFB:
    ASMCALL     $8FDC                       ; 17ACFB/D0DC8F // Set pose (respect facing)
    .byte       $2C                         ; 17ACFE/2C
    HALT                                    ; 17ACFF/09

L_17AD00:
    ASMCALL     $8FDC, WAIT #4              ; 17AD00/D4DC8F // Set pose (respect facing)
    .byte       $1E                         ; 17AD03/1E
L_17AD04:
    INC2POSE    WAIT #3                     ; 17AD04/93
L_17AD05:
    INC2POSE    WAIT #4                     ; 17AD05/94
L_17AD06:
    DEC2POSE    WAIT #3                     ; 17AD06/A3
L_17AD07:
    DEC2POSE    WAIT #4                     ; 17AD07/A4
L_17AD08:
    A_JMP       L_17AD04                    ; 17AD08/1704AD

L_17AD0B:
    ASMCALL     $8FDC, WAIT #4              ; 17AD0B/D4DC8F // Set pose (respect facing)
    .byte       $24                         ; 17AD0E/24
L_17AD0F:
    INC2POSE    WAIT #4                     ; 17AD0F/94
L_17AD10:
    INC2POSE    WAIT #4                     ; 17AD10/94
L_17AD11:
    INC2POSE    WAIT #4                     ; 17AD11/94
L_17AD12:
    ADDPOSE     #-6, WAIT #4                ; 17AD12/64FA
L_17AD14:
    A_JMP       L_17AD0F                    ; 17AD14/170FAD

L_17AD17:
    ASMCALL     $8FDC, WAIT #3              ; 17AD17/D3DC8F // Set pose (respect facing)
    .byte       $1E                         ; 17AD1A/1E
L_17AD1B:
    INC2POSE    WAIT #2                     ; 17AD1B/92
L_17AD1C:
    INC2POSE    WAIT #3                     ; 17AD1C/93
L_17AD1D:
    DEC2POSE    WAIT #2                     ; 17AD1D/A2
    DEC2POSE    WAIT #3                     ; 17AD1E/A3
    A_JMP       L_17AD1B                    ; 17AD1F/171BAD

L_17AD22:
    ASMCALL     $8FDC, WAIT #3              ; 17AD22/D3DC8F // Set pose (respect facing)
    .byte       $24                         ; 17AD25/24
L_17AD26:
    INC2POSE    WAIT #3                     ; 17AD26/93
    INC2POSE    WAIT #3                     ; 17AD27/93
    INC2POSE    WAIT #3                     ; 17AD28/93
    ADDPOSE     #-6, WAIT #3                ; 17AD29/63FA
    A_JMP       L_17AD26                    ; 17AD2B/1726AD

B17_ad2e:
    jsr $8765 ; $8765
    jsr $95cd ; SetKirbyPosition
    jsr $8bfa ; $8bfa
    bcc B17_ad3e
    ldx #$98
    jmp $8ce8 ; DoStateTransition
B17_ad3e:
    jsr $8b4e ; MAYBE_KirbyGroundCollision
    bcc B17_ad48
    ldx #$a0
    jmp $8ce8 ; DoStateTransition
B17_ad48:
    jsr $8a6c ; IsKirbyVelXZero
    bcc B17_ad52
    ldx #$98
    jmp $8ce8 ; DoStateTransition
B17_ad52:
    jsr $8a78 ; $8a78
    bcc B17_ad5c
    ldx #$9d
    jmp $8ce8 ; DoStateTransition
B17_ad5c:
    jsr $8a86 ; $8a86
    bcc B17_ad66
    ldx #$9b
    jmp $8ce8 ; DoStateTransition
B17_ad66:
    jsr $8c7d ; WillGrabOntoLadder
    bcc B17_ad70
    ldx #$a6
    jmp $8ce8 ; DoStateTransition
B17_ad70:
    jsr $8b10 ; IsHoldingDown
    bcc B17_ad7a
    ldx #$a4
    jmp $8ce8 ; DoStateTransition
B17_ad7a:
    jsr $8ae8 ; HasJustPressedA
    bcc B17_ad84
    ldx #$9e
    jmp $8ce8 ; DoStateTransition
B17_ad84:
    jsr $8af2 ; HasJustPressedB
    bcc B17_ad8e
    ldx #$a7
    jmp $8ce8 ; DoStateTransition
B17_ad8e:
    jsr $8a5d ; HasSlopeStateChanged
    bcc B17_ad98
    ldx #$9a
    jmp $8ce8 ; DoStateTransition
B17_ad98:
    jsr $8a15 ; WillEnterDoor
    bcc B17_ada2
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_ada2:
    jsr $8b06 ; IsHoldingUp
    bcc B17_adac
    ldx #$a9
    jmp $8ce8 ; DoStateTransition
B17_adac:
    jsr $8957 ; TryDiscardCopyAbility
    bcc B17_adb6
    ldx #$01
    jmp $8ce8 ; DoStateTransition
B17_adb6:
    jmp $805b ; KirbyFinalize


KST9B_HammerBeginDash:
    ASMCALL     $DE4B                       ; 17ADB9/D04BDE // Play sound effect
    .byte       $37                         ; 17ADBC/37
    ASMCALL     $9952                       ; 17ADBD/D05299 // Create or replace kirby particle (slots 3 through 5) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
    .byte       $00                         ; 17ADC0/00
    .byte       $00                         ; 17ADC1/00
    .byte       $01                         ; 17ADC2/01
    .byte       $00                         ; 17ADC3/00
KST9C_HammerDash:
    MOV         $05E1,#$02                  ; 17ADC4/11E10502
    ONTICK      $17ADE0                     ; 17ADC8/08E0AD17
    ASMCALL     $8015                       ; 17ADCC/D01580 // Return 0 if MSB of $05E4 is set, otherwise return 1
    JEQ         L_17ADDA                    ; 17ADCF/0ADAAD
    ASMCALL     $801F                       ; 17ADD2/D01F80 // Maybe set sloped pose? (first = regular, second = slope)
    .byte       $18                         ; 17ADD5/18
    .byte       $36                         ; 17ADD6/36
    A_JSR       $8003                       ; 17ADD7/180380
L_17ADDA:
    ASMCALL     $9BAA                       ; 17ADDA/D0AA9B
    A_JMP       L_17ACAF                    ; 17ADDD/17AFAC

B17_ade0:
    jsr $8781 ; $8781
    jsr $95cd ; SetKirbyPosition
    jsr $8bfa ; $8bfa
    bcc B17_adf0
    ldx #$98
    jmp $8ce8 ; DoStateTransition
B17_adf0:
    jsr $8b4e ; MAYBE_KirbyGroundCollision
    bcc B17_adfa
    ldx #$a0
    jmp $8ce8 ; DoStateTransition
B17_adfa:
    jsr $8a78 ; $8a78
    bcc B17_ae04
    ldx #$9d
    jmp $8ce8 ; DoStateTransition
B17_ae04:
    jsr $8a4a ; $8a4a
    bcc B17_ae0e
    ldx #$99
    jmp $8ce8 ; DoStateTransition
B17_ae0e:
    jsr $8c7d ; WillGrabOntoLadder
    bcc B17_ae18
    ldx #$a6
    jmp $8ce8 ; DoStateTransition
B17_ae18:
    jsr $8b10 ; IsHoldingDown
    bcc B17_ae22
    ldx #$a4
    jmp $8ce8 ; DoStateTransition
B17_ae22:
    jsr $8ae8 ; HasJustPressedA
    bcc B17_ae2c
    ldx #$9e
    jmp $8ce8 ; DoStateTransition
B17_ae2c:
    jsr $8af2 ; HasJustPressedB
    bcc B17_ae36
    ldx #$a7
    jmp $8ce8 ; DoStateTransition
B17_ae36:
    jsr $8a5d ; HasSlopeStateChanged
    bcc B17_ae40
    ldx #$9c
    jmp $8ce8 ; DoStateTransition
B17_ae40:
    jsr $8a15 ; WillEnterDoor
    bcc B17_ae4a
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_ae4a:
    jsr $8b06 ; IsHoldingUp
    bcc B17_ae54
    ldx #$a9
    jmp $8ce8 ; DoStateTransition
B17_ae54:
    jsr $8957 ; TryDiscardCopyAbility
    bcc B17_ae5e
    ldx #$01
    jmp $8ce8 ; DoStateTransition
B17_ae5e:
    jmp $805b ; KirbyFinalize


KST9D_HammerSkid:
    MOV         $05E1,#$03                  ; 17AE61/11E10503
    ASMCALL     $DE4B                       ; 17AE65/D04BDE // Play sound effect
    .byte       $31                         ; 17AE68/31
    ONTICK      $17AE79                     ; 17AE69/0879AE17
    ASMCALL     $8FDC                       ; 17AE6D/D0DC8F // Set pose (respect facing)
    .byte       $2E                         ; 17AE70/2E
    ASMCALL     $9952                       ; 17AE71/D05299 // Create or replace kirby particle (slots 3 through 5) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
    .byte       $00                         ; 17AE74/00
    .byte       $00                         ; 17AE75/00
    .byte       $01                         ; 17AE76/01
    .byte       $00                         ; 17AE77/00
    HALT                                    ; 17AE78/09

B17_ae79:
    jsr $879d ; $879d
    jsr $95cd ; SetKirbyPosition
    jsr $8bfa ; $8bfa
    bcc B17_ae89
    ldx #$98
    jmp $8ce8 ; DoStateTransition
B17_ae89:
    jsr $8b4e ; MAYBE_KirbyGroundCollision
    bcc B17_ae93
    ldx #$a0
    jmp $8ce8 ; DoStateTransition
B17_ae93:
    jsr $8a6c ; IsKirbyVelXZero
    bcc B17_ae9d
    ldx #$98
    jmp $8ce8 ; DoStateTransition
B17_ae9d:
    jsr $8ae8 ; HasJustPressedA
    bcc B17_aea7
    ldx #$9e
    jmp $8ce8 ; DoStateTransition
B17_aea7:
    jsr $8af2 ; HasJustPressedB
    bcc B17_aeb1
    ldx #$a7
    jmp $8ce8 ; DoStateTransition
B17_aeb1:
    jmp $805b ; KirbyFinalize


KST9E_HammerJump:
    MOV         $05E1,#$04                  ; 17AEB4/11E10504
    ONTICK      $17AEDD                     ; 17AEB8/08DDAE17
    ASMCALL     $885C                       ; 17AEBC/D05C88 // Set Kirby's Y velocity
    .word       $FC70                       ; 17AEBF/70FC
    ASMCALL     $DE4B                       ; 17AEC1/D04BDE // Play sound effect
    .byte       $04                         ; 17AEC4/04
    SETPOSE     #$30                        ; 17AEC5/5030
    WAIT        #23                         ; 17AEC7/0617
KST9F_HammerJumpPeak:
    ASMCALL     $885C                       ; 17AEC9/D05C88 // Set Kirby's Y velocity
    .word       $FF50                       ; 17AECC/50FF
    ONTICK      $17AEE7                     ; 17AECE/08E7AE17
    WAIT        #5                          ; 17AED2/0605
L_17AED4:
    ASMCALL     $884D                       ; 17AED4/D04D88 // Zero Kirby's Y velocity
    MOV         VAR0,#$1D                   ; 17AED7/0D001D
    A_JMP       L_17AF40                    ; 17AEDA/1740AF

B17_aedd:
    jsr $8a40 ; $8a40
    bcc B17_aee7
    ldx #$9f
    jmp $8ce8 ; DoStateTransition
B17_aee7:
    ldy #$00
    jsr $87ba ; MAYBE_KirbyGravity
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $8112 ; GetKirbyVelXAbs
    jsr $873e ; $873e
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $8bab ; $8bab
    bcc B17_af08
    ldx #$97
    jmp $8ce8 ; DoStateTransition
B17_af08:
    jsr $8bd3 ; $8bd3
    bcc B17_af12
    ldx #$a0
    jmp $8ce8 ; DoStateTransition
B17_af12:
    jsr $8c61 ; $8c61
    bcc B17_af1c
    ldx #$a0
    jmp $8ce8 ; DoStateTransition
B17_af1c:
    jsr $8c7d ; WillGrabOntoLadder
    bcc B17_af26
    ldx #$a6
    jmp $8ce8 ; DoStateTransition
B17_af26:
    jsr $8af2 ; HasJustPressedB
    bcc B17_af30
    ldx #$a8
    jmp $8ce8 ; DoStateTransition
B17_af30:
    jsr $8a15 ; WillEnterDoor
    bcc B17_af3a
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_af3a:
    jmp $805b ; KirbyFinalize


KSTA0_HammerFall:
    MOV         VAR0,#$1C                   ; 17AF3D/0D001C
L_17AF40:
    MOV         $05E1,#$05                  ; 17AF40/11E10505
    ONTICK      $17AF63                     ; 17AF44/0863AF17
    ASMCALL     $8015                       ; 17AF48/D01580 // Return 0 if MSB of $05E4 is set, otherwise return 1
    JEQ         L_17AF56                    ; 17AF4B/0A56AF
    ASMCALL     $801F                       ; 17AF4E/D01F80 // Maybe set sloped pose? (first = regular, second = slope)
    .byte       $18                         ; 17AF51/18
    .byte       $36                         ; 17AF52/36
    A_JSR       $8003                       ; 17AF53/180380
L_17AF56:
    SETPOSE     #$32                        ; 17AF56/5032
L_17AF58:
    ASMCALL     $9D82, WAIT #1              ; 17AF58/D1829D // Check if Kirby's Y velocity is negative (moving upwards)
L_17AF5B:
    JNE         L_17AF58                    ; 17AF5B/0B58AF
    WAIT        VAR0                        ; 17AF5E/1F00
L_17AF60:
    A_JMP       L_17AFD7                    ; 17AF60/17D7AF

B17_af63:
    ldy #$00
    jsr $87ba ; MAYBE_KirbyGravity
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $8112 ; GetKirbyVelXAbs
    jsr $873e ; $873e
    jsr $95cd ; SetKirbyPosition
    jsr $9034 ; $9034
    jsr $8bab ; $8bab
    bcc B17_af84
    ldx #$97
    jmp $8ce8 ; DoStateTransition
B17_af84:
    jsr $8bd3 ; $8bd3
    bcc B17_af8e
    ldx #$a0
    jmp $8ce8 ; DoStateTransition
B17_af8e:
    jsr $88d5 ; $88d5
    bcc B17_af98
    ldx #$a0
    jmp $8ce8 ; DoStateTransition
B17_af98:
    jsr $8af2 ; HasJustPressedB
    bcc B17_afa2
    ldx #$a8
    jmp $8ce8 ; DoStateTransition
B17_afa2:
    jsr $8c7d ; WillGrabOntoLadder
    bcc B17_afac
    ldx #$a6
    jmp $8ce8 ; DoStateTransition
B17_afac:
    jsr $89d9 ; HasJustEnteredWater
    bcc B17_afb6
    ldx #$ae
    jmp $8ce8 ; DoStateTransition
B17_afb6:
    jsr $8b06 ; IsHoldingUp
    bcc B17_afc0
    ldx #$a9
    jmp $8ce8 ; DoStateTransition
B17_afc0:
    jsr $8a15 ; WillEnterDoor
    bcc B17_afca
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_afca:
    jsr $8957 ; TryDiscardCopyAbility
    bcc B17_afd4
    ldx #$01
    jmp $8ce8 ; DoStateTransition
B17_afd4:
    jmp $805b ; KirbyFinalize


L_17AFD7:
    MOV         $05E1,#$05                  ; 17AFD7/11E10505
    ASMCALL     $9EE1                       ; 17AFDB/D0E19E // Clear "landed head-first on enemy" flag
    ONTICK      $17AFE5                     ; 17AFDE/08E5AF17
    SETPOSE     #$34                        ; 17AFE2/5034
    HALT                                    ; 17AFE4/09

B17_afe5:
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $8112 ; GetKirbyVelXAbs
    jsr $873e ; $873e
    jsr $95cd ; SetKirbyPosition
    jsr $b050 ; $b050
    jsr $940e ; $940e
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $8bab ; $8bab
    bcc B17_b007
    ldx #$a2
    jmp $8ce8 ; DoStateTransition
B17_b007:
    jsr $8bd3 ; $8bd3
    bcc B17_b011
    ldx #$a0
    jmp $8ce8 ; DoStateTransition
B17_b011:
    jsr $88ca ; HasLandedHeadFirstOnEnemy
    bcc B17_b01b
    ldx #$a1
    jmp $8ce8 ; DoStateTransition
B17_b01b:
    jsr $8af2 ; HasJustPressedB
    bcc B17_b025
    ldx #$a8
    jmp $8ce8 ; DoStateTransition
B17_b025:
    jsr $8c7d ; WillGrabOntoLadder
    bcc B17_b02f
    ldx #$a6
    jmp $8ce8 ; DoStateTransition
B17_b02f:
    jsr $8b06 ; IsHoldingUp
    bcc B17_b039
    ldx #$a9
    jmp $8ce8 ; DoStateTransition
B17_b039:
    jsr $89d9 ; HasJustEnteredWater
    bcc B17_b043
    ldx #$ae
    jmp $8ce8 ; DoStateTransition
B17_b043:
    jsr $8a15 ; WillEnterDoor
    bcc B17_b04d
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_b04d:
    jmp $805b ; KirbyFinalize
B17_b050:
    lda #$59
    ldy #$b0
    ldx #$02
    jmp $9c72 ; GetKirbyHitbox

;b059
.byte $06,$00,$00,$00,$00,$04,$08


KSTA1_HammerLandHeadEnemy:
    ASMCALL     $885C                       ; 17B060/D05C88 // Set Kirby's Y velocity
    .word       $FD40                       ; 17B063/40FD
    ONTICK      $17B06C                     ; 17B065/086CB017
    SETPOSE     #$34                        ; 17B069/5034
    HALT                                    ; 17B06B/09

B17_b06c:
    ldy #$00
    jsr $87ba ; MAYBE_KirbyGravity
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $8112 ; GetKirbyVelXAbs
    jsr $873e ; $873e
    jsr $95cd ; SetKirbyPosition
    jsr $9034 ; $9034
    jsr $8bab ; $8bab
    bcc B17_b08d
    ldx #$97
    jmp $8ce8 ; DoStateTransition
B17_b08d:
    jsr $8bd3 ; $8bd3
    bcc B17_b097
    ldx #$a0
    jmp $8ce8 ; DoStateTransition
B17_b097:
    jsr $88c1 ; IsKirbyNotFalling
    bcc B17_b0a1
    ldx #$a0
    jmp $8ce8 ; DoStateTransition
B17_b0a1:
    jsr $8af2 ; HasJustPressedB
    bcc B17_b0ab
    ldx #$a8
    jmp $8ce8 ; DoStateTransition
B17_b0ab:
    jsr $8c7d ; WillGrabOntoLadder
    bcc B17_b0b5
    ldx #$a6
    jmp $8ce8 ; DoStateTransition
B17_b0b5:
    jsr $89d9 ; HasJustEnteredWater
    bcc B17_b0bf
    ldx #$ae
    jmp $8ce8 ; DoStateTransition
B17_b0bf:
    jsr $8b06 ; IsHoldingUp
    bcc B17_b0c9
    ldx #$a9
    jmp $8ce8 ; DoStateTransition
B17_b0c9:
    jsr $8a15 ; WillEnterDoor
    bcc B17_b0d3
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_b0d3:
    jsr $8957 ; TryDiscardCopyAbility
    bcc B17_b0dd
    ldx #$01
    jmp $8ce8 ; DoStateTransition
B17_b0dd:
    jmp $805b ; KirbyFinalize


KSTA2_HammerLandHead:
    MOV         $05E1,#$05                  ; 17B0E0/11E10505
    MOV         $05E4,#$FF                  ; 17B0E4/11E405FF
    ONTICK      $17B101                     ; 17B0E8/0801B117
    ASMCALL     $DE4B                       ; 17B0EC/D04BDE // Play sound effect
    .byte       $55                         ; 17B0EF/55
    ASMCALL     $9952                       ; 17B0F0/D05299 // Create or replace kirby particle (slots 3 through 5) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
    .byte       $00                         ; 17B0F3/00
    .byte       $00                         ; 17B0F4/00
    .byte       $00                         ; 17B0F5/00
    .byte       $00                         ; 17B0F6/00
    ASMCALL     $8FDC                       ; 17B0F7/D0DC8F // Set pose (respect facing)
    .byte       $34                         ; 17B0FA/34
    ASMCALL     $885C                       ; 17B0FB/D05C88 // Set Kirby's Y velocity
    .word       $FD40                       ; 17B0FE/40FD
    HALT                                    ; 17B100/09

B17_b101:
    ldy #$0b
    jsr $87ba ; MAYBE_KirbyGravity
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $8bab ; $8bab
    bcc B17_b116
    ldx #$97
    jmp $8ce8 ; DoStateTransition
B17_b116:
    jsr $8b06 ; IsHoldingUp
    bcc B17_b120
    ldx #$a9
    jmp $8ce8 ; DoStateTransition
B17_b120:
    jsr $89d9 ; HasJustEnteredWater
    bcc B17_b12a
    ldx #$ae
    jmp $8ce8 ; DoStateTransition
B17_b12a:
    jmp $805b ; KirbyFinalize

KSTA3_HammerDropThrough:
    MOV         $05E1,#$05                  ; 17B12D/11E10505
    ONTICK      $17B13E                     ; 17B131/083EB117
    ASMCALL     $8FDC                       ; 17B135/D0DC8F // Set pose (respect facing)
    .byte       $32                         ; 17B138/32
    WAIT        #16                         ; 17B139/0610
    A_JMP       KST97_HammerLand                    ; 17B13B/17DAAB

B17_b13e:
    ldy #$00
    jsr $87ba ; MAYBE_KirbyGravity
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jmp $805b ; KirbyFinalize


KSTA4_HammerCrouch:
    MOV         $05E1,#$06                  ; 17B14C/11E10506
    ASMCALL     $DE4B                       ; 17B150/D04BDE // Play sound effect
    .byte       $0D                         ; 17B153/0D
    ONTICK      $17B159                     ; 17B154/0859B117
    HALT                                    ; 17B158/09

B17_b159:
    jsr $8112 ; GetKirbyVelXAbs
    jsr $9899 ; $9899
    lda #$00
    jsr $8597 ; $8597
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $8b4e ; MAYBE_KirbyGroundCollision
    bcc B17_b174
    ldx #$a0
    jmp $8ce8 ; DoStateTransition
B17_b174:
    jsr $8ade ; IsPressingAB
    bcc B17_b17e
    ldx #$a5
    jmp $8ce8 ; DoStateTransition
B17_b17e:
    jsr $8980 ; $8980
    bcc B17_b188
    ldx #$a3
    jmp $8ce8 ; DoStateTransition
B17_b188:
    jsr $8a36 ; IsNotHoldingDown
    bcc B17_b192
    ldx #$97
    jmp $8ce8 ; DoStateTransition
B17_b192:
    jsr $b198 ; $b198
    jmp $805b ; KirbyFinalize
B17_b198:
    jsr $8ffb ; SlopeStateToIndex
    asl a
    adc #$36
    jmp $8fe6 ; SetPoseWithFacing


KSTA5_HammerSlideAttack:
    MOV         $05E1,#$07                  ; 17B1A1/11E10507
    ASMCALL     $DE4B                       ; 17B1A5/D04BDE // Play sound effect
    .byte       $38                         ; 17B1A8/38
    ONTICK      $17B1BF                     ; 17B1A9/08BFB117
    ASMCALL     $9952                       ; 17B1AD/D05299 // Create or replace kirby particle (slots 3 through 5) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
    .byte       $00                         ; 17B1B0/00
    .byte       $00                         ; 17B1B1/00
    .byte       $01                         ; 17B1B2/01
    .byte       $00                         ; 17B1B3/00
    ASMCALL     $8710                       ; 17B1B4/D01087 // Set Kirby's X velocity
    .word       $02B3                       ; 17B1B7/B302
    ASMCALL     $8FDC, WAIT #2              ; 17B1B9/D2DC8F // Set pose (respect facing)
    .byte       $40                         ; 17B1BC/40
L_17B1BD:
    INC2POSE                                ; 17B1BD/90
    HALT                                    ; 17B1BE/09

B17_b1bf:
    jsr $8112 ; GetKirbyVelXAbs
    jsr $9899 ; $9899
    lda #$00
    jsr $8597 ; $8597
    jsr $95cd ; SetKirbyPosition
    jsr $b1f4 ; $b1f4
    jsr $9420 ; Kirby_DamageEnemyCollision
    jsr $8bfa ; $8bfa
    bcc B17_b1dd
    ldx #$98
    jmp $8ce8 ; DoStateTransition
B17_b1dd:
    jsr $8b4e ; MAYBE_KirbyGroundCollision
    bcc B17_b1e7
    ldx #$a0
    jmp $8ce8 ; DoStateTransition
B17_b1e7:
    jsr $8a23 ; IsDoneSliding
    bcc B17_b1f1
    ldx #$98
    jmp $8ce8 ; DoStateTransition
B17_b1f1:
    jmp $805b ; KirbyFinalize
B17_b1f4:
    lda OBJ_pose+1
    sec
    sbc #$40
    tax
    lda $b206,x
    ldy $b20a,x
    ldx #$02
    jmp $9c72 ; GetKirbyHitbox
;b206
.byte $0E,$15,$1C,$23,$B2,$B2,$B2,$B2
.byte $04,$FD,$FF,$FC,$FF,$0B,$02,$04
.byte $03,$00,$FC,$FF,$0B,$02,$01,$06
.byte $00,$05,$00,$04,$02,$01,$FA,$FF
.byte $05,$00,$04,$02

KSTA6_HammerLadder:
    MOV         $05E1,#$08                  ; 17B22A/11E10508
    ONTICK      $17B23E                     ; 17B22E/083EB217
    ASMCALL     $86FB                       ; 17B232/D0FB86 // Zero Kirby's X velocity
    MOV         VAR2,#$0A                   ; 17B235/0D020A
    MOV         VAR3,#$03                   ; 17B238/0D0303
    SETPOSE     #$83                        ; 17B23B/5083
    HALT                                    ; 17B23D/09

B17_b23e:
    lda temp_pad1_hold
    and #$08
    beq B17_b283
    ldx OBJ_store_x_lo+1
    lda OBJ_store_x_hi+1
    sta temp_x_hi
    lda OBJ_store_y_lo+1
    clc
    adc #$f9
    tay
    lda OBJ_store_y_hi+1
    adc #$ff
    sta temp_y_hi
    jsr $ed9c ; GetTileFlagsAND1F
    cmp #$02
    beq B17_b28f
    dec OBJ_var2+1
    bpl B17_b279
    dec OBJ_var3+1
    bpl B17_b270
    lda #$03
    sta OBJ_var3+1
B17_b270:
    ldx OBJ_var3+1
    lda $b2e6,x
    sta OBJ_var2+1
B17_b279:
    ldx OBJ_var3+1
    ldy $b2ea,x
    ldx #$00
    beq B17_b293
B17_b283:
    lda temp_pad1_hold
    and #$04
    beq B17_b28f
    ldy #$83
    ldx #$01
    bne B17_b293
B17_b28f:
    ldx #$02
    bne B17_b296
B17_b293:
    sty OBJ_pose+1
B17_b296:
    txa
    pha
    lda $b2ee,x
    sta kirby_vel_y+0
    lda $b2f1,x
    sta kirby_vel_y+1
    jsr $95cd ; SetKirbyPosition
    pla
    cmp #$02
    bcs B17_b2dd
    tax
    lda OBJ_store_y_lo+1
    clc
    adc $b2f4,x
    tay
    lda OBJ_store_y_hi+1
    adc $b2f6,x
    sta temp_y_hi
    ldx OBJ_store_x_lo+1
    lda OBJ_store_x_hi+1
    sta temp_x_hi
    jsr $ed9c ; GetTileFlagsAND1F
    cmp #$01
    beq B17_b2dd
B17_b2cc:
    lda #$17
    sta script_bank
    lda #$da
    ldy #$ab
    ldx #$01
    jsr $cca7 ; OBJ_TryReplaceScriptPc
    jmp $805b ; KirbyFinalize
B17_b2dd:
    lda temp_pad1_hold
    and #$03
    bne B17_b2cc
    jmp $805b ; KirbyFinalize

;b2e6
.byte $04,$0A,$04,$0A,$82,$81,$82,$80
.byte $CD,$33,$00,$FE,$01,$00,$06,$07
.byte $00,$00


KSTA7_HammerAttack:
    MOV         $05E1,#$0C                  ; 17B2F8/11E1050C
    ASMCALL     $DE4B                       ; 17B2FC/D04BDE // Play sound effect
    .byte       $46                         ; 17B2FF/46
    ONTICK      $17B319                     ; 17B300/0819B317
    ASMCALL     $8FDC, WAIT #2              ; 17B304/D2DC8F // Set pose (respect facing)
    .byte       $46                         ; 17B307/46
L_17B308:
    DEC2POSE    WAIT #1                     ; 17B308/A1
L_17B309:
    ADDPOSE     #4, WAIT #1                 ; 17B309/6104
L_17B30B:
    INC2POSE    WAIT #1                     ; 17B30B/91
L_17B30C:
    INC2POSE    WAIT #1                     ; 17B30C/91
L_17B30D:
    INC2POSE    WAIT #1                     ; 17B30D/91
L_17B30E:
    INC2POSE    WAIT #4                     ; 17B30E/94
L_17B30F:
    DEC2POSE    WAIT #1                     ; 17B30F/A1
L_17B310:
    DEC2POSE    WAIT #1                     ; 17B310/A1
L_17B311:
    ADDPOSE     #-4, WAIT #1                ; 17B311/61FC
L_17B313:
    ADDPOSE     #-4, WAIT #1                ; 17B313/61FC
L_17B315:
    INC2POSE    WAIT #1                     ; 17B315/91
L_17B316:
    A_JMP       KST97_HammerLand                    ; 17B316/17DAAB

B17_b319:
    jsr $8049 ; KirbyPhysics
    jsr $89d9 ; HasJustEnteredWater
    bcc B17_b326
    ldx #$ae
    jmp $8ce8 ; DoStateTransition
B17_b326:
    jsr $89e6 ; HasJustLeftWater
    bcc B17_b330
    ldx #$b2
    jmp $8ce8 ; DoStateTransition
B17_b330:
    jsr $b339 ; $b339
    jsr $941c ; $941c
    jmp $805b ; KirbyFinalize
B17_b339:
    lda OBJ_pose+1
    sec
    sbc #$44
    tax
    ldy $b35e,x
    beq B17_b34d
    lda $b34e,x
    ldx #$0a
    jmp $9c72 ; GetKirbyHitbox
B17_b34d:
    rts
;b34e
.byte $00,$00,$6E,$75,$7C,$83,$8A,$91
.byte $98,$9F,$A6,$AD,$B4,$BB,$C2,$C9
.byte $00,$00,$B3,$B3,$B3,$B3,$B3,$B3
.byte $B3,$B3,$B3,$B3,$B3,$B3,$B3,$B3
.byte $04,$EF,$FF,$F9,$FF,$04,$04,$04
.byte $11,$00,$F9,$FF,$04,$04,$04,$FA
.byte $FF,$EF,$FF,$04,$04,$04,$06,$00
.byte $EF,$FF,$04,$04,$04,$06,$00,$EF
.byte $FF,$04,$04,$04,$FA,$FF,$EF,$FF
.byte $04,$04,$04,$0D,$00,$F4,$FF,$04
.byte $04,$04,$F3,$FF,$F4,$FF,$04,$04
.byte $04,$11,$00,$FD,$FF,$04,$04,$04
.byte $EF,$FF,$FD,$FF,$04,$04,$04,$11
.byte $00,$09,$00,$04,$04,$04,$EF,$FF
.byte $09,$00,$04,$04,$04,$0F,$00,$09
.byte $00,$04,$04,$04,$F1,$FF,$09,$00
.byte $04,$04


KSTA8_HammerSpin:
    MOV         $05E1,#$0C                  ; 17B3D0/11E1050C
    ASMCALL     $DE4B                       ; 17B3D4/D04BDE // Play sound effect
    .byte       $46                         ; 17B3D7/46
    ONTICK      $17B3E5                     ; 17B3D8/08E5B317
    SETPOSE     #$54, WAIT #2               ; 17B3DC/5254
L_17B3DE:
    LOOP        #7                          ; 17B3DE/0107
        INC2POSE    WAIT #2                     ; 17B3E0/92
L_17B3E1:
    ENDLOOP                                 ; 17B3E1/02
    A_JMP       KST97_HammerLand                    ; 17B3E2/17DAAB

B17_b3e5:
    jsr $8874 ; KirbyAccelY
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $8112 ; GetKirbyVelXAbs
    jsr $873e ; $873e
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $8bab ; $8bab
    bcc B17_b404
    ldx #$97
    jmp $8ce8 ; DoStateTransition
B17_b404:
    jsr $904a ; TODO_OtherKirbyMapCollision
    jsr $89d9 ; HasJustEnteredWater
    bcc B17_b411
    ldx #$ae
    jmp $8ce8 ; DoStateTransition
B17_b411:
    jsr $89e6 ; HasJustLeftWater
    bcc B17_b41b
    ldx #$b2
    jmp $8ce8 ; DoStateTransition
B17_b41b:
    jsr $b424 ; $b424
    jsr $941c ; $941c
    jmp $805b ; KirbyFinalize
B17_b424:
    lda OBJ_pose+1
    sec
    sbc #$54
    tax
    ldy $b449,x
    beq B17_b438
    lda $b439,x
    ldx #$0a
    jmp $9c72 ; GetKirbyHitbox
B17_b438:
    rts
;b439
    .byte $59,$60,$67,$6E,$75,$7C,$83,$8A
    .byte $8A,$83,$91,$98,$7C,$75,$9F,$A6
    .byte $B4,$B4,$B4,$B4,$B4,$B4,$B4,$B4
    .byte $B4,$B4,$B4,$B4,$B4,$B4,$B4,$B4
    .byte $04,$06,$00,$F0,$FF,$04,$04,$04
    .byte $FA,$FF,$F0,$FF,$04,$04,$04,$0F
    .byte $00,$F9,$FF,$04,$04,$04,$F1,$FF
    .byte $F9,$FF,$04,$04,$04,$0F,$00,$07
    .byte $00,$04,$04,$04,$F1,$FF,$07,$00
    .byte $04,$04,$04,$06,$00,$0F,$00,$04
    .byte $04,$04,$FA,$FF,$0F,$00,$04,$04
    .byte $04,$F1,$FF,$06,$00,$04,$04,$04
    .byte $0F,$00,$06,$00,$04,$04,$04,$F9
    .byte $FF,$F1,$FF,$04,$04,$04,$07,$00
    .byte $F1,$FF,$04,$04

KSTA9_HammerHoverBegin:
    ASMCALL     $DE4B                       ; 17B4AD/D04BDE // Play sound effect
    .byte       $30                         ; 17B4B0/30
    ONTICK      $17B4BD                     ; 17B4B1/08BDB417
    SETPOSE     #$74, WAIT #6               ; 17B4B5/5674
L_17B4B7:
    INC2POSE    WAIT #6                     ; 17B4B7/96
L_17B4B8:
    INC2POSE    WAIT #6                     ; 17B4B8/96
L_17B4B9:
    INC2POSE    WAIT #6                     ; 17B4B9/96
L_17B4BA:
    A_JMP       L_17B539                    ; 17B4BA/1739B5

B17_b4bd:
    ldy #$08
    jsr $87ba ; MAYBE_KirbyGravity
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $8112 ; GetKirbyVelXAbs
    jsr $8758 ; $8758
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $904a ; TODO_OtherKirbyMapCollision
    jsr $9016 ; MAYBE_KirbyCeilingFloorCollision
    jsr $8a15 ; WillEnterDoor
    bcc B17_b4e4
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_b4e4:
    jmp $805b ; KirbyFinalize


KSTAA_HammerHoverRise:
    MOV         $05E1,#$0D                  ; 17B4E7/11E1050D
    ONTICK      $17B4FB                     ; 17B4EB/08FBB417
L_17B4EF:
    SETPOSE     #$7C, WAIT #4               ; 17B4EF/547C
L_17B4F1:
    INC2POSE    WAIT #4                     ; 17B4F1/94
L_17B4F2:
    ASMCALL     $9D72                       ; 17B4F2/D0729D // Is holding Up outside water
    JNE         L_17B4EF                    ; 17B4F5/0BEFB4
    A_JMP       L_17B539                    ; 17B4F8/1739B5

B17_b4fb:
    ldy #$08
    jsr $87ba ; MAYBE_KirbyGravity
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $8112 ; GetKirbyVelXAbs
    jsr $8758 ; $8758
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $9016 ; MAYBE_KirbyCeilingFloorCollision
    jsr $904a ; TODO_OtherKirbyMapCollision
    jsr $8af2 ; HasJustPressedB
    bcc B17_b522
    ldx #$ad
    jmp $8ce8 ; DoStateTransition
B17_b522:
    jsr $89d9 ; HasJustEnteredWater
    bcc B17_b52c
    ldx #$ab
    jmp $8ce8 ; DoStateTransition
B17_b52c:
    jsr $8a15 ; WillEnterDoor
    bcc B17_b536
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_b536:
    jmp $805b ; KirbyFinalize

L_17B539:
    MOV         $05E1,#$0D                  ; 17B539/11E1050D
    ONTICK      $17B54B                     ; 17B53D/084BB517
L_17B541:
    SETPOSE     #$7C                        ; 17B541/507C
    WAIT        #20                         ; 17B543/0614
L_17B545:
    INC2POSE                                ; 17B545/90
    WAIT        #20                         ; 17B546/0614
L_17B548:
    A_JMP       L_17B541                    ; 17B548/1741B5

B17_b54b:
    ldy #$01
    jsr $87ba ; MAYBE_KirbyGravity
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $8112 ; GetKirbyVelXAbs
    jsr $8758 ; $8758
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $9016 ; MAYBE_KirbyCeilingFloorCollision
    jsr $904a ; TODO_OtherKirbyMapCollision
    jsr $894d ; IsHoldingUpOrA
    bcc B17_b572
    ldx #$aa
    jmp $8ce8 ; DoStateTransition
B17_b572:
    jsr $8af2 ; HasJustPressedB
    bcc B17_b57c
    ldx #$ad
    jmp $8ce8 ; DoStateTransition
B17_b57c:
    jsr $89d9 ; HasJustEnteredWater
    bcc B17_b586
    ldx #$ab
    jmp $8ce8 ; DoStateTransition
B17_b586:
    jsr $8a15 ; WillEnterDoor
    bcc B17_b590
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_b590:
    jmp $805b ; KirbyFinalize


KSTAB_HammerHoverUnderwater:
    MOV         $05E1,#$0D                  ; 17B593/11E1050D
    ASMCALL     $988D                       ; 17B597/D08D98 // Set Kirby's underwater flag
    ONTICK      $17B5A7                     ; 17B59A/08A7B517
    SETPOSE     #$7E                        ; 17B59E/507E
    HALT                                    ; 17B5A0/09

KSTAC_HammerHoverWaterSurface:
    ASMCALL     $9893                       ; 17B5A1/D09398 // Clear Kirby's underwater flag
    A_JMP       L_17B539                    ; 17B5A4/1739B5

B17_b5a7:
    ldy #$0c
    jsr $87ba ; MAYBE_KirbyGravity
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $8112 ; GetKirbyVelXAbs
    jsr $8758 ; $8758
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $9016 ; MAYBE_KirbyCeilingFloorCollision
    jsr $904a ; TODO_OtherKirbyMapCollision
    jsr $8af2 ; HasJustPressedB
    bcc B17_b5ce
    ldx #$ad
    jmp $8ce8 ; DoStateTransition
B17_b5ce:
    jsr $89e6 ; HasJustLeftWater
    bcc B17_b5d8
    ldx #$ac
    jmp $8ce8 ; DoStateTransition
B17_b5d8:
    jsr $8a15 ; WillEnterDoor
    bcc B17_b5e2
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_b5e2:
    jmp $805b ; KirbyFinalize

KSTAD_HammerHoverSpit:
    MOV         $05E1,#$0A                  ; 17B5E5/11E1050A
    ONTICK      $17B608                     ; 17B5E9/0808B617
    ASMCALL     $99EA                       ; 17B5ED/D0EA99 // Create kirby projectile (slots 6 through 8) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
    .byte       $08                         ; 17B5F0/08
    .byte       $00                         ; 17B5F1/00
    .byte       $05                         ; 17B5F2/05
    .byte       $00                         ; 17B5F3/00
    ASMCALL     $DE4B                       ; 17B5F4/D04BDE // Play sound effect
    .byte       $1A                         ; 17B5F7/1A
    ASMCALL     $8FDC, WAIT #12             ; 17B5F8/DCDC8F // Set pose (respect facing)
    .byte       $7A                         ; 17B5FB/7A
L_17B5FC:
    DEC2POSE    WAIT #4                     ; 17B5FC/A4
L_17B5FD:
    DEC2POSE    WAIT #4                     ; 17B5FD/A4
L_17B5FE:
    DEC2POSE    WAIT #4                     ; 17B5FE/A4
L_17B5FF:
    ASMCALL     $9D72                       ; 17B5FF/D0729D // Is holding Up outside water
    JNE         KSTA9_HammerHoverBegin                    ; 17B602/0BADB4
    A_JMP       KST97_HammerLand                    ; 17B605/17DAAB

B17_b608:
    ldy #$01
    jsr $87ba ; MAYBE_KirbyGravity
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $8112 ; GetKirbyVelXAbs
    jsr $8758 ; $8758
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $9016 ; MAYBE_KirbyCeilingFloorCollision
    jsr $904a ; TODO_OtherKirbyMapCollision
    jsr $89d9 ; HasJustEnteredWater
    bcc B17_b62f
    ldx #$ae
    jmp $8ce8 ; DoStateTransition
B17_b62f:
    jmp $805b ; KirbyFinalize

KSTAE_HammerWaterEnter:
    ASMCALL     $9883                       ; 17B632/D08398 // Set swimming flag??
    ASMCALL     $9952                       ; 17B635/D05299 // Create or replace kirby particle (slots 3 through 5) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
    .byte       $00                         ; 17B638/00
    .byte       $F8                         ; 17B639/F8
    .byte       $04                         ; 17B63A/04
    .byte       $00                         ; 17B63B/00
    A_JMP       KST97_HammerLand                    ; 17B63C/17DAAB

KSTAF_HammerWaterIdle:
    MOV         $05E1,#$00                  ; 17B63F/11E10500
    MOV         $05E4,#$FF                  ; 17B643/11E405FF
    ONTICK      $17B64F                     ; 17B647/084FB617
    ASMCALL     $AC7C                       ; 17B64B/D07CAC // Set Kirby's idle pose (hammer)
    HALT                                    ; 17B64E/09

B17_b64f:
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $8b4e ; MAYBE_KirbyGroundCollision
    bcc B17_b665
    ldx #$b1
    jmp $8ce8 ; DoStateTransition
B17_b665:
    jsr $8af2 ; HasJustPressedB
    bcc B17_b66f
    ldx #$a7
    jmp $8ce8 ; DoStateTransition
B17_b66f:
    jsr $89f7 ; $89f7
    bcc B17_b679
    ldx #$b1
    jmp $8ce8 ; DoStateTransition
B17_b679:
    jsr $8b1a ; KirbyCheckDPadHorizontal
    bcc B17_b683
    ldx #$b0
    jmp $8ce8 ; DoStateTransition
B17_b683:
    jsr $8a15 ; WillEnterDoor
    bcc B17_b68d
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_b68d:
    jsr $8957 ; TryDiscardCopyAbility
    bcc B17_b697
    ldx #$01
    jmp $8ce8 ; DoStateTransition
B17_b697:
    jmp $805b ; KirbyFinalize


KSTB0_HammerWaterWalk:
    MOV         $05E1,#$01                  ; 17B69A/11E10501
    MOV         $05E4,#$FF                  ; 17B69E/11E405FF
    ONTICK      $17B6DB                     ; 17B6A2/08DBB617
    ASMCALL     $9B96                       ; 17B6A6/D0969B
    TABLEJMP    #10                         ; 17B6A9/0F0A
    .word       L_17B6BF                    ; 17B6AB/BFB6
    .word       L_17B6BF                    ; 17B6AD/BFB6
    .word       L_17B6BF                    ; 17B6AF/BFB6
    .word       L_17B6CA                    ; 17B6B1/CAB6
    .word       L_17B6D6                    ; 17B6B3/D6B6
    .word       L_17B6BF                    ; 17B6B5/BFB6
    .word       L_17B6BF                    ; 17B6B7/BFB6
    .word       L_17B6BF                    ; 17B6B9/BFB6
    .word       L_17B6CA                    ; 17B6BB/CAB6
    .word       L_17B6D6                    ; 17B6BD/D6B6
L_17B6BF:
    ASMCALL     $8FDC, WAIT #10             ; 17B6BF/DADC8F // Set pose (respect facing)
    .byte       $1E                         ; 17B6C2/1E
L_17B6C3:
    INC2POSE    WAIT #8                     ; 17B6C3/98
L_17B6C4:
    INC2POSE    WAIT #10                    ; 17B6C4/9A
L_17B6C5:
    DEC2POSE    WAIT #8                     ; 17B6C5/A8
L_17B6C6:
    DEC2POSE    WAIT #10                    ; 17B6C6/AA
L_17B6C7:
    A_JMP       L_17B6C3                    ; 17B6C7/17C3B6

L_17B6CA:
    ASMCALL     $8FDC, WAIT #6              ; 17B6CA/D6DC8F // Set pose (respect facing)
    .byte       $24                         ; 17B6CD/24
L_17B6CE:
    INC2POSE    WAIT #6                     ; 17B6CE/96
    INC2POSE    WAIT #6                     ; 17B6CF/96
    INC2POSE    WAIT #6                     ; 17B6D0/96
    ADDPOSE     #-6, WAIT #6                ; 17B6D1/66FA
    A_JMP       L_17B6CE                    ; 17B6D3/17CEB6

L_17B6D6:
    ASMCALL     $8FDC                       ; 17B6D6/D0DC8F // Set pose (respect facing)
    .byte       $2C                         ; 17B6D9/2C
    HALT                                    ; 17B6DA/09

B17_b6db:
    jsr $8112 ; GetKirbyVelXAbs
    jsr $98c3 ; GetDirectionInX
    jsr $9899 ; $9899
    tya
    clc
    adc #$0e
    tay
    lda temp_pad1_hold
    and MMC3_BANKSELECT,x
    jsr $8597 ; $8597
    jsr $95cd ; SetKirbyPosition
    jsr $8bfa ; $8bfa
    bcc B17_b6fe
    ldx #$af
    jmp $8ce8 ; DoStateTransition
B17_b6fe:
    jsr $8b4e ; MAYBE_KirbyGroundCollision
    bcc B17_b708
    ldx #$b1
    jmp $8ce8 ; DoStateTransition
B17_b708:
    jsr $8a6c ; IsKirbyVelXZero
    bcc B17_b712
    ldx #$af
    jmp $8ce8 ; DoStateTransition
B17_b712:
    jsr $8af2 ; HasJustPressedB
    bcc B17_b71c
    ldx #$a7
    jmp $8ce8 ; DoStateTransition
B17_b71c:
    jsr $89f7 ; $89f7
    bcc B17_b726
    ldx #$b1
    jmp $8ce8 ; DoStateTransition
B17_b726:
    jsr $8a15 ; WillEnterDoor
    bcc B17_b730
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_b730:
    jsr $8a5d ; HasSlopeStateChanged
    bcc B17_b73a
    ldx #$b0
    jmp $8ce8 ; DoStateTransition
B17_b73a:
    jsr $89e6 ; HasJustLeftWater
    bcc B17_b744
    ldx #$b2
    jmp $8ce8 ; DoStateTransition
B17_b744:
    jsr $8957 ; TryDiscardCopyAbility
    bcc B17_b74e
    ldx #$01
    jmp $8ce8 ; DoStateTransition
B17_b74e:
    jmp $805b ; KirbyFinalize


KSTB1_HammerWaterSwim:
    MOV         $05E1,#$05                  ; 17B751/11E10505
    MOV         $05E4,#$FF                  ; 17B755/11E405FF
    ONTICK      $17B789                     ; 17B759/0889B717
    MOV         REG,$05F5                   ; 17B75D/1CF505
    TABLEJMP    #5                          ; 17B760/0F05
    .word       L_17B76C                    ; 17B762/6CB7
    .word       L_17B76F                    ; 17B764/6FB7
    .word       L_17B77D                    ; 17B766/7DB7
    .word       L_17B77A                    ; 17B768/7AB7
    .word       L_17B77D                    ; 17B76A/7DB7
L_17B76C:
    SETPOSE     #$32                        ; 17B76C/5032
    HALT                                    ; 17B76E/09

L_17B76F:
    ASMCALL     $DE4B                       ; 17B76F/D04BDE // Play sound effect
    .byte       $48                         ; 17B772/48
    SETPOSE     #$6C, WAIT #10              ; 17B773/5A6C
L_17B775:
    INC2POSE    WAIT #6                     ; 17B775/96
L_17B776:
    INC2POSE    WAIT #10                    ; 17B776/9A
L_17B777:
    A_JMP       L_17B76F                    ; 17B777/176FB7

L_17B77A:
    SETPOSE     #$72                        ; 17B77A/5072
    HALT                                    ; 17B77C/09

L_17B77D:
    ASMCALL     $DE4B                       ; 17B77D/D04BDE // Play sound effect
    .byte       $48                         ; 17B780/48
    SETPOSE     #$64, WAIT #10              ; 17B781/5A64
L_17B783:
    INC2POSE    WAIT #10                    ; 17B783/9A
L_17B784:
    INC2POSE    WAIT #10                    ; 17B784/9A
L_17B785:
    INC2POSE    WAIT #10                    ; 17B785/9A
L_17B786:
    A_JMP       L_17B77D                    ; 17B786/177DB7

B17_b789:
    jsr $8883 ; $8883
    jsr $9c5a ; SetKirbyDirection
    jsr $8fcc ; SetKirbyPoseDirection
    jsr $8112 ; GetKirbyVelXAbs
    jsr $874b ; $874b
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $8bab ; $8bab
    bcc B17_b7a8
    ldx #$97
    jmp $8ce8 ; DoStateTransition
B17_b7a8:
    jsr $904a ; TODO_OtherKirbyMapCollision
    jsr $8af2 ; HasJustPressedB
    bcc B17_b7b5
    ldx #$a8
    jmp $8ce8 ; DoStateTransition
B17_b7b5:
    jsr $8a06 ; $8a06
    bcc B17_b7bf
    ldx #$b1
    jmp $8ce8 ; DoStateTransition
B17_b7bf:
    jsr $89e6 ; HasJustLeftWater
    bcc B17_b7c9
    ldx #$b2
    jmp $8ce8 ; DoStateTransition
B17_b7c9:
    jsr $8a15 ; WillEnterDoor
    bcc B17_b7d3
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_b7d3:
    jsr $8957 ; TryDiscardCopyAbility
    bcc B17_b7dd
    ldx #$01
    jmp $8ce8 ; DoStateTransition
B17_b7dd:
    jmp $805b ; KirbyFinalize


KSTB1_HammerWaterSurface:
    ASMCALL     $9893                       ; 17B7E0/D09398 // Clear Kirby's underwater flag
    ASMCALL     $9952                       ; 17B7E3/D05299 // Create or replace kirby particle (slots 3 through 5) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
    .byte       $00                         ; 17B7E6/00
    .byte       $F8                         ; 17B7E7/F8
    .byte       $05                         ; 17B7E8/05
    .byte       $00                         ; 17B7E9/00
    A_JMP       KST9E_HammerJump                    ; 17B7EA/17B4AE

L_17B7ED:
    A_JSR       L_17B806                    ; 17B7ED/1806B8
    ASMCALL     $9952                       ; 17B7F0/D05299 // Create or replace kirby particle (slots 3 through 5) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
    .byte       $00                         ; 17B7F3/00
    .byte       $00                         ; 17B7F4/00
    .byte       $03                         ; 17B7F5/03
    .byte       $00                         ; 17B7F6/00
    ASMCALL     $8FDC                       ; 17B7F7/D0DC8F // Set pose (respect facing)
    .byte       $00                         ; 17B7FA/00
    WAIT        #16                         ; 17B7FB/0610
L_17B7FD:
    A_JMP       KSTDA_UFOIdle                    ; 17B7FD/171EB8

L_17B800:
    A_JSR       L_17B806                    ; 17B800/1806B8
    A_JMP       KSTDA_UFOIdle                    ; 17B803/171EB8

L_17B806:
    MOV         $05E0,#$0D                  ; 17B806/11E0050D
    SPRITEMAP   L_1C800C                     ; 17B80A/1A0C801C
    ASMCALL     $B812                       ; 17B80E/D012B8
    A_RTS                                   ; 17B811/19

B17_b812:
    lda OBJ_var1+1
    lsr a
    lsr a
    lsr a
    lsr a
    lsr a
    sta OBJ_var0+1
    rts


KSTDA_UFOIdle:
    MOV         $05E1,#$00                  ; 17B81E/11E10500
    MOV         VAR2,#$00                   ; 17B822/0D0200
    ASMCALL     $987D                       ; 17B825/D07D98 // Zero Kirby's velocities
    ONTICK      $17B836                     ; 17B828/0836B817
L_17B82C:
    ASMCALL     $8FDC, WAIT #8              ; 17B82C/D8DC8F // Set pose (respect facing)
    .byte       $00                         ; 17B82F/00
L_17B830:
    INC2POSE    WAIT #8                     ; 17B830/98
L_17B831:
    INC2POSE    WAIT #8                     ; 17B831/98
L_17B832:
    INC2POSE    WAIT #8                     ; 17B832/98
L_17B833:
    A_JMP       L_17B82C                    ; 17B833/172CB8

B17_b836:
    jsr $b870 ; $b870
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $9016 ; MAYBE_KirbyCeilingFloorCollision
    jsr $904a ; TODO_OtherKirbyMapCollision
    jsr $b87d ; $b87d
    bcc B17_b84f
    ldx #$db
    jmp $8ce8 ; DoStateTransition
B17_b84f:
    jsr $b92e ; $b92e
    bcc B17_b859
    ldx #$dc
    jmp $8ce8 ; DoStateTransition
B17_b859:
    jsr $8a15 ; WillEnterDoor
    bcc B17_b863
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_b863:
    jsr $8957 ; TryDiscardCopyAbility
    bcc B17_b86d
    ldx #$01
    jmp $8ce8 ; DoStateTransition
B17_b86d:
    jmp $805b ; KirbyFinalize
B17_b870:
    lda frame_counter
    and #$07
    beq B17_b878
    rts
B17_b878:
    lda #$09
    jmp $f826 ; PlaySoundEffect
B17_b87d:
    lda OBJ_var2+1
    cmp #$09
    bcs B17_b887
    inc OBJ_var2+1
B17_b887:
    jsr $ba52 ; $ba52
    tax
    bpl B17_b88f
    clc
    rts
B17_b88f:
    ldy #$03
    ldx OBJ_var0+1
    beq B17_b89b
    cpx #$04
    beq B17_b89b
    dey
B17_b89b:
    sta OBJ_var0+1
    ldx #$00
    lda temp_pad1_hold
    and #$01
    bne B17_b8ad
    inx
    lda temp_pad1_hold
    and #$02
    beq B17_b8c1
B17_b8ad:
    lda $b8c7,x
    cmp OBJ_var1+1
    beq B17_b8b6
    dey
B17_b8b6:
    sta OBJ_var1+1
    lda OBJ_var2+1
    cmp #$09
    bcs B17_b8c1
    dey
B17_b8c1:
    tya
    sta OBJ_var2+1
    sec
    rts
;b8c7
.byte $40,$C0


KSTDB_UFOMove:
    MOV         $05E1,#$01                  ; 17B8C9/11E10501
    ONTICK      $17B8E5                     ; 17B8CD/08E5B817
    MOV         REG,VAR2                    ; 17B8D1/1E02
    JNE         L_17B8DB                    ; 17B8D3/0BDBB8
    ASMCALL     $8FDC, WAIT #8              ; 17B8D6/D8DC8F // Set pose (respect facing)
    .byte       $08                         ; 17B8D9/08
L_17B8DA:
    INC2POSE    WAIT #8                     ; 17B8DA/98
L_17B8DB:
    ASMCALL     $8FDC, WAIT #2              ; 17B8DB/D2DC8F // Set pose (respect facing)
    .byte       $00                         ; 17B8DE/00
L_17B8DF:
    INC2POSE    WAIT #2                     ; 17B8DF/92
L_17B8E0:
    INC2POSE    WAIT #2                     ; 17B8E0/92
L_17B8E1:
    INC2POSE    WAIT #2                     ; 17B8E1/92
L_17B8E2:
    A_JMP       L_17B8DB                    ; 17B8E2/17DBB8

B17_b8e5:
    jsr $b870 ; $b870
    jsr $ba6b ; $ba6b
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $9016 ; MAYBE_KirbyCeilingFloorCollision
    jsr $904a ; TODO_OtherKirbyMapCollision
    jsr $b922 ; $b922
    bcc B17_b901
    ldx #$da
    jmp $8ce8 ; DoStateTransition
B17_b901:
    jsr $b92e ; $b92e
    bcc B17_b90b
    ldx #$dc
    jmp $8ce8 ; DoStateTransition
B17_b90b:
    jsr $8a15 ; WillEnterDoor
    bcc B17_b915
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_b915:
    jsr $8957 ; TryDiscardCopyAbility
    bcc B17_b91f
    ldx #$01
    jmp $8ce8 ; DoStateTransition
B17_b91f:
    jmp $805b ; KirbyFinalize
B17_b922:
    jsr $ba52 ; $ba52
    cmp OBJ_var0+1
    bne B17_b92c
    clc
    rts
B17_b92c:
    sec
    rts
B17_b92e:
    lda temp_pad1_press
    and #$c0
    bne B17_b936
    clc
    rts
B17_b936:
    sec
    rts

KSTDC_UFOCharge:
    MOV         $05E1,#$0C                  ; 17B938/11E1050C
    ONTICK      $17B9FB                     ; 17B93C/08FBB917
    MOV         VAR3,#$00                   ; 17B940/0D0300
    ASMCALL     $8FDC                       ; 17B943/D0DC8F // Set pose (respect facing)
    .byte       $0C                         ; 17B946/0C
    LOOP        #16                         ; 17B947/0110
        WAIT        #2                          ; 17B949/0602
L_17B94B:
        INC2POSE    WAIT #1                     ; 17B94B/91
L_17B94C:
        INC2POSE    WAIT #1                     ; 17B94C/91
L_17B94D:
        ADDPOSE     #-4                         ; 17B94D/60FC
        ADD         VAR3,#1                     ; 17B94F/13030201
    ENDLOOP                                 ; 17B953/02
    ASMCALL     $8FDC, WAIT #1              ; 17B954/D1DC8F // Set pose (respect facing)
    .byte       $0C                         ; 17B957/0C
L_17B958:
    ADDPOSE     #4, WAIT #1                 ; 17B958/6104
L_17B95A:
    ADDPOSE     #-4, WAIT #1                ; 17B95A/61FC
L_17B95C:
    A_JMP       L_17B958                    ; 17B95C/1758B9

KSTDD_UFOShoot:
    ASMCALL     $BA3C                       ; 17B95F/D03CBA
    TABLEJSR    #4                          ; 17B962/1004
    .word       L_17B96F                    ; 17B964/6FB9
    .word       L_17B9D7                    ; 17B966/D7B9
    .word       L_17B9E3                    ; 17B968/E3B9
    .word       L_17B9EF                    ; 17B96A/EFB9
    A_JMP       KSTDA_UFOIdle                    ; 17B96C/171EB8

L_17B96F:
    ONTICK      $17BA05                     ; 17B96F/0805BA17
    TASK        L_17B986                    ; 17B973/0786B9
    ASMCALL     $8FDC                       ; 17B976/D0DC8F // Set pose (respect facing)
    .byte       $0C                         ; 17B979/0C
    LOOP        #8                          ; 17B97A/0108
        ASMCALL     $DE4B, WAIT #1              ; 17B97C/D14BDE // Play sound effect
        .byte       $1D                         ; 17B97F/1D
L_17B980:
        INC2POSE    WAIT #1                     ; 17B980/91
L_17B981:
        DEC2POSE    WAIT #1                     ; 17B981/A1
L_17B982:
        INC2POSE    WAIT #1                     ; 17B982/91
L_17B983:
        DEC2POSE                                ; 17B983/A0
    ENDLOOP                                 ; 17B984/02
    A_RTS                                   ; 17B985/19

L_17B986:
    LOOP        #2                          ; 17B986/0102
        ASMCALL     $99EA, WAIT #2              ; 17B988/D2EA99 // Create kirby projectile (slots 6 through 8) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
        .byte       $0A                         ; 17B98B/0A
        .byte       $FB                         ; 17B98C/FB
        .byte       $06                         ; 17B98D/06
        .byte       $C0                         ; 17B98E/C0
L_17B98F:
    ENDLOOP                                 ; 17B98F/02
    LOOP        #2                          ; 17B990/0102
        ASMCALL     $99EA, WAIT #2              ; 17B992/D2EA99 // Create kirby projectile (slots 6 through 8) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
        .byte       $0A                         ; 17B995/0A
        .byte       $FB                         ; 17B996/FB
        .byte       $06                         ; 17B997/06
        .byte       $D0                         ; 17B998/D0
L_17B999:
    ENDLOOP                                 ; 17B999/02
    LOOP        #2                          ; 17B99A/0102
        ASMCALL     $99EA, WAIT #2              ; 17B99C/D2EA99 // Create kirby projectile (slots 6 through 8) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
        .byte       $0A                         ; 17B99F/0A
        .byte       $FB                         ; 17B9A0/FB
        .byte       $06                         ; 17B9A1/06
        .byte       $E0                         ; 17B9A2/E0
L_17B9A3:
    ENDLOOP                                 ; 17B9A3/02
    LOOP        #2                          ; 17B9A4/0102
        ASMCALL     $99EA, WAIT #2              ; 17B9A6/D2EA99 // Create kirby projectile (slots 6 through 8) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
        .byte       $0A                         ; 17B9A9/0A
        .byte       $FB                         ; 17B9AA/FB
        .byte       $06                         ; 17B9AB/06
        .byte       $F0                         ; 17B9AC/F0
L_17B9AD:
    ENDLOOP                                 ; 17B9AD/02
    LOOP        #2                          ; 17B9AE/0102
        ASMCALL     $99EA, WAIT #2              ; 17B9B0/D2EA99 // Create kirby projectile (slots 6 through 8) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
        .byte       $0A                         ; 17B9B3/0A
        .byte       $FB                         ; 17B9B4/FB
        .byte       $06                         ; 17B9B5/06
        .byte       $00                         ; 17B9B6/00
L_17B9B7:
    ENDLOOP                                 ; 17B9B7/02
    LOOP        #2                          ; 17B9B8/0102
        ASMCALL     $99EA, WAIT #2              ; 17B9BA/D2EA99 // Create kirby projectile (slots 6 through 8) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
        .byte       $0A                         ; 17B9BD/0A
        .byte       $FB                         ; 17B9BE/FB
        .byte       $06                         ; 17B9BF/06
        .byte       $10                         ; 17B9C0/10
L_17B9C1:
    ENDLOOP                                 ; 17B9C1/02
    LOOP        #2                          ; 17B9C2/0102
        ASMCALL     $99EA, WAIT #2              ; 17B9C4/D2EA99 // Create kirby projectile (slots 6 through 8) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
        .byte       $0A                         ; 17B9C7/0A
        .byte       $FB                         ; 17B9C8/FB
        .byte       $06                         ; 17B9C9/06
        .byte       $20                         ; 17B9CA/20
L_17B9CB:
    ENDLOOP                                 ; 17B9CB/02
    LOOP        #2                          ; 17B9CC/0102
        ASMCALL     $99EA, WAIT #2              ; 17B9CE/D2EA99 // Create kirby projectile (slots 6 through 8) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
        .byte       $0A                         ; 17B9D1/0A
        .byte       $FB                         ; 17B9D2/FB
        .byte       $06                         ; 17B9D3/06
        .byte       $30                         ; 17B9D4/30
L_17B9D5:
    ENDLOOP                                 ; 17B9D5/02
    ENDTASK                                 ; 17B9D6/0C

L_17B9D7:
    ASMCALL     $DE4B                       ; 17B9D7/D04BDE // Play sound effect
    .byte       $42                         ; 17B9DA/42
    ASMCALL     $99EA                       ; 17B9DB/D0EA99 // Create kirby projectile (slots 6 through 8) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
    .byte       $0A                         ; 17B9DE/0A
    .byte       $FB                         ; 17B9DF/FB
    .byte       $03                         ; 17B9E0/03
    .byte       $00                         ; 17B9E1/00
    A_RTS                                   ; 17B9E2/19

L_17B9E3:
    ASMCALL     $DE4B                       ; 17B9E3/D04BDE // Play sound effect
    .byte       $47                         ; 17B9E6/47
    ASMCALL     $99EA                       ; 17B9E7/D0EA99 // Create kirby projectile (slots 6 through 8) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
    .byte       $0A                         ; 17B9EA/0A
    .byte       $FB                         ; 17B9EB/FB
    .byte       $00                         ; 17B9EC/00
    .byte       $00                         ; 17B9ED/00
    A_RTS                                   ; 17B9EE/19

L_17B9EF:
    ASMCALL     $DE4B                       ; 17B9EF/D04BDE // Play sound effect
    .byte       $32                         ; 17B9F2/32
    ASMCALL     $99EA                       ; 17B9F3/D0EA99 // Create kirby projectile (slots 6 through 8) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
    .byte       $0A                         ; 17B9F6/0A
    .byte       $FB                         ; 17B9F7/FB
    .byte       $08                         ; 17B9F8/08
    .byte       $00                         ; 17B9F9/00
    A_RTS                                   ; 17B9FA/19

B17_b9fb:
    jsr $ba32 ; $ba32
    bcc B17_ba05
    ldx #$dd
    jmp $8ce8 ; DoStateTransition
B17_ba05:
    jsr $b870 ; $b870
    jsr $ba52 ; $ba52
    bpl B17_ba13
    jsr $987d ; ZeroKirbyVelocity
    jmp $ba19 ; $ba19
B17_ba13:
    sta OBJ_var0+1
    jsr $ba6b ; $ba6b
B17_ba19:
    jsr $95cd ; SetKirbyPosition
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $9016 ; MAYBE_KirbyCeilingFloorCollision
    jsr $904a ; TODO_OtherKirbyMapCollision
    jsr $8a15 ; WillEnterDoor
    bcc B17_ba2f
    ldx #$00
    jmp $8ce8 ; DoStateTransition
B17_ba2f:
    jmp $805b ; KirbyFinalize
B17_ba32:
    lda temp_pad1_hold
    and #$c0
    beq B17_ba3a
    clc
    rts
B17_ba3a:
    sec
    rts
B17_ba3c:
    ldx #$00
    lda OBJ_var3+1
    cmp #$02
    bcc B17_ba50
    inx
    cmp #$08
    bcc B17_ba50
    inx
    cmp #$10
    bcc B17_ba50
    inx
B17_ba50:
    txa
    rts
B17_ba52:
    lda temp_pad1_hold
    and #$0f
    tay
    lda $ba5b,y
    rts
;ba5b
.byte $FF,$02,$06,$FF,$04,$03,$05,$FF
.byte $00,$01,$07,$FF,$FF,$FF,$FF,$FF
B17_ba6b:
    ldx OBJ_var0+1
    lda $ba99,x
    sta kirby_vel_y+0
    lda $baa1,x
    sta kirby_vel_y+1
    lda $ba89,x
    sta kirby_vel_x+0
    lda $ba91,x
    sta kirby_vel_x+1
    jmp $8112 ; GetKirbyVelXAbs
;ba89
.byte $00,$00,$80,$00,$00,$00,$80,$00
.byte $00,$02,$02,$02,$00,$FE,$FD,$FE
.byte $00,$00,$00,$00,$00,$00,$00,$00
.byte $FE,$FF,$00,$01,$02,$01,$00,$FF

; cutscene where you fly up with the star rod?
L_17BAA9:
    MOV         $05E0,#$0E                  ; 17BAA9/11E0050E
    MOV         $05E3,#$18                  ; 17BAAD/11E30518
    OR          $05FB,#$20                  ; 17BAB1/16FB050120
    SPRITEMAP   L_1C8134                     ; 17BAB6/1A34811C
    ASMCALL     $B812                       ; 17BABA/D012B8
    MOV         VAR2,#$09                   ; 17BABD/0D0209
    ASMCALL     $BACC                       ; 17BAC0/D0CCBA
    ONMOVE      $D8A6                       ; 17BAC3/23A6D8
    SETYCAMERAVEL#$0035                     ; 17BAC6/333500
    A_JMP       L_17BB2E                    ; 17BAC9/172EBB

B17_bacc:
    lda OBJ_store_x_lo+1
    sec
    sbc camera_x
    sta a:kirby_x_lo
    lda OBJ_store_x_hi+1
    sbc camera_x+1
    sta a:kirby_x_hi
    lda OBJ_store_y_lo+1
    sec
    sbc camera_y
    sta a:kirby_y_lo
    lda OBJ_store_y_hi+1
    sbc camera_y+1
    sta a:kirby_y_hi
    rts
B17_baef:
    jsr $856f ; SetKirbyVelX
    jsr $813a ; SetVelXFromKirby
    jsr $87ad ; SetVelYFromKirby
    lda kirby_flags
    bmi B17_bb00
    jsr $97ed ; $97ed
B17_bb00:
    jsr $d871 ; AddObjectVelXY
    lda a:kirby_x_lo
    cmp #$10
    bcs B17_bb0e
    lda #$10
    bne B17_bb14
B17_bb0e:
    cmp #$f0
    bcc B17_bb17
    lda #$ef
B17_bb14:
    sta a:kirby_x_lo
B17_bb17:
    lda a:kirby_y_lo
    cmp #$18
    bcs B17_bb22
    lda #$18
    bne B17_bb28
B17_bb22:
    cmp #$a8
    bcc B17_bb2b
    lda #$a7
B17_bb28:
    sta a:kirby_y_lo
B17_bb2b:
    jmp $d923 ; AS_Position_CameraRelative

; star rod flying?
L_17BB2E:
    ONTICK      $17BB3C                     ; 17BB2E/083CBB17
L_17BB32:
    SETPOSE     #$00                        ; 17BB32/5000
    WAIT        #48                         ; 17BB34/0630
L_17BB36:
    INCPOSE     WAIT #3                     ; 17BB36/73
L_17BB37:
    INCPOSE     WAIT #4                     ; 17BB37/74
L_17BB38:
    DECPOSE     WAIT #3                     ; 17BB38/83
L_17BB39:
    A_JMP       L_17BB32                    ; 17BB39/1732BB

B17_bb3c:
    jsr $bb8b ; $bb8b
    jsr $baef ; $baef
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $9016 ; MAYBE_KirbyCeilingFloorCollision
    jsr $904a ; TODO_OtherKirbyMapCollision
    jsr $bb62 ; $bb62
    bcc B17_bb55
    ldx #$de
    jmp $8ce8 ; DoStateTransition
B17_bb55:
    jsr $bb81 ; $bb81
    bcc B17_bb5f
    ldx #$ec
    jmp $8ce8 ; DoStateTransition
B17_bb5f:
    jmp $805b ; KirbyFinalize
B17_bb62:
    lda temp_pad1_press
    and #$c0
    bne B17_bb7a
    lda temp_pad1_hold
    and #$c0
    beq B17_bb78
    inc OBJ_var3+1
    lda OBJ_var3+1
    cmp #$0a
    bcs B17_bb7a
B17_bb78:
    clc
    rts
B17_bb7a:
    lda #$00
    sta OBJ_var3+1
    sec
    rts
B17_bb81:
    lda camera_y+0
    sec
    sbc #$5d
    lda camera_y+1
    sbc #$03
    rts
B17_bb8b:
    jsr $ba52 ; $ba52
    bmi B17_bb9a
    sta OBJ_var0+1
    ldx #$00
    stx OBJ_var2+1
    beq B17_bbaa
B17_bb9a:
    lda OBJ_var2+1
    cmp #$09
    bcs B17_bbc6
    inc OBJ_var2+1
    lda OBJ_var0+1
    clc
    adc #$08
B17_bbaa:
    tax
    lda $bbe9,x
    sta kirby_vel_y+0
    lda $bbf9,x
    sta kirby_vel_y+1
    lda $bbc9,x
    sta kirby_vel_x+0
    lda $bbd9,x
    sta kirby_vel_x+1
    jmp $8112 ; GetKirbyVelXAbs
B17_bbc6:
    jmp $987d ; ZeroKirbyVelocity
;bbc9
.byte $00,$6A,$00,$6A,$00,$96,$00,$96
.byte $00,$5A,$80,$5A,$00,$A6,$80,$A6
.byte $00,$01,$02,$01,$00,$FE,$FE,$FE
.byte $00,$00,$00,$00,$00,$FF,$FF,$FF
.byte $00,$96,$00,$6A,$00,$6A,$00,$96
.byte $80,$A6,$00,$5A,$80,$5A,$00,$A6
.byte $FE,$FE,$00,$01,$02,$01,$00,$FE
.byte $FF,$FF,$00,$00,$00,$00,$00,$FF


KSTDE_StarRodFlyingShoot:
    ONTICK      $17BC24                     ; 17BC09/0824BC17
    SETPOSE     #$03, WAIT #2               ; 17BC0D/5203
L_17BC0F:
    ASMCALL     $99EA                       ; 17BC0F/D0EA99 // Create kirby projectile (slots 6 through 8) of type `arg3`, offset by (`arg1`, `arg2`) with VAR0=0, VAR1=self.VAR1+`arg4`
    .byte       $08                         ; 17BC12/08
    .byte       $FC                         ; 17BC13/FC
    .byte       $0C                         ; 17BC14/0C
    .byte       $00                         ; 17BC15/00
    ASMCALL     $DE4B                       ; 17BC16/D04BDE // Play sound effect
    .byte       $1B                         ; 17BC19/1B
    INCPOSE     WAIT #2                     ; 17BC1A/72
L_17BC1B:
    INCPOSE     WAIT #2                     ; 17BC1B/72
L_17BC1C:
    INCPOSE     WAIT #2                     ; 17BC1C/72
L_17BC1D:
    INCPOSE     WAIT #2                     ; 17BC1D/72
L_17BC1E:
    INCPOSE     WAIT #3                     ; 17BC1E/73
L_17BC1F:
    DECPOSE     WAIT #2                     ; 17BC1F/82
L_17BC20:
    INC2POSE    WAIT #4                     ; 17BC20/94
L_17BC21:
    A_JMP       L_17BB2E                    ; 17BC21/172EBB

B17_bc24:
    jsr $bb8b ; $bb8b
    jsr $baef ; $baef
    jsr $9021 ; MAYBE_KirbyWallCollision
    jsr $9016 ; MAYBE_KirbyCeilingFloorCollision
    jsr $904a ; TODO_OtherKirbyMapCollision
    jsr $bb81 ; $bb81
    bcc B17_bc3d
    ldx #$ec
    jmp $8ce8 ; DoStateTransition
B17_bc3d:
    jmp $805b ; KirbyFinalize


KSTEC_Unknown:
    SPRITEMAP   L_1C8DA6                     ; 17BC40/1AA68D1C
    SETPOSE     #$48                        ; 17BC44/5048
    JML         KSTEE_Miss                    ; 17BC46/03F8A414

; CODE OR DATA -- $17BC4A .. $18A311
incbinRange "../split/prg/bank17.bin", $1C4A, $2000