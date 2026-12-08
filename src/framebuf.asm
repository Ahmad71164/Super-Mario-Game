; ============================================================
; framebuf.asm  -  Module 5: off-screen frame buffer
; The buffer lives in its own 64000-byte segment, obtained from
; DOS (INT 21h AH=4Ah shrinks our block, AH=48h allocates).
; ============================================================

; ------------------------------------------------------------
; AllocFrameBuffer
; Output : AX = 0 on success, 1 on failure.  Sets fb_segment.
; Changes: AX only
; Inputs : none (uses game variables only)
; ------------------------------------------------------------
AllocFrameBuffer:
        push    bx
        push    es
        push    cs
        pop     es                  ; ES = our PSP segment
        mov     ah, 4Ah
        mov     bx, 1000h           ; keep 64 KB for the program
        int     21h
        jc      .fail
        mov     ah, 48h
        mov     bx, FB_PARAS
        int     21h
        jc      .fail
        mov     [fb_segment], ax
        xor     ax, ax
        jmp     .out
.fail:  mov     ax, 1
.out:   pop     es
        pop     bx
        ret

; ------------------------------------------------------------
; ClearFrame   sky gradient: four REP STOSW bands (colours 24..27)
; Input/Output: none      Changes: none
; ------------------------------------------------------------
ClearFrame:
        push    ax
        push    cx
        push    di
        push    es
        mov     es, [fb_segment]
        xor     di, di
        cld
        mov     al, COL_SKYTOP
        mov     ah, al
        mov     cx, 7680            ; 48 rows
        rep     stosw
        mov     al, COL_SKYTOP+1
        mov     ah, al
        mov     cx, 7680
        rep     stosw
        mov     al, COL_SKYTOP+2
        mov     ah, al
        mov     cx, 7680
        rep     stosw
        mov     al, COL_SKYTOP+3
        mov     ah, al
        mov     cx, 8960            ; remaining rows (total 32000 words)
        rep     stosw
        pop     es
        pop     di
        pop     cx
        pop     ax
        ret

; ------------------------------------------------------------
; PresentFrame   copy the frame buffer to video memory (REP MOVSW)
; Input/Output: none      Changes: none
; ------------------------------------------------------------
PresentFrame:
        push    ax
        push    cx
        push    si
        push    di
        push    ds
        push    es
        mov     ax, [fb_segment]
        mov     ds, ax
        mov     ax, VIDEO_SEG
        mov     es, ax
        xor     si, si
        xor     di, di
        mov     cx, 32000
        cld
        rep     movsw
        pop     es
        pop     ds
        pop     di
        pop     si
        pop     cx
        pop     ax
        ret
