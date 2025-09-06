 org $8000

 ldaa #%10100101
 ldx #$8100
 
 staa 0,x
 staa 1,x

 bclr 0,x,#%11110000
 bclr 1,x,#%00001111
 ror 1,x
 ror 1,x
 ror 1,x
 ror 1,x
 rol 0,x
 rol 0,x
 rol 0,x
 rol 0,x
 
 ldaa 0,x
 ldab 1,x
 
 clc
 aba