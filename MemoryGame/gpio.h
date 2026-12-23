// GPIO routines implemented in gpio.S.
void unlock_pin_config();
void set_led_gpio_and_output();
void blue_led_on();
void blue_led_off();
void green_led_on();
void green_led_off();
void buttons_gpio_init_resist();
int read_green_button();
int read_blue_button();
