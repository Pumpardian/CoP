.model small
org 100h
bufferSize equ 200

.data
newLine db 0dh,0ah,'$'           
startMessage db "ENTER A STRING",0dh,0ah,'$'

stringS db bufferSize
stringLength db '$'
string db bufferSize + 2 DUP ('$')

tempString db bufferSize + 2 DUP ('$')
wordSize dw 0

.code
start:
    mov ax, @data
    mov ds, ax
    mov es, ax

inputString:
    mov ah,09h
    lea dx,startMessage
    int 21h
    mov ah,0ah
    lea dx,stringS
    int 21h
    
correction:
    mov bx,0h
    lea di,string
    mov bl,[di - 1]
    mov [di + bx],'$'

findWords:
    mov ax,0h
    mov bx,0h
    mov cx,0h
    mov dx,0h
    mov cl,stringLength
    
    findNextWord:
    
        mov ax, bx
        
        findNextSpace:
            inc bx
            cmp string[bx],' '
            mov dx,bx
            je findNonSpace
            cmp bl,stringLength
            je stringEnd
            jg output
            jmp findNextSpace
                    
        findNonSpace:
            inc bx
            cmp string[bx],' '
            je findNonSpace
            cmp bl,stringLength
            jge output
        stringEnd:
            
        mov wordSize,dx
        sub wordSize,ax
        call writeToTemp
        call findInString
        call clearTemp
        jmp findNextWord     
        
output:
    mov ax, 4c00h 
    int 21h

findInString proc
    push ax
    push bx
    push cx
    push dx
    
    mov ax,0h
    mov bx,0h
    mov cx,0h
    mov dx,0h

    _findNextWord:
    
    mov ax, bx
    
    _findNextSpace:
        inc bx
        cmp string[bx],' '
        mov dx,bx
        je _findNonSpace
        cmp bl,stringLength
        je _stringEnd
        jg _END
        jmp _findNextSpace
                
    _findNonSpace:
        inc bx
        cmp string[bx],' '
        je _findNonSpace
        cmp bl,stringLength
        jge _END
    _stringEnd:
        
    call compareWordWithGiven
    jmp _findNextWord
    
    _END:
    call printWordResult
    
    pop dx
    pop cx
    pop bx
    pop ax
    ret
findInString endp

clearTemp proc
    push di
    push cx
    push ax
    
    mov ax,'$'
    mov cx,wordSize
    add cx,2h
    lea di,tempString
    rep stosb
    
    pop ax
    pop cx
    pop di
    ret
clearTemp endp

writeToTemp proc
    push cx
    
    lea si,string
    add si,ax
    lea di,tempString
    mov cx,wordSize
    rep movsb
    
    pop cx
    ret
writeToTemp endp

compareWordWithGiven proc
    push cx
    push bx
    
    lea si,string
    add si,ax
    mov bx,si
    lea di,tempString
    mov cx,wordSize
    repe cmpsb
    jne _NE
    call checkWordEnd
    pop bx
    pop cx
    inc cx 
    ret
    
    _NE:
    pop bx
    pop cx
    ret
compareWordWithGiven endp

checkWordEnd proc
    cmp [si],' '
    je _RET
    cmp [si],'$'
    jne _NE:
    
    _RET:
    ret
checkWordEnd endp

printWordResult proc
    push ax
    push dx
    
    mov ah,09h
    lea dx,newLine
    int 21h
    lea dx,tempString
    call appendNumber
    int 21h
    
    pop dx
    pop ax
    ret                
printWordResult endp

appendNumber proc
    push ax
    push cx
    
    lea di,tempString
    mov cx,wordSize
    mov ax,'$' 
    repne scasb
    mov cx,2h
    mov ax,' '
    stosb
    pop ax
    push ax
    add ax,30h
    stosb
    
    pop cx
    pop ax
    ret
appendNumber endp