 org $8000
 ldx #$8100
 ldaa #%11100001

 staa 0,x
 staa 1,x
 staa 2,x
 staa 3,x
 staa 4,x
 staa 5,x
 staa 6,x
 staa 7,x
 clc

 bclr 0,x,#%11111110
 ror 0,x
 ror 0,x

 bclr 1,x,#%11111101
 ror 1,x
 ror 1,x
 ror 1,x
 ror 1,x

 bclr 2,x,#%11111011
 rol 2,x
 rol 2,x
 rol 2,x

 bclr 3,x,#%11110111
 rol 3,x
 bclr 4,x,#%11101111
 ror 4,x

 bclr 5,x,#%11011111
 ror 5,x
 ror 5,x
 ror 5,x

 bclr 6,x,#%10111111
 rol 6,x
 rol 6,x
 rol 6,x
 rol 6,x

 bclr 7,x,#%01111111
 rol 7,x
 rol 7,x


 clrb
 addb 0,x
 addb 1,x
 addb 2,x
 addb 3,x
 addb 4,x
 addb 5,x
 addb 6,x
 addb 7,x

