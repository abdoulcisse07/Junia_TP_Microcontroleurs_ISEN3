PROCESSOR 18F25K40
#include <xc.inc>
;les boutons B0 et B1 sont sur le port A
; Configuration ================================================================
config FEXTOSC = OFF           ; Pas de source d'horloge externe
config RSTOSC = HFINTOSC_64MHZ ; Horloge interne de 64 MHz
config WDTE = OFF              ; Desactiver le watchdog	timer
	
 cptL equ 0x00
 cptH equ 0x01
 dir equ 0x02
 
PSECT   code, abs
   
; Vecteur de reset =============================================================
org     0x000
goto init 
   
; Vecteur d'interruption haute priorite ========================================
org     0x008
goto High_ISR 

; Vecteur d'interruption basse priorite ========================================
org     0x018
goto Low_ISR 

; Programme principal ==========================================================
org 0x100   

init:
    banksel ANSELC          ; sélectionne la banque mémoire où se trouve ANSELC
    clrf    ANSELC  ; met ANSELC à 0 : RC0-RC7 en numérique (et non analogique)
    banksel ANSELA
    clrf    ANSELA
    bsf TRISA, 7            ;PORTA7 est une entrée
    bsf TRISA, 6            ;PORTA6 est une entrée
    banksel TRISC
    clrf    TRISC           ; met TRISC à 0 : RC0-RC7 en sortie
    banksel LATC
    movlw   0x01
    movwf   LATC 
    clrf cptL
    clrf cptH
    clrf dir


    ; Initialisation    
    goto loop

loop:
    btfss   PORTA, 7            ; B0 relâché (1) ? on saute la ligne suivante
    clrf    dir                 ; B0 appuyé : sens 0->7
    btfss   PORTA, 6            ; B1 relâché (1) ? on saute la ligne suivante
    setf    dir                 ; B1 appuyé : sens 7->0

    incf    cptL, f             ; +1 sur l'octet faible
    bnz     loop                ; pas encore débordé : on recommence
    incf    cptH, f             ; +1 sur l'octet fort
    bnz     loop                ; pas encore débordé : on recommence

    tstfsz  dir                 ; dir = 0 ? on saute la ligne suivante
    goto     droite              ; dir non nul : sens 7->0
    rlncf   LATC, f             ; sens 0->7 : décale vers LD7
    goto    loop

droite:
    rrncf   LATC, f             ; sens 7->0 : décale vers LD0
    goto    loop



    ; Boucle infinie
    goto loop

; Routines d'interruption ======================================================    
High_ISR:
    retfie
    
Low_ISR:  
    retfie
     
end
