.define MMC5 1
; set above to 0 to use mmc3 (vanilla) or to 1 to use mmc5 (super ultra deluxe)

.define PAD_A 1 << 7
.define PAD_B 1 << 6
.define PAD_SELECT 1 << 5
.define PAD_START 1 << 4
.define PAD_UP 1 << 3
.define PAD_DOWN 1 << 2
.define PAD_LEFT 1 << 1
.define PAD_RIGHT 1 << 0

;NES registers
.if MMC5
    ; This is a temporary workaround for MMC5 shenanigans:
    ; When the MMC5 detects 8x16 sprite mode being enabled,
    ; it separates CHR windows for BG and sprites, requiring
    ; some extra work to make code edits to account for this.
    ; However it only detects writes to $2000 for this even though
    ; the PPU registers are mirrored every 8 bytes through $3FFF.
    ; So if we just write to a mirror instead, we don't have to
    ; account for this feature.
    ; 
    ; We probably SHOULD do it properly cause that is awesome,
    ; so again consider this a temporary workaround.
    .define PPUCTRL $2000
.else ; MMC3
    .define PPUCTRL $2000
.endif
;76543210
;--------
;VPHBSINN
;||||||||
;||||||++- Base nametable address
;||||||    (0 = $2000; 1 = $2400; 2 = $2800; 3 = $2C00)
;|||||+--- VRAM address increment per CPU read/write of PPUDATA
;|||||     (0: add 1, going across; 1: add 32, going down)
;||||+---- Sprite pattern table address for 8x8 sprites
;||||      (0: $0000; 1: $1000; ignored in 8x16 mode)
;|||+------ Background pattern table address (0: $0000; 1: $1000)
;||+------- Sprite size (0: 8x8 pixels; 1: 8x16 pixels – see PPU OAM#Byte 1)
;|+-------- PPU master/slave select
;|          (0: read backdrop from EXT pins; 1: output color on EXT pins)
;+--------- Vblank NMI enable (0: off, 1: on)

.define PPUC_SPR_TableF 1 << 3



.define PPUMASK $2001
.define PPUSTATUS $2002
.define OAMADDR $2003
.define OAMDATA $2004
.define PPUSCROLL $2005
.define PPUADDR $2006
.define PPUDATA $2007

.define SQ1 $4000
.define SQ1_VOL $4000
.define SQ1_SWEEP $4001
.define SQ1_LO $4002
.define SQ1_HI $4003
.define SQ2 $4004
.define SQ2_VOL $4004
.define SQ2_SWEEP $4005
.define SQ2_LO $4006
.define SQ2_HI $4007
.define TRI $4008
.define TRI_LINEAR $4008
.define TRI_LO $400A
.define TRI_HI $400B
.define NOISE $400C
.define NOISE_VOL $400C
.define NOISE_LO $400E
.define NOISE_HI $400F
.define DMC $4010
.define DMC_FREQ $4010
.define DMC_RAW $4011
.define DMC_START $4012
.define DMC_LEN $4013
.define OAMDMA $4014
.define SND_CHN $4015
.define JOY1 $4016
.define JOY2 $4017 ;read
.define FRAME_COUNTER JOY2 ;write

;MMC3 registers
.define MMC3_BANKSELECT $8000
.define MMC3_BANKDATA $8001
.define MMC3_MIRROR $A000
.define MMC3_PRGRAMPROTECT $A001
.define MMC3_IRQLATCH $C000
.define MMC3_IRQRELOAD $C001
.define MMC3_IRQDISABLE $E000
.define MMC3_IRQENABLE $E001

;MMC5 registers
.if MMC5
    .define MMC5_PRGMODE $5100
    .define MMC5_CHRMODE $5101
    .define MMC5_PRGRAMPROTECT $5102
    .define MMC5_BANKDATA_RAM $5113
    .define MMC5_BANKDATA_8000 $5114
    .define MMC5_BANKDATA_A000 $5115
    .define MMC5_BANKDATA_C000 $5116
    .define MMC5_BANKDATA_E000 $5117
    
    .define MMC5_BANKDATA_CHR0000 $5120
    .define MMC5_BANKDATA_CHR0400 $5121
    .define MMC5_BANKDATA_CHR0800 $5122
    .define MMC5_BANKDATA_CHR0C00 $5123
    .define MMC5_BANKDATA_CHR1000 $5124
    .define MMC5_BANKDATA_CHR1400 $5125
    .define MMC5_BANKDATA_CHR1800 $5126
    .define MMC5_BANKDATA_CHR1C00 $5127
    .define MMC5_BANKDATA_CHR00001000 $5128
    .define MMC5_BANKDATA_CHR04001400 $5129
    .define MMC5_BANKDATA_CHR08001800 $512A
    .define MMC5_BANKDATA_CHR0C001C00 $512B
    .define MMC5_BANKDATA_EXT $5130
    
    .define MMC5_IRQ_SCANLINE $5203
    .define MMC5_IRQ_STATUS $5204
    
    .define MMC5_EXTRAM_MODE $5104
    .define MMC5_NTBL_ARR $5105
.endif ; MMC5

;register stuff
.define dmc_sampleaddr(label) (label - $C000) / 64
.define dmc_samplelen(labels, labele) ((labele - labels) - 1 ) / 16
