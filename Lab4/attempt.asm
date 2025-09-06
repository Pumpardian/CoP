.model small
org 100h
wordSize equ 4
wordsAmount equ 10

.data
newLine db 0dh,0ah,'$'

menuMessage db 0dh,0ah,"Select an option$"
option1 db 0dh,0ah,"1. Re-generate array$"
option2 db 0dh,0ah,"2. Print array$"
option3 db 0dh,0ah,"3. Print most encountarable word$"
option4 db 0dh,0ah,"4. Re-generate specific word (by word number)$"
option5 db 0dh,0ah,"5. Change specific word (by word number) to custom one$"
option6 db 0dh,0ah,"6. Bubble Sort$"
option7 db 0dh,0ah,"7. Selection Sort$"
option8 db 0dh,0ah,"Anything else to exit program$"

wordNumberMessage db 0dh,0ah,"Enter word's number",0dh,0ah,'$'
changeMessage db 0dh,0ah,"Enter new word",0dh,0ah,'$'
numberErrorMessage db 0dh,0ah,"Wrong format (should be 1-120). Retry",0dh,0ah,'$'
wordErrorMessage db 0dh,0ah,"Word should only contain latin lowercase letters. Retry",0dh,0ah,'$'

wordBuffer db wordSize + 1
wordLength db '$'
word db (wordSize + 2) DUP ('$')

numberBuffer db 3
numberLength db '$'
number db 4 DUP ('$')

wordsArray db ((wordSize + 1) * wordsAmount) DUP ('$')

.code
start:
    mov ax, @data
    mov ds, ax
    mov es, ax

random:    
    mov cx,wordsAmount
    lea di,wordsArray
    
    randomWordsLoop:
        call getRandomWord
        inc di        
    loop randomWordsLoop    

menu:
    mov ah,09h
    lea dx,menuMessage
    int 21h
    lea dx,option1
    int 21h
    lea dx,option2
    int 21h
    lea dx,option3
    int 21h
    lea dx,option4
    int 21h
    lea dx,option5
    int 21h
    lea dx,option6
    int 21h
    lea dx,option7
    int 21h
    lea dx,option8
    int 21h
    
    mov ah,08h
    int 21h
    
    cmp al,'1'
    je random
    cmp al,'2'
    je printArray
    cmp al,'3'
    je printMostEncountarableWord
    cmp al,'4'
    je regenWord
    cmp al,'5'
    je changeWord
    cmp al,'6'
    je bSort
    cmp al,'7'
    je sSort
    
    jmp end
    
printArray:
    mov cx,wordsAmount
    lea dx,wordsArray
    mov ah,09h
    
    printWordLoop:
        int 21h
        add dx,wordSize + 1
        push dx
        lea dx,newLine
        int 21h
        pop dx
    loop printWordLoop
    
    jmp menu    

printMostEncountarableWord:      
    lea si,wordsArray
    mov cx,wordsAmount
    mov bx,0h
    
    push si
    arrayFindLoopOuter:
        mov di,si
        mov ax,0h
        
        push cx
        push si
        lea si,wordsArray
        arrayFindLoopInner:
            call compareStrings
            jne notFound
            inc ax
            
            notFound:
            
            add si,wordSize + 1 
        loop arrayFindLoopInner
        
        cmp ax,bx
        je notMoreOften
        mov bx,ax
        mov dx,di
        
        notMoreOften:
        
        pop si
        pop cx
        
        add si,wordSize + 1
    loop arrayFindLoopOuter
    
    mov ah,09h
    int 21h
    
    jmp menu

regenWord:
    call getExactWord 
    call getRandomWord
        
    jmp menu
    
changeWord:
    call getExactWord
    
    mov ah,09h
    lea dx,changeMessage
    int 21h
    
    changeStart:
        mov ah,0ah
        lea dx,wordBuffer
        int 21h
        
        lea si,word
        mov cx,wordSize
        
        changeLoop:
            lodsb
            cmp al,61h
            jl changeError
            cmp al,7ah
            jg changeError        
        loop changeLoop:
        
        jmp changeEnd
        
        changeError:
            mov ah,09h
            lea dx,wordErrorMessage
            int 21h
            
        jmp changeStart
    
    changeEnd:
        
    lea si,word
    mov cx,wordSize
    rep movsb
    
    call clearWord
    
    jmp menu

bSort:
    call bubbleSort
    
    jmp menu
    
sSort:
    call selectionSort
    
    jmp menu
        
end:
    mov ax, 4c00h 
    int 21h

getExactWord proc
    mov ah,09h
    lea dx,wordNumberMessage
    int 21h

    call parse
    lea di,wordsArray
    mov cx,0h
    mov cl,al
    dec cx
    cmp cx,0h
    je skipExactLoop
    
    exactWordLoop:
        add di,wordSize + 1         
    loop exactWordLoop
    
    skipExactLoop:
    ret
getExactWord endp

parse proc
    push cx
    
    startParse:
        mov ah,0ah
        lea dx,numberBuffer
        int 21h
        
        mov ax,0h
        mov bx,0h
        mov cl,numberLength
        lea si,number
        
        parseLoop:
            call power
            lodsb
            sub al,'0'
            
            cmp al,0h
            jl wrongInput
            cmp al,9h
            jg wrongInput
           
        loop parseLoop
           
        call clearNumber
        pop cx
        ret
    
    wrongInput:
        mov ah,09h
        lea dx,numberErrorMessage
        int 21h
        
        call clearNumber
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

clearNumber proc
    push ax
        
    lea di,number
    mov cx,3h
    mov ax,'$'
    rep stosb
    
    pop ax
    ret     
clearNumber endp

clearWord proc    
    lea di,word
    mov cx,wordSize
    mov ax,'$'
    rep stosb
    ret     
clearWord endp

getRandomWord proc
     push cx
     
     mov cx,wordSize
     
     randomWordLoop:
         push cx
         
         randomStart:
             mov ah,2ch
             int 21h
             
             mov al,dl
             add al,22             
             mov bh,7ah
             cmp al,bh
             ja randomStart             
             mov bh,61h
             cmp al,bh
             jb randomStart
         
         
         stosb
         pop cx    
     loop randomWordLoop
     
     pop cx
     ret     
getRandomWord endp

bubbleSort proc
    mov cx,wordsAmount
    dec cx
    
    bubbleSortOuter:
        push cx
        
        lea si,wordsArray
        mov di,si
        
            bubbleSortInner:
                add di,wordSize + 1
                
                call compareStrings
                jle notGreater
                call swapElements
                
                notGreater:
                
                add si,wordSize + 1
            loop bubbleSortInner
           
        pop cx
    loop bubbleSortOuter
    
bubbleSort endp

selectionSort proc
    mov cx,wordsAmount
    lea si,wordsArray
    
    selectionSortWordIteration:
        push si
        mov di,si
        
        push cx
        findMin:
            call compareStrings
            jle nonMin
            mov si,di
            
            nonMin:
            add di,wordSize + 1
        loop findMin
        pop cx
        
        pop di
        push di    
        call swapElements
        pop si
        add si,wordSize + 1
    loop selectionSortWordIteration
    ret    
selectionSort endp

swapElements proc
    push cx
    push si
    push di
    
    cmp si,di
    je sameElement
    
    lea di,word
    
    mov cx,wordSize
    rep movsb
    
    pop si
    pop di
    push di
    push si
    
    mov cx,wordSize
    rep movsb
    
    lea si,word
    pop di
    push di
    
    mov cx,wordSize
    rep movsb
    
    sameElement:
    pop di
    pop si
    pop cx
    ret
swapElements endp

compareStrings proc
    push cx
    push si
    push di
    
    mov cx,wordSize
    repe cmpsb
    
    pop di
    pop si
    pop cx
    ret   
compareStrings endp