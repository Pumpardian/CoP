 org $8000
 ldx #$8100

 ldaa #2
 staa 0,x
 ldaa #3
 staa 1,x
 ldaa #4
 staa 2,x
 
 ldaa 0,x
 ldab 1,x
 mul
 ldaa 2,x
 mul


 