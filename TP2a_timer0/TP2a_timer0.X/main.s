PROCESSOR 18F25K40
#include <xc.inc>

; Configuration ================================================================
config FEXTOSC = OFF           ; Pas de source d'horloge externe
config RSTOSC = HFINTOSC_64MHZ ; Horloge interne de 64 MHz
config WDTE = OFF              ; Desactiver le watchdog	timer


TMR0 equ 0x00
 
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
    banksel LATB
    clrf LATB
    banksel TRISB
    clrf TRISB
    bcf TRISB, 4
    banksel ANSELB
    clrf ANSELB
    banksel T0CON1
    movlw 0b01001111
    movwf T0CON1
    banksel T0CON0
    movlw 0b10000000
    movwf T0CON0
    banksel TMR0
    movlw 243
    movwf TMR0
    banksel TMR0L
    clrf TMR0L
    
    ; Initialisation    
    goto loop

loop:
    banksel PIR0
    btfss PIR0,5
    goto loop
    bcf PIR0,5
    banksel LATB
    btg LATB,4
    
    ; Boucle infinie
    goto loop

; Routines d'interruption ======================================================    
High_ISR:
    retfie
    
Low_ISR:  
    retfie
     
end