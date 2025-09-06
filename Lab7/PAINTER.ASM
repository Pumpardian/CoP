.model large

EXTRN C _imageData:byte
EXTRN C _color:byte

.code
org 100h

start:

Assign macro a, b
    mov ax, [b]
    mov [a], ax    
endm

Negate macro a
    mov ax, [a]
    neg ax
    mov [a], ax    
endm

IncVar macro a
    mov ax, [a]
    inc ax
    mov [a], ax    
endm

DecVar macro a
    mov ax, [a]
    dec ax
    mov [a], ax    
endm

Compare2Variables macro a, b
    mov cx, [a]
    cmp cx, [b]
endm

CompareVariableAndNumber macro a, b
    mov cx, [a]
    cmp cx, b
endm

AddAndAssign macro c, a, b
    mov ax, [a]
    add ax, [b]
    mov [c], ax
endm 

SubAndAssign macro c, a, b
    mov ax, [a]
    sub ax, [b]
    mov [c], ax
endm

Add3NumbersAndAssign macro d, a, b, c
    mov ax, [a]
    add ax, [b]
    add ax, [c]
    mov [d], ax
endm 

Sub3NumbersAndAssign macro d, a, b, c
    mov ax, [a]
    sub ax, [b]
    sub ax, [c]
    mov [d], ax
endm

DrawPixel macro x, y
    
    mov cx, [x]  
    mov dx, [y]  
     
    mov al, _color
    mov ah, 0ch
    int 10h     
endm


DrawCircle macro circleCenterX, circleCenterY, radius
    balance dw 0
    xoff dw 0
    yoff dw 0 
    
    xplusx dw 0
    xminusx dw 0
    yplusy dw 0
    yminusy dw 0
    
    xplusy dw 0
    xminusy dw 0
    yplusx dw 0
    yminusx dw 0
    
    
    Assign yoff, radius
    
    Assign balance, radius
    Negate balance
    
    draw_circle_loop:
     
     AddAndAssign xplusx, circleCenterX, xoff
     SubAndAssign xminusx, circleCenterX, xoff
     AddAndAssign yplusy, circleCenterY, yoff
     SubAndAssign yminusy, circleCenterY, yoff
     
     AddAndAssign xplusy, circleCenterX, yoff
     SubAndAssign xminusy, circleCenterX, yoff
     AddAndAssign yplusx, circleCenterY, xoff
     SubAndAssign yminusx, circleCenterY, xoff
    
    DrawPixel xplusy, yminusx
    
    DrawPixel xplusx, yminusy
     
    DrawPixel xminusx, yminusy
    
    DrawPixel xminusy, yminusx
    
    DrawPixel xminusy, yplusx
    
    DrawPixel xminusx, yplusy
        
    DrawPixel xplusx, yplusy
     
    DrawPixel xplusy, yplusx

    Add3NumbersAndAssign balance, balance, xoff, xoff
    
    CompareVariableAndNumber balance, 0
    jl balance_negative
    ;balance_positive:
    DecVar yoff
    
    Sub3NumbersAndAssign balance, balance, yoff, yoff
    
    balance_negative:
    IncVar xoff
    
    ;         while (xoff <= yoff)
    Compare2Variables xoff, yoff
    jg end_drawing
    jmp draw_circle_loop
    
    
    end_drawing:
    ; pause the screen for dos compatibility:    
endm

DrawRectangle macro x1, y1, x2, y2
    
    currentCoordShift dw 0
    
    Assign currentCoordShift, x1
    
    draw_rect_horizontals:
    
     DrawPixel currentCoordShift,y1
     DrawPixel currentCoordShift,y2
    
     IncVar currentCoordShift
     Compare2Variables currentCoordShift,x2
     jle draw_rect_horizontals
    
    Assign currentCoordShift,y1
    
    draw_rect_verticals:
     
     DrawPixel x1,currentCoordShift
     DrawPixel x2,currentCoordShift
    
     IncVar currentCoordShift
     Compare2Variables currentCoordShift,y2
     jle draw_rect_verticals
    
        
endm

DrawLine macro x1, y1, x2, y2
    
    deltaX dw 0
    deltaY dw 0
    currentX dw 0
    currentY dw 0
    yError dw 0
    dError dw 0
    
    Assign currentX, x1
    Assign currentY, y1
    SubAndAssign deltaX, x2, currentX
    SubAndAssign deltaY, y2, currentY
    Assign dError, deltaY
    IncVar dError
    IncVar deltaX
    
    lineLoop:
     Compare2Variables currentX, x2
     jg draw_line_end
     
     DrawPixel currentX, currentY
     IncVar currentX
     AddAndAssign yError, yError, dError
     Compare2Variables yError, deltaX
     jl lineLoop
     
     IncVar currentY
     SubAndAssign yError, yError, deltaX
     jmp lineLoop
    
    draw_line_end:
endm


public _drawCircle
proc _drawCircle

push bp
mov bp,sp

call getData
       
x dw 0
y dw 0
r dw 0

mov ax,[bp + 8]
mov r,ax
mov ax,[bp + 6]
mov y,ax
mov ax,[bp + 4]
mov x,ax

DrawCircle x, y, r

call setData
pop bp
;lea ax,0a000h:0000h ;REWRITE THIS TO SET DATA ON ALREADY EXISTING POINTER INSTEAD
ret
endp _drawCircle


public _drawRectangle
proc _drawRectangle

push bp
mov bp,sp

call getData

rx1 dw 0
ry1 dw 0
rx2 dw 0
ry2 dw 0

mov ax,[bp + 10]
mov ry2,ax
mov ax,[bp + 8]
mov rx2,ax
mov ax,[bp + 6]
mov ry1,ax
mov ax,[bp + 4]
mov rx1,ax

DrawRectangle rx1, ry1, rx2, ry2

call setData

pop bp
ret
endp _drawRectangle


public _drawLine
proc _drawLine

push bp
mov bp,sp

call getData 

lx1 dw 0
ly1 dw 0
lx2 dw 0
ly2 dw 0

mov ax,[bp + 10]
mov ly2,ax
mov ax,[bp + 8]
mov lx2,ax
mov ax,[bp + 6]
mov ly1,ax
mov ax,[bp + 4]
mov lx1,ax

DrawLine lx1, ly1, lx2, ly2

call setData

pop bp
ret
endp _drawLine


public _displayImage
proc _displayImage
	mov ah, 0
	mov al, 13h
	int 10h
	
	call getData
	
	mov ah,00
	int 16h
	
	mov ah,00
	mov al,03
	int 10h
	
	ret
endp _displayImage


public _iColor
proc _iColor

	_iblue:
	cmp _color,1
	jne _igreen
	mov _color,10
	ret

	_igreen:
	cmp _color,10
	jne _ired
	mov _color,100
	ret
	
	_ired:
	mov _color,1
	ret
	
endp _iColor


public _dColor
proc _dColor
	
	_dred:
	cmp _color,100
	jne _dgreen
	mov _color,10
	ret

	_dgreen:
	cmp _color,10
	jne _dblue
	mov _color,1
	ret
	
	_dblue:
	mov _color,100
	ret
	
endp _dColor


public _loadImage
proc _loadImage

	push ds
	
	inputPath db "C:\test.img",0
	inputId dw ?
	
    mov ah,3dh
    mov al,1h
    lea dx,outputPath
    int 21h
    mov outputId,ax
	
	mov ah,3fh
    mov bx,outputId
    mov cx,320 * 200
	mov dx,0a000h
	mov ds,dx
    lea dx,_imageData
    int 21h
	
	pop ds
	
	call setData
	
	ret
endp _loadImage


public _saveImage
proc _saveImage
	
	push ds
	
	outputPath db "C:\test.img",0
	outputId dw ?
	openOutput:
    mov ah,3ch
    mov cx,10000000b
    lea dx,outputPath
    int 21h
    
    jc outputCreateFail
    
    mov ah,3dh
    mov al,1h
    lea dx,outputPath
    int 21h
    mov outputId,ax
    
    jnc writeData
    
    outputCreateFail:
    mov ah,41h
    lea dx,outputPath
    int 21h
    jmp openOutput
	
	writeData:
	call getData
	
	mov ah,40h
    mov bx,outputId
    mov cx,320 * 200
	mov dx,0a000h
	mov ds,dx
	lea dx,_imageData
    int 21h
	
	pop ds
	ret
endp _saveImage

public _initializeImage
proc _initializeImage

	push es
	push si
	push di
	
	mov dx,0a000h
	mov es,dx
	mov cx,320 * 200
	mov al,0
	initLoop:
		stosb
	loop initLoop
	
	call setData
	
	pop di
	pop si
	pop es
	
	ret
endp _initializeImage

proc getData
	
	push es
	push si
	push di
	
	mov dx,0A000h
	mov es,dx
	
	xor di,di
	lea si,_imageData
	mov cx,320 * 200

	getLoop:
		movsb
	loop getLoop
	
	pop di
	pop si
	pop es
	
	ret
	
endp getData

proc setData
	
	push ds
	push es
	push si
	push di
	
	mov dx,ds
	mov es,dx
	mov dx,0a000h
	mov ds,dx
	
	xor si,si
	lea di,byte ptr _imageData
	mov cx,320 * 200

	setLoop:
		movsb
	loop setLoop
	
	pop di
	pop si
	pop es
	pop ds
	
	ret
endp setData
end start