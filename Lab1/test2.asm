 org $8000
 ldx #$8100

 ldaa #0
 staa 0,x
 ldaa #10
 staa 1,x
 ldaa #0
 staa 2,x
 ldaa #2
 staa 3,x
 ldaa #0
 staa 4,x
 ldaa #8
 staa 5,x
 ldaa #0
 staa 6,x
 ldaa #5
 staa 7,x

 ldx 0,x
 addx 2,x
 addx 4,x
 dex 6,x