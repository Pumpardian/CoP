 org $8000

 ldx #$8200
 ldy #0

loop
 ldaa 0,x
 bita #%00000001
 beq skipIncrement
 iny

skipIncrement
 inx
 cpx #$8300
 bne loop