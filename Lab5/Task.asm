.model small
maxWordSize equ 50
fileBufferSize equ 256

org 100h

.data
startMessage db "Program has started",0dh,0ah,'$'
endMessage db 0dh,0ah,"Program has finished the execution, result: $"

pathNotFoundMessage db 0dh,0ah,"Path not found$"
fileNotFoundMessage db 0dh,0ah,"File not found$"
accessMessage db 0dh,0ah,"Access to the file denied$"
invalidIdMessage db 0dh,0ah,"Invalid file id$"
wrongAccessMessage db 0dh,0ah,"Wrong access mode$"
tooManyFilesMessage db 0dh,0ah,"Too many opened files$"

filePath db 76 DUP (0)
fileId dw ?
count db 0
countStr db 4 DUP ('$') 

wordLength db ?
word db maxWordSize + 2 DUP ('$')

fileBuffer db maxWordSize + 1 DUP ('$')

.code
start:
    mov ax,@data
    mov ds,ax
    mov es,ax
    
    mov ah,09h
    lea dx,startMessage
    int 21h
    
cmd:
    mov si,82h
    lea di,filePath
    pathCycle:
        movsb
        cmp [si],' '
    loopne pathCycle
    
    inc si
    lea di,word
    mov bx,0h   
    wordCycle:
        movsb
        inc bx
        cmp [si],0dh
        je paramsEnd
        cmp [si],' '
    loopne wordCycle    
    
    paramsEnd:
        mov wordLength,bl
        
    jmp openFile    

fileOpenErrors:
    mov ah,09h
    
    cmp ax,02h
    je fileNotFound
    
    fileNotFound:
    lea dx,fileNotFoundMessage
    int 21h
    jmp end
    
    pathNotFound:
    lea dx,pathNotFoundMessage
    int 21h
    jmp end
    
    tooManyFiles:
    lea dx,tooManyFilesMessage
    int 21h
    jmp end
    
    accessDenied:
    lea dx,accessMessage
    int 21h
    jmp end
    
    wrongAccess:
    lea dx,wrongAccessMessage
    int 21h
    jmp end

fileReadErrors:
    mov ah,09h
    
    cmp ax,05h
    jne invalidId
    lea dx,accessMessage
    int 21h
    jmp end
    
    invalidId:
    lea dx,invalidIdMessage
    int 21h
    jmp end
    
openFile:
    mov ah,3dh
    mov al,00h
    lea dx,filePath
    int 21h
    jc fileOpenErrors
    mov fileId,ax

read:
    lea si,fileBuffer
    
    nextByte:
        call readIteration
        
        cmp ax,0h
        je fileEnd
        
        cmp [si],' '
        je validCheck
        
        cmp [si],0ah
        je nextLineFound
        
        inc si
        jmp nextByte
    
    nextLineFound:
        mov bx,1h
        mov al,'$'
        mov di,si
        stosb
        
        cmp si,offset fileBuffer
        je nextByte
        
        call compareWords
        add count,bl
        jmp clearBuffer
    
    validCheck:
        cmp si,offset fileBuffer
        jne compare
        
        mov al,'$'
        mov di,si
        stosb
        lea si,fileBuffer
        
        jmp nextByte
    
    compare:
        mov al,'$'
        mov di,si
        stosb
        
        call compareWords
        
    clearBuffer:
        mov cx,maxWordSize
        lea di,fileBuffer
        mov al,'$'
        rep stosb
        
        lea si,fileBuffer
        jmp nextByte
        
    findNextLine:
        call readIteration
        
        cmp ax,0h
        je closeFile
        
        cmp [si],0ah
        je clearBuffer
        
        jmp findNextLine
    
    fileEnd:
        mov bx,1h
        
        call compareWords
        add count,bl
        
closeFile:
    mov ah,3eh
    int 21h
    
end:
    mov ah,09h
    lea dx,endMessage
    int 21h
    
    call convertToString
    
    mov ah,09h
    lea dx,countStr
    int 21h
    
    mov ax,4c00h
    int 21h
    
readIteration proc
    push bx
    push cx
    push dx
    
    mov ah,3fh
    mov bx,fileId
    mov cx,1h
    lea dx,si
    int 21h
    
    jc fileReadErrors
    
    pop dx
    pop cx
    pop bx
    ret
readIteration endp

compareWords proc
    push cx
    push si
    push di
    
    lea si,fileBuffer
    lea di,word
    mov cx,0h
    mov cl,wordLength
    repe cmpsb
    jne _notFound
    cmpsb
    jne _notFound
    call wordFound
    _notFound:
    
    pop di
    pop si
    pop cx
    ret    
compareWords endp

wordFound proc
    mov bx,0h    
    jmp findNextLine    
    ret
wordFound endp

convertToString proc
    
    lea di,countStr
    mov ax,0
    add al,count
    mov bl,10
    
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