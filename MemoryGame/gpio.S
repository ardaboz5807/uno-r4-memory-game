@ Direct GPIO access on the Renesas RA4M1 (ARM Cortex-M4).
@ Read-modify-write operations change only the selected bits.
.syntax unified
.cpu cortex-m4
.thumb
.text

.global unlock_pin_config
.global set_led_gpio_and_output
.global blue_led_on
.global blue_led_off
.global green_led_on
.global green_led_off
.global buttons_gpio_init_resist
.global read_green_button
.global read_blue_button

.thumb_func
unlock_pin_config:
  ldr r0, =0x40040D03
  
  @ Clear BOWI (bit 7) so the pin configuration can be unlocked.
  ldrb r1, [r0]
  mov r2, #128
  mvn r2, r2
  and r1, r2
  strb r1, [r0]

  @ Set PFSWE (bit 6) to enable writes to the PFS registers.
  ldrb r1, [r0]
  mov r2, #64
  orr r1, r2
  strb r1, [r0]
  @ Pin configuration writes are now enabled.

  bx lr

.thumb_func
set_led_gpio_and_output:
  @ D2 (green LED): clear PMR to select GPIO mode.
  ldr r0, =0x40040854   
  ldr r1, [r0]
  mov r2, #65536
  mvn r2, r2
  and r1, r2

  @ Set PDR (bit 2) to make the pin an output.
  mov r2, #4
  orr r1, r2
  str r1, [r0]

  @ D3 (blue LED): clear PMR to select GPIO mode.
  ldr r0, =0x40040850   
  ldr r1, [r0]
  mov r2, #65536
  mvn r2, r2
  and r1, r2
  
  @ Set PDR (bit 2) to make the pin an output.
  mov r2, #4
  orr r1, r2
  str r1, [r0]

  bx lr

.thumb_func
green_led_on:
  @ Set PODR (bit 0) to drive the green LED high.
  ldr r0, =0x40040854
  ldr r1, [r0]
  mov r2, #1
  orr r1, r2
  str r1, [r0]

  bx lr

.thumb_func
green_led_off:
  @ Clear PODR (bit 0) to turn the green LED off.
  ldr r0, =0x40040854  
  ldr r1, [r0]
  mov r2, #1
  mvn r2, r2
  and r1, r2
  str r1, [r0]

  bx lr

.thumb_func
blue_led_on:
  @ Set PODR (bit 0) to drive the blue LED high.
  ldr r0, =0x40040850  
  ldr r1, [r0]
  mov r2, #1
  orr r1, r2
  str r1, [r0]

  bx lr

.thumb_func
blue_led_off:
  @ Clear PODR (bit 0) to turn the blue LED off.
  ldr r0, =0x40040850   
  ldr r1, [r0]
  mov r2, #1
  mvn r2, r2
  and r1, r2
  str r1, [r0]

  bx lr

.thumb_func
buttons_gpio_init_resist:
  @ D8 (blue button): clear PDR to configure an input.
  ldr r0, =0x400408D0
  ldr r1, [r0]
  mov r2, #4
  mvn r2, r2
  and r1, r2
  
  @ Clear PMR to use the pin as GPIO.
  mov r2, #65536
  mvn r2, r2
  and r1, r2

  @ Enable the internal pull-up (PCR, bit 4).
  mov r2, #16
  orr r1, r2
  str r1, [r0]

  @ D9 (green button): clear PDR to configure an input.
  ldr r0, =0x400408CC
  ldr r1, [r0]
  mov r2, #4
  mvn r2, r2
  and r1,  r2

  @ Clear PMR to use the pin as GPIO.
  mov r2, #65536
  mvn r2, r2
  and r1, r2
  
  @ Enable the internal pull-up (PCR, bit 4).
  mov r2, #16
  orr r1, r2
  str r1, [r0]
  
  bx lr

.thumb_func
read_blue_button:
  @ Pass D8's PFS address to the common button-reading routine.
  ldr r0, =0x400408D0
  b check_button

.thumb_func
read_green_button:
  @ D9 uses the same logic; only the register address changes.
  ldr r0, =0x400408CC

check_button:
  @ Mask PIDR (bit 1) to read the actual pin state.
  ldr r1, [r0]
  mov r2, #2
  and r1, r2
  @ With the pull-up enabled, a pressed button reads low.
  cmp r1, #0
  beq pressed
  bne not_pressed

pressed:
  mov r0, #1
  b end

not_pressed:
  mov r0, #0

end:
  bx lr
