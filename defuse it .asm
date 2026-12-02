.model small
.stack 100h

.data
g_level     dw 1
g_score     dw 0
g_points    dw 0
g_correct   db 0
g_sel       db 0
g_result    db 0
g_limit     dw 15
g_deadline  dw 273
g_start     dw 0
g_lastsec   dw 0FFFFh
g_pstart    dw 0
g_seed      dw 1234h
g_tattr     db 0Fh
g_msel      db 0
g_div       db 0

tmp_attr    db 0
tmp_row     db 0
tmp_col     db 0
tmp_flag    db 0
tmp_cnt     db 0
tmp_t       dw 0
numbuf      db 6 dup(0)

limit_tab   dw 30,25,20,15,12
wire_attr   db 0Ch,09h,0Ah,0Eh
wire_row    db 17,17,18,18
wire_col    db 30,44,30,44
wire_names  db 'RED   ',0,0
            db 'BLUE  ',0,0
            db 'GREEN ',0,0
            db 'YELLOW',0,0
menu_items  db ' 1. START GAME ',0
            db ' 2. HOW TO PLAY',0
            db ' 3. EXIT       ',0

s_title     db 'DEFUSE IT',0
s_mtitle    db '*  D E F U S E   I T  *',0
s_msub      db 'A BOMB DISPOSAL CHALLENGE',0
s_mfoot     db 'ARROWS: MOVE   ENTER: SELECT   ESC: QUIT',0
s_level     db 'LEVEL: ',0
s_score     db 'SCORE: ',0
s_time      db 'TIME LEFT: ',0
s_active    db '[ BOMB ACTIVATED ]',0
s_select    db 'Select the correct wire!',0
s_f1        db '1: RED',0
s_f2        db '2: BLUE',0
s_f3        db '3: GREEN',0
s_f4        db '4: YELLOW',0
s_f5        db 'ARROWS: MOVE',0
s_f6        db 'ENTER:CUT ESC:PAUSE',0
s_defused   db '[ BOMB DEFUSED! ]',0
s_points    db 'POINTS: +',0
s_ready     db 'GET READY FOR LEVEL ',0
s_over      db 'G A M E   O V E R',0
s_wrong     db 'YOU CUT THE WRONG WIRE!',0
s_timeup    db 'TIME IS UP! THE BOMB EXPLODED!',0
s_correct   db 'CORRECT WIRE WAS: ',0
s_final     db 'FINAL SCORE: ',0
s_reached   db 'LEVEL REACHED: ',0
s_goprompt  db 'ENTER: PLAY AGAIN    ESC: MAIN MENU',0
s_pb1       db '+----------------------+',0
s_pb2       db '|        PAUSED        |',0
s_pb3       db '| ESC/ENTER : RESUME   |',0
s_pq1       db '| M : MAIN MENU        |',0
s_pq2       db '|  QUIT TO MENU? (Y/N) |',0
s_htitle    db 'H O W   T O   P L A Y',0
s_hfoot     db 'Press ESC to return to the main menu',0
s_bye       db 'THANKS FOR PLAYING DEFUSE IT!',0
s_bye2      db 'STAY SAFE, SPECIALIST.',0
s_b1        db '\|/',0
s_b2        db '|',0
s_b3        db '.-----.',0
s_b4        db '(  TNT  )',0
s_b5        db "'-----'",0
s_tnt       db 'TNT',0
s_ex1       db '  .   \   |   /   .  ',0
s_ex2       db "   '.  \  |  /  .'   ",0
s_ex3       db '  ==== B O O M ====  ',0
s_ex4       db "   .'  /  |  \  '.   ",0

help_text   db 0Eh,'MISSION',0
            db 07h,'You are a bomb disposal specialist. Each bomb has four wires:',0
            db 07h,' ',0
            db 07h,'Exactly ONE wire is safe to cut. Cut it before the timer hits zero!',0
            db 07h,'A wrong wire or a timeout means EXPLOSION and GAME OVER.',0
            db 07h,'The right wire defuses the bomb: you score points and advance.',0
            db 07h,' ',0
            db 0Eh,'DIFFICULTY',0
            db 07h,'Levels 1-5 give you 30, 25, 20, 15 and 12 seconds.',0
            db 07h,'After level 5: ENDLESS MODE with shorter timers (never below 5 s).',0
            db 07h,'Score per bomb = 100 + 10 x level + 10 x seconds left.',0
            db 07h,' ',0
            db 0Eh,'CONTROLS',0
            db 0Bh,'1 2 3 4        Cut the RED / BLUE / GREEN / YELLOW wire',0
            db 0Bh,'ARROW KEYS     Move the wire selector',0
            db 0Bh,'ENTER          Cut the selected wire',0
            db 0Bh,'ESC            Pause (resume, or quit to the main menu)',0
            db 07h,' ',0

.code

MAIN PROC
    mov ax,@data
    mov ds,ax
    mov ax,0003h
    int 10h
    mov ah,01h
    mov cx,2000h
    int 10h
    mov ah,00h
    int 1Ah
    mov g_seed,dx
MAIN_MENU:
    call SHOW_MENU
    cmp al,0
    je MAIN_START
    cmp al,1
    je MAIN_HELP
    call EXIT_GAME
MAIN_START:
    call PLAY_GAME
    jmp MAIN_MENU
MAIN_HELP:
    call SHOW_INSTRUCTIONS
    jmp MAIN_MENU
MAIN ENDP

INIT_GAME PROC
    mov g_level,1
    mov g_score,0
    mov g_points,0
    mov g_sel,0
    mov g_result,0
    mov g_lastsec,0FFFFh
    ret
INIT_GAME ENDP

PLAY_GAME PROC
    call INIT_GAME
    call CLEAR_SCREEN
PLAY_ROUND:
    call START_ROUND
PLAY_LOOP:
    call READ_INPUT
    cmp g_result,0
    jne PLAY_END
    call UPDATE_TIMER
    cmp g_result,0
    jne PLAY_END
    jmp PLAY_LOOP
PLAY_END:
    cmp g_result,1
    je PLAY_WIN
    cmp g_result,4
    je PLAY_EXIT
    call DRAW_GAME_OVER
    cmp al,1
    jne PLAY_EXIT
    call INIT_GAME
    jmp PLAY_ROUND
PLAY_WIN:
    call UPDATE_SCORE
    cmp g_level,99
    jae PLAY_NOINC
    inc g_level
PLAY_NOINC:
    call DRAW_SUCCESS
    jmp PLAY_ROUND
PLAY_EXIT:
    ret
PLAY_GAME ENDP

START_ROUND PROC
    push ax
    push bx
    push cx
    push dx
    call GENERATE_RANDOM
    mov g_correct,al
    mov g_sel,0
    mov g_result,0
    mov g_lastsec,0FFFFh
    call GET_LIMIT
    mov g_limit,ax
    mov bx,182
    mul bx
    mov bx,10
    div bx
    mov g_deadline,ax
    call DRAW_GAME_SCREEN
    call FLUSH_KEYS
    mov ah,00h
    int 1Ah
    mov g_start,dx
    pop dx
    pop cx
    pop bx
    pop ax
    ret
START_ROUND ENDP

GET_LIMIT PROC
    push bx
    mov ax,g_level
    cmp ax,1
    jae GL_A
    mov ax,1
GL_A:
    cmp ax,5
    ja GL_END
    dec ax
    shl ax,1
    mov bx,offset limit_tab
    add bx,ax
    mov ax,[bx]
    jmp GL_DONE
GL_END:
    cmp ax,11
    jb GL_SUB
    mov ax,5
    jmp GL_DONE
GL_SUB:
    mov bx,16
    sub bx,ax
    mov ax,bx
GL_DONE:
    pop bx
    ret
GET_LIMIT ENDP

GENERATE_RANDOM PROC
    push bx
    push cx
    push dx
    mov ah,00h
    int 1Ah
    mov ax,g_seed
    xor ax,dx
    mov bx,25173
    mul bx
    add ax,13849
    mov g_seed,ax
    mov al,ah
    and al,3
    xor ah,ah
    pop dx
    pop cx
    pop bx
    ret
GENERATE_RANDOM ENDP

READ_INPUT PROC
    push ax
    mov ah,01h
    int 16h
    jz RI_NONE
    mov ah,00h
    int 16h
    cmp al,0
    je RI_EXT
    cmp al,0E0h
    je RI_EXT
    cmp al,27
    je RI_ESC
    cmp al,0Dh
    je RI_ENTER
    cmp al,'1'
    jb RI_NONE
    cmp al,'4'
    ja RI_NONE
    sub al,'1'
    call CHECK_ANSWER
    jmp RI_NONE
RI_ENTER:
    mov al,g_sel
    call CHECK_ANSWER
    jmp RI_NONE
RI_ESC:
    call PAUSE_GAME
    jmp RI_NONE
RI_EXT:
    cmp ah,4Bh
    je RI_LEFT
    cmp ah,4Dh
    je RI_RIGHT
    cmp ah,48h
    je RI_UP
    cmp ah,50h
    je RI_DOWN
    jmp RI_NONE
RI_LEFT:
    mov al,g_sel
    and al,2
    jmp RI_MOVE
RI_RIGHT:
    mov al,g_sel
    or al,1
    jmp RI_MOVE
RI_UP:
    mov al,g_sel
    and al,1
    jmp RI_MOVE
RI_DOWN:
    mov al,g_sel
    or al,2
RI_MOVE:
    call MOVE_SEL
RI_NONE:
    pop ax
    ret
READ_INPUT ENDP

MOVE_SEL PROC
    push ax
    push bx
    and al,3
    cmp al,g_sel
    je MS_DONE
    push ax
    mov al,g_sel
    mov bl,0
    call DRAW_WIRE
    pop ax
    mov g_sel,al
    mov bl,1
    call DRAW_WIRE
MS_DONE:
    pop bx
    pop ax
    ret
MOVE_SEL ENDP

CHECK_ANSWER PROC
    push ax
    and al,3
    cmp al,g_correct
    jne CA_WRONG
    mov g_result,1
    jmp CA_DONE
CA_WRONG:
    mov g_result,2
CA_DONE:
    pop ax
    ret
CHECK_ANSWER ENDP

UPDATE_TIMER PROC
    inc g_div
    test g_div,7
    jz UT_GO
    ret
UT_GO:
    push ax
    push bx
    push cx
    push dx
    mov ah,00h
    int 1Ah
    mov ax,dx
    sub ax,g_start
    cmp ax,8000h
    jb UT_OK
    mov g_start,dx
    xor ax,ax
UT_OK:
    cmp ax,g_deadline
    jb UT_RUN
    mov g_result,3
    jmp UT_DONE
UT_RUN:
    mov bx,g_deadline
    sub bx,ax
    mov ax,bx
    mov cx,10
    mul cx
    add ax,181
    xor dx,dx
    mov cx,182
    div cx
    cmp ax,g_lastsec
    je UT_DONE
    mov g_lastsec,ax
    mov bl,0Fh
    cmp ax,10
    ja UT_COL
    mov bl,0Eh
    cmp ax,5
    ja UT_COL
    mov bl,0Ch
UT_COL:
    mov g_tattr,bl
    mov cx,2
    mov dh,7
    mov dl,45
    call PRINT_DEC
UT_DONE:
    pop dx
    pop cx
    pop bx
    pop ax
    ret
UPDATE_TIMER ENDP

UPDATE_SCORE PROC
    push ax
    push bx
    push cx
    push dx
    mov ax,g_lastsec
    cmp ax,99
    jbe US_SECS
    xor ax,ax
US_SECS:
    mov bx,10
    mul bx
    add ax,100
    mov cx,ax
    mov ax,g_level
    mov bx,10
    mul bx
    add ax,cx
    mov g_points,ax
    add ax,g_score
    jnc US_STORE
    mov ax,0FFFFh
US_STORE:
    mov g_score,ax
    pop dx
    pop cx
    pop bx
    pop ax
    ret
UPDATE_SCORE ENDP

PAUSE_GAME PROC
    push ax
    push bx
    push cx
    push dx
    push si
    mov ah,00h
    int 1Ah
    mov g_pstart,dx
    call DRAW_PAUSE_BOX
    call FLUSH_KEYS
PAU_WAIT:
    mov ah,01h
    int 16h
    jz PAU_WAIT
    mov ah,00h
    int 16h
    cmp al,27
    je PAU_RESUME
    cmp al,0Dh
    je PAU_RESUME
    cmp al,'p'
    je PAU_RESUME
    cmp al,'P'
    je PAU_RESUME
    cmp al,'m'
    je PAU_CONFIRM
    cmp al,'M'
    je PAU_CONFIRM
    jmp PAU_WAIT
PAU_CONFIRM:
    mov dh,14
    mov bl,1Eh
    mov si,offset s_pq2
    call PRINT_CENTER
PAU_CWAIT:
    mov ah,01h
    int 16h
    jz PAU_CWAIT
    mov ah,00h
    int 16h
    cmp al,'y'
    je PAU_QUIT
    cmp al,'Y'
    je PAU_QUIT
    cmp al,'n'
    je PAU_BACK
    cmp al,'N'
    je PAU_BACK
    cmp al,27
    je PAU_BACK
    jmp PAU_CWAIT
PAU_BACK:
    mov dh,14
    mov bl,1Fh
    mov si,offset s_pq1
    call PRINT_CENTER
    jmp PAU_WAIT
PAU_QUIT:
    mov g_result,4
    jmp PAU_EXIT
PAU_RESUME:
    mov ah,00h
    int 1Ah
    mov ax,dx
    sub ax,g_pstart
    add g_start,ax
    mov g_lastsec,0FFFFh
    call DRAW_GAME_SCREEN
    call FLUSH_KEYS
PAU_EXIT:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
PAUSE_GAME ENDP

DRAW_PAUSE_BOX PROC
    push bx
    push dx
    push si
    mov bl,1Fh
    mov dh,11
    mov si,offset s_pb1
    call PRINT_CENTER
    inc dh
    mov si,offset s_pb2
    call PRINT_CENTER
    inc dh
    mov si,offset s_pb3
    call PRINT_CENTER
    inc dh
    mov si,offset s_pq1
    call PRINT_CENTER
    inc dh
    mov si,offset s_pb1
    call PRINT_CENTER
    pop si
    pop dx
    pop bx
    ret
DRAW_PAUSE_BOX ENDP

DRAW_FRAME PROC
    push bx
    push dx
    push si
    call CLEAR_SCREEN
    mov dh,2
    mov bl,0Eh
    mov si,offset s_title
    call PRINT_CENTER
    pop si
    pop dx
    pop bx
    ret
DRAW_FRAME ENDP

DRAW_GAME_SCREEN PROC
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    call DRAW_FRAME
    mov dh,5
    mov dl,23
    mov bl,07h
    mov si,offset s_level
    call PRINT_AT
    mov dl,43
    mov si,offset s_score
    call PRINT_AT
    mov ax,g_level
    mov cx,2
    mov dl,30
    mov bl,0Fh
    call PRINT_DEC
    mov ax,g_score
    mov cx,5
    mov dl,50
    call PRINT_DEC
    mov dh,7
    mov dl,34
    mov bl,07h
    mov si,offset s_time
    call PRINT_AT
    mov dh,9
    call DRAW_BOMB
    mov dh,15
    mov bl,0Ch
    mov si,offset s_active
    call PRINT_CENTER
    mov di,0
DGS_WIRE:
    mov ax,di
    mov bl,0
    cmp al,g_sel
    jne DGS_DW
    mov bl,1
DGS_DW:
    call DRAW_WIRE
    inc di
    cmp di,4
    jb DGS_WIRE
    mov dh,20
    mov bl,0Fh
    mov si,offset s_select
    call PRINT_CENTER
    mov dh,22
    mov dl,21
    mov bl,0Ch
    mov si,offset s_f1
    call PRINT_AT
    mov dl,28
    mov bl,09h
    mov si,offset s_f2
    call PRINT_AT
    mov dl,40
    mov bl,07h
    mov si,offset s_f5
    call PRINT_AT
    mov dh,23
    mov dl,21
    mov bl,0Ah
    mov si,offset s_f3
    call PRINT_AT
    mov dl,30
    mov bl,0Eh
    mov si,offset s_f4
    call PRINT_AT
    mov dl,40
    mov bl,07h
    mov si,offset s_f6
    call PRINT_AT
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
DRAW_GAME_SCREEN

DRAW_BOMB PROC
    push ax
    push bx
    push dx
    push si
    mov bl,0Eh
    mov si,offset s_b1
    call PRINT_CENTER
    inc dh
    mov bl,07h
    mov si,offset s_b2
    call PRINT_CENTER
    inc dh
    mov bl,0Fh
    mov si,offset s_b3
    call PRINT_CENTER
    inc dh
    mov si,offset s_b4
    call PRINT_CENTER
    mov dl,38
    mov bl,0Ch
    mov si,offset s_tnt
    call PRINT_AT
    inc dh
    mov bl,0Fh
    mov si,offset s_b5
    call PRINT_CENTER
    pop si
    pop dx
    pop bx
    pop ax
    ret
DRAW_BOMB ENDP

DRAW_WIRE PROC
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov tmp_flag,bl
    and al,3
    xor ah,ah
    mov di,ax
    mov bx,offset wire_row
    add bx,di
    mov dh,[bx]
    mov bx,offset wire_col
    add bx,di
    mov dl,[bx]
    mov bx,offset wire_attr
    add bx,di
    mov al,[bx]
    mov tmp_attr,al
    mov ax,di
    mov cl,3
    shl ax,cl
    add ax,offset wire_names
    mov si,ax
    push dx
    dec dl
    mov al,' '
    cmp tmp_flag,0
    je DWR_L
    mov al,'['
DWR_L:
    mov bl,0Fh
    mov cx,1
    call FILL_AT
    pop dx
    mov bl,tmp_attr
    call PRINT_AT
    add dl,6
    mov al,' '
    cmp tmp_flag,0
    je DWR_R
    mov al,']'
DWR_R:
    mov bl,0Fh
    mov cx,1
    call FILL_AT
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
DRAW_WIRE ENDP

DRAW_SUCCESS PROC
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov dh,9
    mov dl,21
    mov al,' '
    mov bl,07h
    mov cx,38
    mov di,12
    call FILL_ROWS
    mov dh,12
    mov bl,0Ah
    mov si,offset s_defused
    call PRINT_CENTER
    mov dh,14
    mov dl,31
    mov bl,0Ah
    mov si,offset s_points
    call PRINT_AT
    mov ax,g_points
    mov cx,4
    mov dl,40
    mov bl,0Fh
    call PRINT_DEC
    mov dh,16
    mov dl,28
    mov bl,0Bh
    mov si,offset s_ready
    call PRINT_AT
    mov ax,g_level
    mov cx,2
    mov dl,48
    mov bl,0Fh
    call PRINT_DEC
    mov cx,5
    call DELAY_TICKS
    call FLUSH_KEYS
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
DRAW_SUCCESS ENDP

DRAW_GAME_OVER PROC
    push bx
    push cx
    push dx
    push si
    push di
    call CLEAR_SCREEN
    mov dh,3
    mov bl,0Eh
    mov si,offset s_ex1
    call PRINT_CENTER
    inc dh
    mov si,offset s_ex2
    call PRINT_CENTER
    inc dh
    mov bl,0Ch
    mov si,offset s_ex3
    call PRINT_CENTER
    inc dh
    mov bl,0Eh
    mov si,offset s_ex4
    call PRINT_CENTER
    inc dh
    mov si,offset s_ex1
    call PRINT_CENTER
    mov dh,9
    mov bl,0Ch
    mov si,offset s_over
    call PRINT_CENTER
    mov dh,11
    mov bl,0Fh
    mov si,offset s_wrong
    cmp g_result,3
    jne DGO_REASON
    mov si,offset s_timeup
DGO_REASON:
    call PRINT_CENTER
    mov dh,12
    mov dl,28
    mov bl,07h
    mov si,offset s_correct
    call PRINT_AT
    mov al,g_correct
    and al,3
    xor ah,ah
    mov di,ax
    mov cl,3
    shl ax,cl
    add ax,offset wire_names
    mov si,ax
    mov bx,offset wire_attr
    add bx,di
    mov bl,[bx]
    mov dl,46
    call PRINT_AT
    mov dh,14
    mov dl,31
    mov bl,0Bh
    mov si,offset s_final
    call PRINT_AT
    mov ax,g_score
    mov cx,5
    mov dl,44
    mov bl,0Fh
    call PRINT_DEC
    mov dh,15
    mov dl,31
    mov bl,0Bh
    mov si,offset s_reached
    call PRINT_AT
    mov ax,g_level
    mov cx,2
    mov dl,46
    mov bl,0Fh
    call PRINT_DEC
    mov dh,18
    mov bl,0Fh
    mov si,offset s_goprompt
    call PRINT_CENTER
    call FLUSH_KEYS
DGO_WAIT:
    mov ah,00h
    int 16h
    cmp al,0Dh
    je DGO_AGAIN
    cmp al,27
    je DGO_MENU
    jmp DGO_WAIT
DGO_AGAIN:
    mov al,1
    jmp DGO_END
DGO_MENU:
    mov al,0
DGO_END:
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    ret
DRAW_GAME_OVER ENDP

SHOW_MENU PROC
    push bx
    push cx
    push dx
    push si
    call CLEAR_SCREEN
    call DRAW_MENU_STATIC
    mov g_msel,0
    call DRAW_MENU_ITEMS
SM_KEY:
    mov ah,00h
    int 16h
    cmp al,0
    je SM_EXT
    cmp al,0E0h
    je SM_EXT
    cmp al,0Dh
    je SM_ENTER
    cmp al,27
    je SM_ESC
    cmp al,'1'
    jb SM_KEY
    cmp al,'3'
    ja SM_KEY
    sub al,'1'
    mov g_msel,al
    jmp SM_ENTER
SM_EXT:
    cmp ah,48h
    je SM_UP
    cmp ah,50h
    je SM_DOWN
    jmp SM_KEY
SM_UP:
    cmp g_msel,0
    je SM_WUP
    dec g_msel
    jmp SM_REDRAW
SM_WUP:
    mov g_msel,2
    jmp SM_REDRAW
SM_DOWN:
    cmp g_msel,2
    je SM_WDN
    inc g_msel
    jmp SM_REDRAW
SM_WDN:
    mov g_msel,0
SM_REDRAW:
    call DRAW_MENU_ITEMS
    jmp SM_KEY
SM_ESC:
    mov g_msel,2
SM_ENTER:
    mov al,g_msel
    pop si
    pop dx
    pop cx
    pop bx
    ret
SHOW_MENU ENDP

DRAW_MENU_STATIC PROC
    push bx
    push dx
    push si
    mov dh,3
    mov bl,0Ch
    mov si,offset s_mtitle
    call PRINT_CENTER
    mov dh,5
    mov bl,0Bh
    mov si,offset s_msub
    call PRINT_CENTER
    mov dh,22
    mov bl,07h
    mov si,offset s_mfoot
    call PRINT_CENTER
    pop si
    pop dx
    pop bx
    ret
DRAW_MENU_STATIC ENDP

DRAW_MENU_ITEMS PROC
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov di,0
DMI_LOOP:
    mov ax,di
    mov cl,4
    shl ax,cl
    mov si,offset menu_items
    add si,ax
    mov ax,di
    shl ax,1
    add ax,8
    mov dh,al
    mov bl,0Ah
    mov ax,di
    cmp al,g_msel
    jne DMI_DRAW
    mov bl,70h
DMI_DRAW:
    call PRINT_CENTER
    inc di
    cmp di,3
    jb DMI_LOOP
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
DRAW_MENU_ITEMS ENDP

SHOW_INSTRUCTIONS PROC
    push ax
    push bx
    push cx
    push dx
    push si
    call CLEAR_SCREEN
    mov al,'='
    mov bl,0Bh
    mov cx,60
    mov dl,10
    mov dh,0
    call FILL_AT
    mov dh,2
    call FILL_AT
    mov dh,1
    mov bl,0Ch
    mov si,offset s_htitle
    call PRINT_CENTER
    mov si,offset help_text
    mov dh,3
    mov tmp_cnt,18
SI_LOOP:
    mov bl,[si]
    inc si
    mov dl,10
    call PRINT_AT
SI_ADV:
    cmp byte ptr [si],0
    je SI_ADVD
    inc si
    jmp SI_ADV
SI_ADVD:
    inc si
    inc dh
    dec tmp_cnt
    jnz SI_LOOP
    mov dh,5
    mov si,offset wire_names
    mov dl,10
    mov bl,0Ch
    call PRINT_AT
    add si,8
    mov dl,17
    mov bl,09h
    call PRINT_AT
    add si,8
    mov dl,24
    mov bl,0Ah
    call PRINT_AT
    add si,8
    mov dl,31
    mov bl,0Eh
    call PRINT_AT
    mov dh,22
    mov bl,0Ah
    mov si,offset s_hfoot
    call PRINT_CENTER
SI_WAIT:
    mov ah,00h
    int 16h
    cmp al,27
    je SI_DONE
    cmp al,0Dh
    je SI_DONE
    jmp SI_WAIT
SI_DONE:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
SHOW_INSTRUCTIONS ENDP

EXIT_GAME PROC
    call CLEAR_SCREEN
    mov dh,11
    mov bl,0Ah
    mov si,offset s_bye
    call PRINT_CENTER
    mov dh,13
    mov bl,07h
    mov si,offset s_bye2
    call PRINT_CENTER
    mov ah,01h
    mov cx,0607h
    int 10h
    mov ah,02h
    mov bh,0
    mov dh,23
    mov dl,0
    int 10h
    mov ax,4C00h
    int 21h
EXIT_GAME ENDP

FLUSH_KEYS PROC
    push ax
FK_LOOP:
    mov ah,01h
    int 16h
    jz FK_DONE
    mov ah,00h
    int 16h
    jmp FK_LOOP
FK_DONE:
    pop ax
    ret
FLUSH_KEYS ENDP

DELAY_TICKS PROC
    push ax
    push bx
    push cx
    push dx
    push si
    mov bx,cx
    mov ah,00h
    int 1Ah
    mov tmp_t,dx
    mov si,0FFFFh
DT_LOOP:
    mov ah,00h
    int 1Ah
    mov ax,dx
    sub ax,tmp_t
    cmp ax,bx
    jae DT_DONE
    dec si
    jnz DT_LOOP
DT_DONE:
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
DELAY_TICKS ENDP

CLEAR_SCREEN PROC
    push ax
    push bx
    push cx
    push dx
    mov ax,0600h
    mov bh,07h
    xor cx,cx
    mov dx,184Fh
    int 10h
    pop dx
    pop cx
    pop bx
    pop ax
    ret
CLEAR_SCREEN ENDP

FILL_AT PROC
    push ax
    push bx
    push cx
    push dx
    push di
    push es
    push ax
    cmp dh,24
    ja FA_SKIP
    mov bh,dl
    mov al,dh
    xor ah,ah
    mov di,80
    mul di
    mov dl,bh
    xor dh,dh
    add ax,dx
    shl ax,1
    mov di,ax
    mov ax,0B800h
    mov es,ax
    pop ax
    mov ah,bl
    cld
    rep stosw
    jmp FA_DONE
FA_SKIP:
    pop ax
FA_DONE:
    pop es
    pop di
    pop dx
    pop cx
    pop bx
    pop ax
    ret
FILL_AT ENDP

FILL_ROWS PROC
    push dx
    push di
FR_LOOP:
    cmp di,0
    je FR_DONE
    call FILL_AT
    inc dh
    dec di
    jmp FR_LOOP
FR_DONE:
    pop di
    pop dx
    ret
FILL_ROWS ENDP

PRINT_AT PROC
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push es
    cmp dh,24
    ja PA_DONE
    mov bh,dl
    mov al,dh
    xor ah,ah
    mov di,80
    mul di
    mov dl,bh
    xor dh,dh
    add ax,dx
    shl ax,1
    mov di,ax
    mov ax,0B800h
    mov es,ax
    mov ah,bl
    cld
PA_LOOP:
    mov al,[si]
    cmp al,0
    je PA_DONE
    cmp di,4000
    jae PA_DONE
    stosw
    inc si
    jmp PA_LOOP
PA_DONE:
    pop es
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
PRINT_AT ENDP

PRINT_CENTER PROC
    push ax
    push cx
    push dx
    push di
    mov di,si
    xor cx,cx
PCN_LEN:
    cmp byte ptr [di],0
    je PCN_GOT
    inc di
    inc cx
    jmp PCN_LEN
PCN_GOT:
    mov ax,80
    sub ax,cx
    jns PCN_POS
    xor ax,ax
PCN_POS:
    shr ax,1
    mov dl,al
    call PRINT_AT
    pop di
    pop dx
    pop cx
    pop ax
    ret
PRINT_CENTER ENDP

PRINT_DEC PROC
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    mov tmp_attr,bl
    mov tmp_row,dh
    mov tmp_col,dl
    mov si,cx
    cmp si,5
    jbe PD_WOK
    mov si,5
PD_WOK:
    mov di,offset numbuf
    add di,5
    mov byte ptr [di],0
    mov cx,5
PD_CONV:
    xor dx,dx
    mov bx,10
    div bx
    add dl,'0'
    dec di
    mov [di],dl
    loop PD_CONV
    add di,5
    sub di,si
    mov si,di
    mov dh,tmp_row
    mov dl,tmp_col
    mov bl,tmp_attr
    call PRINT_AT
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    ret
PRINT_DEC ENDP

END MAIN
