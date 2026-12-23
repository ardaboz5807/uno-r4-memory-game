# Memory Game

Watch the LEDs blink and repeat the sequence using the two buttons. Every time you get it right, one more color is added. The LCD shows the current level and tells you when it is your turn.

I built this project to get more comfortable with C and ARM assembly on the Arduino UNO R4 Minima. I wrote the GPIO routines using the RA4M1 registers directly, used C for the game logic, and connected the LCD library to the game through a few simple wrapper functions.

## Wiring

- D2 → resistor → green LED anode (+)
- D3 → resistor → blue LED anode (+)
- D8 → blue pushbutton → GND
- D9 → green pushbutton → GND
- Both LED cathodes (−) go to GND. The pushbuttons use the internal pull-ups; connect each switch across its normally open contacts.

LCD 1602 (I2C):

| LCD | Arduino |
| --- | --- |
| GND | GND |
| VCC | 5V |
| SDA | A4 |
| SCL | A5 |

![Breadboard wiring for the memory game with two LEDs, two buttons and an I2C LCD](circuit.webp)

The diagram shows a classic Uno and a red LED in place of the green one. The code targets the UNO R4 Minima. The diagram uses 10 kΩ LED resistors; 470 Ω is an option if the LEDs are too dim.

## Try it

Open `MemoryGame/MemoryGame.ino` in the Arduino IDE, install the `LiquidCrystal_I2C` library, select **Arduino UNO R4 Minima**, and upload.

If the LCD does not respond, check the wiring and try changing its I2C address from `0x27` to `0x3F` in the sketch. Press the Arduino reset button to start again after losing.

## License

[MIT](LICENSE)
