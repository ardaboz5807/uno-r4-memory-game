#include <LiquidCrystal_I2C.h>

// LCD address, number of columns and number of rows.
LiquidCrystal_I2C lcd(0x27, 16, 2);

// C linkage lets the Arduino sketch and main.c call each other.
extern "C" {
    void programm();
    void startGame();

    // Wrap the C++ LCD methods so the C game can use them.
    void display_clear() {
        lcd.clear();
    }

    void display_print(const char* text) {
        lcd.print(text);
    }

    void display_print_int(int number) {
        lcd.print(number);
    }

    void display_set_cursor(int column, int row) {
        lcd.setCursor(column, row);
    }
}

void setup() {
    programm();
    // Seed the random generator from the unused analog input.
    srand(analogRead(A0));

    // Set up the LCD before the game starts.
    lcd.init();
    lcd.backlight();

    // The game handles its own loop until the player loses.
    startGame();
}

void loop() {
}
