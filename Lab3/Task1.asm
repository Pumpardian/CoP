.model small
org 100h

.data
message db "Output message string", 0Dh,0Ah,'$'
sound db 07

.code
mov ah,9
mov dx,offset message
int 21h

mov ah,2
mov dl,sound
int 21h

mov ax, 4c00h 
int 21h