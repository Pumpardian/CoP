.model small

.code
org 100h

start: 
    mov ah,09h
    lea dx,startMessage
    int 21h

parseCmd:
    mov si,82h
    lea di,iterCountString
	mov cl,es:[80h]
	mov bl,0h
    parseCycle:
        movsb
		inc bl
		mov al,[si]
		cmp al,0h
		je subprog_end
		cmp al,0dh
    loopne parseCycle
    
	mov cl,bl
	lea si,iterCountString
	call stringToNumber
	mov iterCount,al
	
	mov ax,0h
	lea di,currentIterString
	call numberToString
	
	jmp startMessageEnd
	
subprog_end:
	mov ah,09h
	lea dx,iterCountString
	int 21h	
	lea dx,newLine
	int 21h
    lea dx,endMessage
    int 21h	
	lea dx,iterCountString
	int 21h	
	lea dx,newLine
	int 21h
	
	mov ax,4c00h
	int 21h

startMessageEnd:
	mov ah,09h
	lea dx,currentIterString
	int 21h
	
	lea dx,newLine
	int 21h
	
clearMemory:
	mov sp,progLen + 100h + 200h
	
	mov ah,4ah
	stackShift = progLen + 100h + 200h
	mov bx,stackShift shr 4 + 1
	int 21h
	
	jc errors
 
setUpEnv:
	mov ax,cs
	mov word ptr env+4,ax
	mov word ptr env+8,ax
	mov word ptr env+12,ax

calculate:
	mov ax,0h
	mov bx,0h
	mov al,iterCount
	mov bl,1
	add currentIter,bl
	cmp al,currentIter
	je program_end
	
	mov al,currentIter
	lea di,stringForCmd
	call numberToString
 
setCmdArgs:
	lea di,cmdLine + 2
	lea si,stringForCmd
	mov cx,3h
	rep movsb
 
runOtherInstance:
	mov ssSeg,ss
	mov spSeg,sp
	
	mov ax,4b00h
	mov dx,offset programName
	lea bx,env
	int 21h
	
	jc errors
	
	mov ss,cs:ssSeg
	mov sp,cs:spSeg
	
	jmp calculate

program_end:
    mov ah,09h
    lea dx,endMessage
    int 21h
	
	lea dx,currentIterString
	int 21h
	
	mov ax,4c00h
	int 21h

failure:
	mov ah,09h
	lea dx,failureMessage
	int 21h
	
	mov ax,4c00h
	int 21h
	
errors:
	cmp ax,07h
	je mbb
	cmp ax,08h
	je nem
	cmp ax,09h
	je wes
	cmp ax,02h
	je fnf
	cmp ax,05h
	je ad
	cmp ax,0ah
	je we
	cmp ax,0bh
	je wf
	
	fnf:
	lea dx,fileNotFound
	jmp errEnd
	
	ad:
	lea dx,accessDenied
	jmp errEnd
	
	mbb:
	lea dx,memBlocksBroke
	jmp errEnd
	
	nem:
	lea dx,notEnoughMem
	jmp errEnd

	wes:
	lea dx,wrongES
	jmp errEnd
	
	we:
	lea dx,wrongEnv
	jmp errEnd
	
	wf:
	lea dx,wrongFormat
	jmp errEnd
	
	errEnd:
	mov ah,09h
	int 21h
	
	mov ax,4c00h
	int 21h

stringToNumber proc
	push bx
	push cx
	push dx
    
	mov dx,0h
	
    startParse:
        mov ax,0h
        mov bx,0h
        
        parseLoop:
            call power
            lodsb
            sub al,'0'
            
            cmp al,0h
            jl wrongInput
            cmp al,9h
            jg wrongInput
            
			mul bl
			add dx,ax
        loop parseLoop
            
	parseEnd:
		mov ax,dx
		pop dx
		pop cx
		pop bx
        ret
    
    wrongInput:
        mov ah,09h
        lea dx,wrongMessage
        int 21h
        jmp failure
		
	ret
stringToNumber endp

numberToString proc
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
numberToString endp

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

startMessage db "Running instance #$"
endMessage db "Exiting instance #$"
wrongMessage db 0dh,0ah,"Wrong number format$"
failureMessage db 0dh,0ah,"Program encountered fatal error. Closing...$"
newLine db 0dh,0ah,'$'

memBlocksBroke db "Memory blocks have been broken$"
notEnoughMem db "Not enough memory$"
wrongES db "wrong ES adress$"
fileNotFound db "File not found$"
accessDenied db "Access denied$"
wrongEnv db "Wrong enviroment$"
wrongFormat db "Wrong format$"

ssSeg dw 0
spSeg dw 0

iterCount db ?
iterCountString db 4 DUP ('$')
currentIter db 0
currentIterString db 4 DUP ('$')
stringForCmd db 4 DUP ('$')

programName db "C:\LAB6.COM",0

env dw 0
cmd_off dw offset cmdLine, 0
fcb1 dd ?
fcb2 dd ?
envLen = $-env

cmdLine db 125
		db 125 DUP (0)

progLen equ $-start
end start