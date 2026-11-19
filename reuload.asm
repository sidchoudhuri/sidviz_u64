; reuload.asm - sidviz's REU loader for the Ultimate (64tass)
; sidviz sends a .reu in blocks into C64 RAM with the REST API (machine:writemem);
; this copies each block into the REU, then starts the video player. (When the Ultimate has
; loaded the .reu into the REU itself, from its REU preload setting, it only checks and starts.)
;
; Mailbox at $02A7 (sidviz writes it after the block):
;   +0  command: 1 = copy $2000.. into the REU, 2 = copy the REU into $2000.. (a check),
;                3 = start the player at $080E (sidviz has put it at $0801);
;                4 = send the Ultimate a command through its command interface (UCI, $DF1C-$DF1F):
;                    the command's bytes at $1E00, +1 its length; afterwards +1 = the length of the
;                    reply at $1C00, +2 = the length of the status at $1D00 (sidviz uses it to have
;                    the Ultimate load a .reu from its SD card into the REU);
;                0 = done
;   +1  REU address low, +2 middle, +3 bank
;   +4  length low, +5 high (0 = 64 KB)
;
; The code runs from the cassette buffer ($0340), clear of $0801 (the player) and $2000-$9FFF
; (the blocks); the UCI part runs from $C000 (it's only used before the player is sent). The
; border shows each block as it goes in.

mbox    = $02a7
reu     = $df00
buffer  = $2000
player  = $080e
uci     = $df1c             ; status (read) / control (write); +1 command data, +2 reply, +3 status
cmdbuf  = $1e00
databuf = $1c00
statbuf = $1d00

        * = $0801
        .word (+), 2026
        .null $9e, format("%d", start)
+       .word 0

start:  ldx #code_end - code - 1
cp:     lda code_src,x
        sta code,x
        dex
        bpl cp
        ldx #0                  ; (more than 128 bytes: counted up)
cpu:    lda ucode_src,x
        sta ucode,x
        inx
        cpx #ucode_end - ucode
        bne cpu
        jmp code

code_src:
        .logical $0340
code:   sei
        lda #0
        sta mbox
        sta $d020
wait:   lda mbox
        beq wait
        cmp #3
        beq go
        cmp #4
        bne copy
        jsr ucicmd
        lda #0
        sta mbox
        beq wait
copy:
        lda #<buffer
        sta reu+2
        lda #>buffer
        sta reu+3
        lda mbox+1
        sta reu+4
        lda mbox+2
        sta reu+5
        lda mbox+3
        sta reu+6
        lda mbox+4
        sta reu+7
        lda mbox+5
        sta reu+8
        lda #0
        sta reu+10              ; both addresses count up
        lda mbox
        cmp #2
        beq fetch
        lda #$90                ; stash (C64 -> REU), now
        bne do
fetch:  lda #$91                ; fetch (REU -> C64), now
do:     sta reu+1
        inc $d020
        lda #0
        sta mbox
        beq wait
go:     lda #0
        sta mbox
        sta $f0                 ; the player plays what's in the REU when $f0 is 0 (else, on an
                                ; Ultimate, it opens its file browser)
        cli
        jsr player              ; as SYS would; back to BASIC if it returns
        jmp $e37b
code_end:
        .endlogical

ucode_src:
        .logical $c000
ucode:
ucicmd: lda uci                 ; not idle: abort, and wait until it is
        and #$30
        beq idle
        lda #$04
        sta uci
w0:     lda uci
        and #$30
        bne w0
idle:   ldx #0
snd:    cpx mbox+1
        beq push
        lda cmdbuf,x
        sta uci+1
        inx
        bne snd
push:   lda #$01                ; push the command
        sta uci
        lda #0
        sta mbox+1
        sta mbox+2
busy:   lda uci                 ; wait while it's busy
        and #$30
        cmp #$10
        beq busy
        cmp #0
        beq fin
rd:     lda uci                 ; the reply, while there is some
        bpl stat
        lda uci+2
        ldx mbox+1
        cpx #$ff
        beq rd
        sta databuf,x
        inc mbox+1
        bne rd
stat:   lda uci                 ; the status, while there is some
        and #$40
        beq acc
        lda uci+3
        ldx mbox+2
        cpx #$ff
        beq stat
        sta statbuf,x
        inc mbox+2
        bne stat
acc:    lda #$02                ; taken: idle again, or busy with more
        sta uci
wa:     lda uci
        and #$30
        beq fin
        cmp #$10
        beq busy
        lda uci                 ; more data: read it once it's there
        and #$c0
        beq wa
        bne rd
fin:    rts
ucode_end:
        .endlogical
