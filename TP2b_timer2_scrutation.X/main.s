PROCESSOR 18F25K40
#include <xc.inc>

; Configuration ================================================================
config FEXTOSC = OFF           ; Pas de source d'horloge externe
config RSTOSC = HFINTOSC_64MHZ ; Horloge interne de 64 MHz
config WDTE = OFF              ; Desactiver le watchdog	timer
 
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
    call init_LED_MATRIX
    call init_Timer2
    goto loop

; Routines d'interruption ======================================================
init_LED_MATRIX:
    BANKSEL TRISB;
    bcf TRISB, 5 ;mettre la porte B5 en sortie
    BANKSEL LATB
    clrf LATB
    return
init_Timer2:
    BANKSEL T2CLKCON
    movlw 0b00000001    ;0001 correspond a la source d'horloge Fosc/4
    movwf T2CLKCON
    BANKSEL T2PR
    movlw 159
    movwf T2PR
    BANKSEL T2TMR
    clrf T2TMR  ;compteur de timer mis a O
    BANKSEL PIR4
    clrf PIR4,1 ;on met le TMR2IF a 0 
    BANKSEL T2CON
    movlw 0b10000000  ;prescaler 1:1  , postscaler 1:1 car 10 us tient deja sur les 8 bits de T2PR
    movwf T2CON  
    return
    
loop:
    BANKSEL PIR4
    btfss PIR4,1
    goto loop
    bcf PIR4 ,1
    BANKSEL LATB
    btg LATB,5
    goto loop
High_ISR:
    retfie
    
Low_ISR:  
    retfie
     
end