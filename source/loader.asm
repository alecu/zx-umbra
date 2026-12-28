; ============================================================================
;  Tape loader: runs at #8000, moves itself to the top of bank 2 and brings in the
;  picture and eight packed blocks without headers. graphics/tape.py makes the tape
; ============================================================================
        DEVICE NONE
        ORG #8000
        di
        ld hl,body
        ld de,HOME
        ld bc,bodyEnd-bodyStart
        ldir
        jp HOME
body:
HOME    EQU #BE00             ; behind everything that comes from the tape
        DISP HOME
bodyStart:
        ld sp,#C000
        ld ix,#4000             ; the picture first
        ld de,6912
        call load
        ld hl,list
.next:  ld a,(hl)               ; port #7FFD, place and length on the tape, place of the unpacked data
        inc hl
        or a
        jr z,.go
        ld bc,#7FFD
        out (c),a
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        push de
        pop ix
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        push ix
        push hl
        call load
        pop hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ex (sp),hl
        call unpack
.bar:   ld hl,#5AE4             ; the next part of the bar in the picture lights up
        ld b,3
.lit:   ld (hl),#46
        inc l
        djnz .lit
        ld (.bar+1),hl
        pop hl
        jr .next
.go:    ld a,#10
        ld bc,#7FFD
        out (c),a
        jp START

; the ROM's own routine, entered behind the point where it prepares to return to BASIC
load:   ld a,#FF
        scf
        inc d
        ex af,af'
        dec d
        di
        ld a,8
        out (#FE),a
        call #0562
        ret c
        rst 0                   ; tape loading error

; HL -> packed data, DE -> target. Bit 0: a byte as it is. Bit 1: length - 1, distance
; (a byte; if its top bit is set, more of it follows). Numbers are Elias gamma codes
unpack: ld a,#80
.byte:  ldi
.item:  add a,a
        call z,.fill
        jr nc,.byte
        call .gamma
        ret c                   ; a length beyond 16 bits marks the end
        push bc
        ld c,(hl)
        inc hl
        ld b,0
        bit 7,c
        jr z,.near
        res 7,c
        push bc
        call .gamma             ; high * 128 + low
        ex (sp),hl
        push hl                 ; low part
        ld h,b
        ld l,c
        DUP 7
        add hl,hl
        EDUP
        pop bc
        add hl,bc
        ld b,h
        ld c,l
        pop hl
.near:  ex (sp),hl              ; HL = length - 1, BC = distance - 1
        push de
        ex de,hl
        scf
        sbc hl,bc               ; source = target - distance
        ld b,d
        ld c,e
        inc bc
        pop de
        ldir
        pop hl
        jr .item
.gamma: ld bc,1
.g:     add a,a
        call z,.fill
        ccf
        ret nc                  ; 1 = that was all
        add a,a
        call z,.fill
        rl c
        rl b
        jr nc,.g
        ret
.fill:  ld a,(hl)
        inc hl
        rla
        ret
list:   INCLUDE "data/tapelist.inc"
        DB 0
bodyEnd:
        ASSERT $ < #BFC0
        ENT
        OUTEND
