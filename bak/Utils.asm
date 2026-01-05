reset_background_border_colour        
        lda #BLACK
        ; set border color
        sta $D020
        ; set background color
        sta $D021
        rts

random
        lda #$FF  ; maximum frequency value
        sta $D40E ; voice 3 frequency low byte
        sta $D40F ; voice 3 frequency high byte
        lda #$80  ; noise waveform, gate bit off
        sta $D412 ; voice 3 control register
        lda $D41B
        sta TEMP1 
        IF_LESS_THAN TEMP1, RANDOMISER_LOW, random
        IF_MORE_THAN TEMP1, RANDOMISER_HIGH, random
        rts

handle_enemy_hit_by_bullet 
        inc ENEMIES_KILLED_LOW
        
        lda #FALSE
        sta BULLET_IS_FIRING_LOCATION 

        ; Move the bullet off screen so the reset code can run
        ; Don't move it past 250, otherwise the chain will reset
        lda #249
        sta BULLET_Y_ADDRESS        
        rts


add_to_score
        clc
        inc SCORE_ADDRESS_LOW 
        adc #1
        sta SCORE_ADDRESS_LOW
        lda SCORE_ADDRESS_HIGH
        adc #0
        sta SCORE_ADDRESS_HIGH  
        rts
@done        
        rts

update_display
        PRINT_DEBUG_16 #31,#12,SCORE_ADDRESS_HIGH, SCORE_ADDRESS_LOW
        ldx #0 ; Reset the x register
        lda #FALSE
        sta COLLISION_TAKEN_PLACE_ADDRESS ; Reset temp 3 that we used to see if any collisions happened
        MAKE_EXPLOSION_SOUND
        IF_LESS_THAN SCORE_ADDRESS_HIGH, #3, @exit
        IF_LESS_THAN SCORE_ADDRESS_LOW, #232, @exit
        IF_EQUEL EXTRA_LIFE_AWARDED, #TRUE, @exit
        inc LIVES_ADDRESS
        lda #0 ; Little hack to generate a sound when extra life gained
        sta FIRE_SOUND_COUNTER
        lda #TRUE
        sta EXTRA_LIFE_AWARDED
        PRINT_DEBUG #33,#22, LIVES_ADDRESS
@exit
        rts
        
        