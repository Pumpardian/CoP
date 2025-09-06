data segment
    message db "Output string message", 0dh,0ah,'$'
ends

stack segment
    dw   128  dup(?)
ends

code segment
start:
    mov ax, data
    mov ds, ax
    mov es, ax
            
    lea dx, message
    mov ah, 9
    int 21h
    
    mov ax, 4c00h 
    int 21h    
ends
end start
