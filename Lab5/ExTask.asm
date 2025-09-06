.model small
maxWordSize equ 50
fileBufferSize equ 256

org 100h

.data
startMessage db "Program has started",0dh,0ah,'$'
endMessage db 0dh,0ah,"Program has finished the execution, result: $"
newLine db 0dh,0ah,'$'

pathNotFoundMessage db 0dh,0ah,"Path not found$"
fileNotFoundMessage db 0dh,0ah,"File not found$"
accessMessage db 0dh,0ah,"Access to the file denied$"
invalidIdMessage db 0dh,0ah,"Invalid file id$"
wrongAccessMessage db 0dh,0ah,"Wrong access mode$"
tooManyFilesMessage db 0dh,0ah,"Too many opened files$"

filePath db 76 DUP (0)
fileId dw ?

outputPath db "c:\Lab5\output.txt",0
outputId dw ?

foundCount db 0
lineCount db 0
elCount db 0
nelCount db 0

str db 4 DUP ('$') 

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
    mov bx,1h
    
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
        call incrementLineCounts
        
        mov al,'$'
        mov di,si
        stosb
        
        cmp si,offset fileBuffer
        je nextByte
        
        call compareWords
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
        call compareWords
        call incrementLineCounts        
        
closeFile:
    mov ah,3eh
    mov bx,fileId
    int 21h
    
openOutput:    
    mov ah,3ch
    mov cx,10000001b
    lea dx,outputPath
    int 21h
    
    jc outputCreateFail
    
    mov ah,3dh
    mov al,1h
    lea dx,outputPath
    int 21h
    mov outputId,ax
    
    jnc end
    
    outputCreateFail:
    mov ah,41h
    lea dx,outputPath
    int 21h
    jmp openOutput    
    
end:
    mov ah,09h
    lea dx,endMessage
    int 21h
    
    mov cl,foundCount
    call convertToString    
    mov ah,09h
    lea dx,str
    int 21h
    
    mov ah,40h
    mov bx,outputId
    mov cx,3h
    int 21h
    
    mov ah,09h
    lea dx,newLine
    int 21h
    
    mov ah,40h
    mov bx,outputId
    mov cx,2h
    int 21h
    
    mov cl,lineCount
    call convertToString    
    mov ah,09h
    lea dx,str
    int 21h
    
    mov ah,40h
    mov bx,outputId
    mov cx,3h
    int 21h
    
    mov ah,09h
    lea dx,newLine
    int 21h
    
    mov ah,40h
    mov bx,outputId
    mov cx,2h
    int 21h
    
    mov cl,elCount
    call convertToString    
    mov ah,09h
    lea dx,str
    int 21h
    
    mov ah,40h
    mov bx,outputId
    mov cx,3h
    int 21h
    
    mov ah,09h
    lea dx,newLine
    int 21h
    
    mov ah,40h
    mov bx,outputId
    mov cx,2h
    int 21h
    
    mov cl,nelCount
    call convertToString    
    mov ah,09h
    lea dx,str
    int 21h
    
    mov ah,40h
    mov bx,outputId
    mov cx,3h
    int 21h
    
closeOutput:
    mov ah,3eh
    mov bx,outputId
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
    add foundCount,bl
    call incrementLineCounts    
    jmp findNextLine    
    ret
wordFound endp

convertToString proc    
    lea di,str
    mov ax,0
    add al,cl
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

incrementLineCounts proc
    add lineCount,bl
    
    cmp si,offset fileBuffer + 1
    je _emptyLine
    
    add nelCount,bl
    jmp _incEnd
    
    _emptyLine:
    add elCount,bl
    
    _incEnd:
    
    ret
incrementLineCounts endp