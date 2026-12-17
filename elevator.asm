org 100h

mov bh, '1'              ; BH = Current floor (starts at floor 1)

idle_loop:
; Print prompt with current floor status
mov dx, offset msg_prompt
mov ah, 9
int 21h

mov dl, bh               ; Print current floor number
mov ah, 2
int 21h

mov dx, offset msg_input
mov ah, 9
int 21h

; Get user input
mov ah, 1
int 21h
mov bl, al               ; BL = Target floor

; Validate input
cmp bl, 'q'
je exit_prog
cmp bl, '1'
jb idle_loop
cmp bl, '4'
ja idle_loop

move_loop:
cmp bh, bl
je arrived_state

jl step_up

; Move DOWN
mov dx, offset msg_down
mov ah, 9
int 21h
dec bh
jmp print_step

step_up:
; Move UP
mov dx, offset msg_up
mov ah, 9
int 21h
inc bh

print_step:
mov dl, bh               ; Output reached floor number
mov ah, 2
int 21h

; --- EXACT 400 ITERATION DELAY ---
mov cx,400              ; CX = 400 iterations (01F4h)
delay_400:
loop delay_400           ; Decrements CX until 0 (400 times max)
; ---------------------------------

jmp move_loop

arrived_state:
mov dx, offset msg_arrive
mov ah, 9
int 21h
jmp idle_loop

exit_prog:
ret

; String Definitions
msg_prompt db 13, 10, 13, 10, '[ELEVATOR - Floor ', '$'
msg_input  db '] Select (1-4, q to quit): ', '$'
msg_up     db 13, 10, '  ^ Moving UP... reached floor ', '$'
msg_down   db 13, 10, '  v Moving DOWN... reached floor ', '$'
msg_arrive db 13, 10, '  * ARRIVED! Doors opening *', '$'

