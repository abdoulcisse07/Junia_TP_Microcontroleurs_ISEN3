PROCESSOR 18F25K40
#include <xc.inc>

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

init:; Initialisation
    BANKSEL TRISC
    clrf TRISC          ;les leds en sorties
    BANKSEL TRISB
    bcf TRISB,4
    BANKSEL LATB
    bcf LATB,4
    BANKSEL LATC
    movlw 1             ;une LED allumee 
    movwf LATC

    movlw 25
    movwf cptL        ;compteur chenillard
    movlw 20
    movwf cptH        ;compteur LDM1

    
    BANKSEL T2CLKCON
    movlw 0b00000001    ;Fosc/4
    movwf T2CLKCON
    BANKSEL T2PR
    movlw 249
    movwf T2PR
    BANKSEL T2CON
    movlw 0b11111111    ;prescaler 1:128  postscaler 1:16
    movwf T2CON

    
    BANKSEL T0CON1
    movlw 0b01000111         ;
    movwf T0CON1
    BANKSEL TMR0H
    movlw 124
    movwf TMR0H
    BANKSEL T0CON0
    movlw 0b10000100  ;1:enable,0:8bit
    movwf T0CON0

    ; Interruptions
    BANKSEL IPR0
    bcf IPR0,5          ;Timer0 en basse priorite 
    BANKSEL PIR4
    bcf PIR4,1          ;TMR2IF a 0
    BANKSEL PIR0
    bcf PIR0,5          ;TMR0IF a 0
    BANKSEL PIE4
    bsf PIE4,1          ;active interruption Timer2
    BANKSEL PIE0
    bsf PIE0,5          ;active interruption Timer0
    BANKSEL INTCON
    bsf INTCON,5        ;autorise les niveaux de priorités
    bsf INTCON,6        
    bsf INTCON,7        

loop:
    ; Boucle infinie
    goto loop


High_ISR:               
    BANKSEL PIR4
    bcf PIR4,1
    decfsz cptH
    retfie 1
    movlw 20
    movwf cptH
    BANKSEL LATB
    btg LATB,4
    retfie 1

Low_ISR:                ;Timer0 : chenillard
    BANKSEL PIR0
    bcf PIR0,5        ;pas d'overflow
    decfsz cptL
    retfie 0
    movlw 25
    movwf cptL
    BANKSEL LATC
    rlncf LATC       ;LED suivante vers la gauche
    retfie 0
end