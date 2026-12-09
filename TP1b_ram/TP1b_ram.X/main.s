PROCESSOR 18F25K40
#include <xc.inc>
;les led de 0 a 7 sont connectées au port C
; Configuration ================================================================
config FEXTOSC = OFF           ; Pas de source d'horloge externe
config RSTOSC = HFINTOSC_64MHZ ; Horloge interne de 64 MHz
config WDTE = OFF              ; Desactiver le watchdog	timer

cptL equ 0x00
cptH equ 0x01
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
    ; Initialisation  
    banksel ANSELC          ; sélectionne la banque mémoire où se trouve ANSELC
    clrf    ANSELC          ; met ANSELC à 0 : RC0-RC7 en numérique 
    banksel TRISC           ; sélectionne la banque de TRISC
    clrf    TRISC           ; met TRISC à 0 : RC0-RC7 en sortie

    clrf    cptL            ; met l'octet faible du compteur à 0
    clrf    cptH            ; met l'octet fort du compteur à 0

loop:
    ; Boucle infinie
    incf    cptL, f         ; cptL = cptL + 1 
    btfsc STATUS, 2         ;test du bit Z()
    incf   cptH, f         ; cptL vient de revenir à 0 : cptH = cptH + 1
    movf   cptH, w
    banksel LATC
    movwf LATC
    
    
   goto loop 


; Routines d'interruption ======================================================    
High_ISR:
    retfie
    
Low_ISR:  
    retfie
     
end
