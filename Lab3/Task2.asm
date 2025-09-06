.model small
org 100h
bufferSize equ 200

.data           
startMessage db "ENTER A STRING",0dh,0ah,'$'
wordMessage db 0dh,0ah,"ENTER A WORD",0dh,0ah,'$'
spaceMessage db 0dh,0ah,"WORD MUSTN'T CONTAIN SPACES. TRY AGAIN",'$'
newLine db 0dh,0ah

stringS db bufferSize
stringLength db '$'
string db bufferSize + 2 DUP ('$')

wordS db bufferSize
wordLength db '$'
word db bufferSize + 2 DUP ('$')

difference dw 0

.code
start:
    mov ax, @data
    mov ds, ax
    mov es, ax

inputString:
    mov ah,09h
    mov dx,offset startMessage
    int 21h
    mov ah,0ah
    mov dx,offset stringS
    int 21h
    
inputWord:
    mov ah,09h
    mov dx,offset wordMessage
    int 21h
    mov ah,0ah
    mov dx,offset wordS
    int 21h
    
wordCheck:
    mov di,offset word
    mov ax,' ' 
    mov cx,0h
    mov cl,wordLength
    repne scasb
    jne correction
    
spaceDetected:
    mov ah,09h
    mov dx,offset spaceMessage
    int 21h
    jmp inputWord

correction:
    mov bx,0h
    mov di,offset string
    mov bl,[di - 1]
    mov [di + bx],'$'
    mov di,offset word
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
            cmp bx,cx
            jge output
            jmp findNextSpace        
        findNonSpace:
            inc bx
            cmp string[bx],' '
            je findNonSpace
            cmp bx,cx
            jge output
        call compareWordWithGiven
        jmp findNextWord     
        
output:
    mov ah,09h
    mov dx,offset newLine
    int 21h
    mov dx,offset string
    int 21h
    mov ax, 4c00h 
    int 21h

compareWordWithGiven proc
    push cx
    push bx
    
    mov si,offset string
    add si,bx
    mov bx,si
    mov di,offset word
    mov cx,0
    mov cl,wordLength
    repe cmpsb
    jne _NE
    call checkWordEnd
    pop bx
    pop cx
    call deleteWordBefore
    ret
    
    _NE:
    pop bx
    pop cx
    ret
compareWordWithGiven endp

deleteWordBefore proc
    push cx
      
    mov si,offset string
    add si,dx
    mov di,offset string
    add di,ax        
    pop cx
    push cx
    repe movsb
    
    mov difference,dx
    sub difference,ax
    sub bx,difference    
    pop cx
    sub cx,difference
    ret
deleteWordBefore endp

checkWordEnd proc
    cmp [si],' '
    je _RET
    cmp [si],'$'
    jne _NE:
    
    _RET:
    ret
checkWordEnd endp