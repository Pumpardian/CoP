 org $8000
 ldx #$8100

 ldaa #255
 staa 0,x
 ldaa #255
 staa 1,x
 ldaa #255
 staa 2,x
 ldaa #0
 staa 5,x
 
 ldaa 0,x
 ldab 1,x
 mul
 staa 3,x
 stab 4,x

 ldaa 2,x
 mul
 staa 6,x
 stab 12,x

 ldaa 2,x
 ldab 3,x
 mul
 addd 5,x

 stab 11,x
 staa 10,x

