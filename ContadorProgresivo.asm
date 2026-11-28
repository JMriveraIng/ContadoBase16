.model small
.stack 100h

.data
    msg_titulo  db 'Contador Hexadecimal Progresivo (0h - Fh):', 13, 10, 13, 10, '$'
    msg_fin     db 13, 10, 13, 10, 'Conteo finalizado exitosamente.$'

.code
main proc
    ; Inicializar el segmento de datos
    mov ax, @data
    mov ds, ax

    ; Mostrar encabezado inicial
    lea dx, msg_titulo
    mov ah, 09h
    int 21h

    ; Configurar registros de control del bucle
    mov cx, 16              ; CX = 16 iteraciones exactas (0h hasta Fh)
    mov bl, 00h             ; BL = Valor inicial del contador (0h)

ciclo_contador:
    push cx                 ; Respaldar CX en la pila antes de usar subrutinas

    ; 1. Convertir valor actual (BL) a caracter ASCII hexadecimal
    mov al, bl              ; Copiar valor actual en AL
    cmp al, 09h             ; Comparar con 9h para separar digitos de letras
    jbe es_digito           ; Si AL <= 9h, saltar a conversion numerica

es_letra:
    add al, 37h             ; Convertir 0Ah-0Fh -> 'A'-'F' (10 + 55 = 65 = 'A')
    jmp imprimir_valor

es_digito:
    add al, 30h             ; Convertir 00h-09h -> '0'-'9' (0 + 48 = 48 = '0')

imprimir_valor:
    ; 2. Imprimir el digito hexadecimal en pantalla
    mov dl, al
    mov ah, 02h             ; Servicio DOS: imprimir un caracter
    int 21h

    ; 3. Imprimir sufijo 'h' y un espacio separador para lectura limpia
    mov dl, 'h'
    mov ah, 02h
    int 21h

    mov dl, ' '
    mov ah, 02h
    int 21h

    ; 4. Ejecutar retardo breve para visualizar el conteo progresivo
    call retardo_visual

    ; 5. Incrementar el contador hexadecimal (0h -> 1h -> ... -> Fh)
    inc bl

    pop cx                  ; Recuperar contador de iteraciones de la pila
    loop ciclo_contador     ; Decrementa CX automaticamente; si CX != 0, repite

    ; Mostrar mensaje de finalizacion
    lea dx, msg_fin
    mov ah, 09h
    int 21h

    ; Terminar programa y retornar control al sistema operativo
    mov ax, 4C00h
    int 21h
main endp

; =========================================================================
; PROCEDIMIENTO: retardo_visual
; Genera una pausa breve mediante bucles anidados usando CMP y JNZ
; para que la progresion en pantalla sea perceptible al ojo humano.
; =========================================================================
retardo_visual proc
    push cx
    push dx

    mov dx, 04FFh           ; Ciclo externo de retardo
bucle_ext:
    mov cx, 0FFFFh          ; Ciclo interno (65,535 iteraciones)
bucle_int:
    dec cx
    cmp cx, 0               ; Verificar si CX llego a cero
    jnz bucle_int           ; Si CX != 0, continuar ciclo interno

    dec dx
    cmp dx, 0               ; Verificar si DX llego a cero
    jnz bucle_ext           ; Si DX != 0, continuar ciclo externo

    pop dx
    pop cx
    ret
retardo_visual endp

end main
