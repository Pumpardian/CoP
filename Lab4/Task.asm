.model small
org 100h

.data
newLine db 0ah,0dh,'$'
space db " $"
inputMessage db "ENTER NUMBERS (30 times)",0ah,0dh,'$'
wrongMessage db 0ah,0dh,"ENTERED NUMBER IS IN WRONG FORMAT (needs to be 0-255). RETRY",0ah,0dh,'$'
numberArray db 30 DUP (?),'$'

inputBuffer db 3
inputLength db '$'
input db 4 DUP ('$')

.code
start:
    mov ax,@data
    mov ds,ax
    mov es,ax
    
inputNumbers:
    lea di,numberArray
    mov cx,30
    
    inputLoop: 
        call parse
        stosb
    loop inputLoop

division:
    mov cx,30
     
    call findMax
    call divide

output:
    lea si,numberArray
    mov cx,30
    mov bx,10
    
    mov ah,09h
    lea dx,newLine
    int 21h
        
    outputLoop:
        mov ax,0h
        lodsb
        call convertToString
        mov ah,09h
        lea dx,input
        int 21h
        lea dx,space
        int 21h
    loop outputLoop

end:
    mov ax, 4c00h
    int 21h
    
parse proc
    push cx
    
    startParse:
        mov ah,0ah
        lea dx,inputBuffer
        int 21h
        
        mov ax,0h
        mov bx,0h
        mov cl,inputLength
        lea si,input
        
        parseLoop:
            call power
            lodsb
            sub al,'0'
            
            cmp al,0h
            jl wrongInput
            cmp al,9h
            jg wrongInput
            
        loop parseLoop
            
        parseEnd:   
        call clearInput
        pop cx
        ret
    
    wrongInput:
        mov ah,09h
        lea dx,wrongMessage
        int 21h
        call clearInput
        jmp startParse
    
parse endp

power proc
    push cx
    
    mov al,1
    mov bl,10
    dec cl
    cmp cl,0
    je skipPower
    
    powerLoop:
        mul bl
    loop powerLoop
    
    skipPower:
    
    mov bl,al
    pop cx
    ret
    
power endp

convertToString proc
    
    lea di,input
    
    div bl
    add ah,'0'
    mov di[2],ah
    mov ah,0
    
    div bl
    add ah,'0'
    add al,'0'
    mov di[1],ah
    mov di[0],al
    ret
    
convertToString endp

findMax proc
    push cx
    
    lea si,numberArray
    mov bx,0h
    
    findLoop:
        lodsb
        cmp al,bl
        jl nonMax
        mov bl,al
        nonMax:
    loop findLoop
    
    pop cx
    ret
    
findMax endp

divide proc
    push cx
    
    lea si,numberArray
    mov di,si
    mov ax,0h
    
    cmp bl,0
    je zeroDiv
    
    divisionLoop:
        lodsb
        div bl
        mov ah,0h
        stosb
    loop divisionLoop
    
    zeroDiv:
    
    pop cx
    ret
    
divide endp

clearInput proc
    push ax
    push cx
    push di
    
    lea di,input
    mov cl,3h
    mov ax,'$'
    rep stosb
    
    pop di
    pop cx
    pop ax
    ret 
    
clearInput endp