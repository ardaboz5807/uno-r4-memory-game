#include "gpio.h"
#include <stdio.h>
#include <stdbool.h>
#include <stdlib.h>

// The Arduino core provides delay(), even though the game itself is written in C.
extern void delay(unsigned long ms);

// The LCD functions are implemented in the Arduino sketch.
extern void display_clear(void);
extern void display_print(const char* text);
extern void display_print_int(int number);
extern void display_set_cursor(int column, int row);

// Unlock and configure the pins before the game starts.
void programm(){
  unlock_pin_config();
  set_led_gpio_and_output();
  buttons_gpio_init_resist();
}

// Each new color is either blue (0) or green (1).
int generate_color()
{
    return rand() % 2;
}

// Play back the entire sequence, including the color added this round.
void printSequence(const int sequence[], int level){
  for(int i = 0; i<level; i++){
    if(sequence[i] == 1){
      green_led_on();
      delay(1000);
      green_led_off();
    }
    else{
      blue_led_on();
      delay(1000);
      blue_led_off();
    }
    delay(250);
  }
}

// Read one button press for each color in the sequence.
bool check_button(const int sequence[], int level){
  for(int i = 0; i<level; i++){
    int input = -1;
    int res = sequence[i];

    // Wait for exactly one button; pressing both does not count.
    while(input == -1){
      int g = read_green_button();
      int b = read_blue_button();
      if(g == 1 && b == 0){    //if green button is pressed
        input = 1;
      }
      else if(g == 0 && b == 1){   //if blue button is pressed
        input = 0;
      }
    }

    // Give the mechanical switch a moment to settle.
    delay(30);

    // Wait for both buttons to be released so a held button is not counted twice.
    while(read_green_button() == 1 || read_blue_button() == 1){
    }

    // A wrong color ends the round immediately after the button is released.
    if(res != input){
      return false;
    }

    delay(30);
  }
  // All button presses matched the sequence.
  return true;
}

void startGame(){
  // Store up to 100 colors. The level is also the current sequence length.
  int sequence[100];
  int level = 0;

  while(1){
    // Keep the previous colors and add one more for the next round.
    sequence[level] = generate_color();
    level++;

    // Show the level on the first row and instructions on the second.
    display_clear();
    display_print("Level: ");
    display_print_int(level);

    display_set_cursor(0, 1);
    display_print("Watch!");   

    printSequence(sequence, level);

    display_set_cursor(0, 1);
    // Add a few spaces to clear any leftover text on this row.
    display_print("Now you      "); 

    if(check_button(sequence,level) == false){
      // Both LEDs stay on and the LCD shows the level where the player lost.
      green_led_on();
      blue_led_on();
      display_clear();
      display_print("Game Over!");

      display_set_cursor(0, 1);
      display_print("Level: ");
      display_print_int(level);
      break;
    }

    // Start over at level 1 after the sequence reaches its capacity.
    if(level == 100){
      level = 0;
    }
  }
}
