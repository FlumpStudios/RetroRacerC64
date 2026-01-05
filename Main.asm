; NOTES
; SCreen editor bh

; 10 SYS (4096)

*=$0801

        BYTE    $0E, $08, $0A, $00, $9E, $20, $28,  $34, $30, $39, $36, $29, $00, $00, $00

*=$1000 

Incasm "Memory.asm"
Incasm "Constants.asm"
Incasm "Macros.asm"

        ; Init Highscore
        lda #0
        sta HI_SCORE_ADDRESS_LOW
        sta HI_SCORE_ADDRESS_HIGH

main            
        jsr run_menu

initiate_game
        jsr run_game_initiation

        
; //////////////////
; //GAME PLAY LOOP//
; //////////////////
gameplay_loop     
        IF_NOT_EQUEL $d012, #$ff, gameplay_loop ; Raster line check

        inc GAMEPLAY_TIMER_ADDRESS
        IF_EQUEL PLAYER_IN_DEATH_STATE, #TRUE, @jmp_to_death
        
        jsr end_of_level        
        jsr handle_player_input
        ; jsr update_enemies
        jsr run_collision_checks  
        jsr run_sounds        
        jsr run_script
        jsr animate_player
        jmp update_road
    
@jmp_to_death ; HACK: run_death sbr too far away
        jmp run_death


animate_player
       lda GAMEPLAY_TIMER_ADDRESS
       and #4
       bne @alt
       lda #PLAYER_FRAME_1_VALUE
       sta PLAYER_ADDRESS
       jmp @close
               
@alt
       lda #PLAYER_FRAME_2_VALUE
       sta PLAYER_ADDRESS

@close
        rts

;-------------------
;- Scroll the road -
;-------------------
update_road
        clc
        lda ROAD_OFFSET_ADDRESS 
        sbc GAME_SPEED
        sta ROAD_OFFSET_ADDRESS
        bcc @reset_road
        ldx #29
@loop
        ldy #0
        cpx ROAD_OFFSET_ADDRESS
        beq @white_road
        dex
        lda #11
        sta 55776,x
        cpx #0
        beq @done
        jmp @loop

@white_road
        lda #White
        sta 55775,x
        dex
        cpx #0
        beq @done
        iny
        cpy #6
        beq @loop
        jmp @white_road
        
@done
        ldx #$28
        jmp gameplay_loop

@reset_road
        lda #28
        sta ROAD_OFFSET_ADDRESS
        jmp gameplay_loop



; ////////////
; END OF LEVEL
; ////////////

end_of_level
      
        IF_EQUEL IS_IN_END_OF_LEVEL, #FALSE, @finish         
        jsr reset_all_enemies
        jsr reset_enemy_bullet
        jsr @play_end_sound
        inc END_OF_LEVEL_TIMER;
        IF_MORE_THAN END_OF_LEVEL_TIMER,#END_OF_LEVEL_TIME, @turn_end_of_level_off    
        cmp #5
        bcc @flash_background
        jsr @draw_game_over
        jmp @finish
        
@turn_end_of_level_off
        jsr clear_game_over
        lda #0 
        sta END_OF_LEVEL_TIMER
        sta IS_IN_END_OF_LEVEL
        rts


@play_end_sound                
        lda #10 ; Little hack to generate a sound when extra life gained
        cmp END_OF_LEVEL_TIMER
        bne @finish
        sta FIRE_SOUND_COUNTER
        rts

@flash_background
        inc BACKGROUND_COLOUR_LOCATION

@finish
        rts

@draw_game_over
        SET_BACKGROUND_COLOUR #BLACK
        DRAW_CHAR #W, 449
        DRAW_CHAR #A, 450
        DRAW_CHAR #V, 451
        DRAW_CHAR #E, 452
        
        DRAW_CHAR #C, 454
        DRAW_CHAR #O, 455
        DRAW_CHAR #M, 456
        DRAW_CHAR #P, 457
        DRAW_CHAR #L, 458
        DRAW_CHAR #E, 459
        DRAW_CHAR #T, 460
        DRAW_CHAR #E, 461
        
        dec COLOUR_RAM + 449
        inc COLOUR_RAM + 450
        dec COLOUR_RAM + 451
        inc COLOUR_RAM + 452
        dec COLOUR_RAM + 454
        inc COLOUR_RAM + 455
        dec COLOUR_RAM + 456
        inc COLOUR_RAM + 457
        dec COLOUR_RAM + 458
        inc COLOUR_RAM + 459
        dec COLOUR_RAM + 460
        inc COLOUR_RAM + 461
@done
        rts

clear_game_over
        ldx #0
@loop
        lda #32;
        sta VRAM_START_ADDRESS + 449,x
        inx
        cpx #14
        bne @loop
        rts
        
        
Incasm "Audio.asm"
Incasm "Collisions.asm"
Incasm "Death.asm"
Incasm "Menu.asm"
Incasm "Utils.asm"
Incasm "GameScript.asm"
Incasm "Init.asm"
Incasm "Controls.asm"
Incasm "Enemies.asm"
Incasm "data.asm"
Incasm "Text.asm"