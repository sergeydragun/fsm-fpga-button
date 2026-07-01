module buttonSFM (
    input clk, button,
    output reg led
);

    parameter LED_ON_TIME = 26'd12_000_000;
    parameter DEBOUNCE_COUNT = 17'd24_000;

    typedef enum logic [3:0] {
        IDLE = 4'b0000,
        DEBOUNCE = 4'b0001,
        PRESSED = 4'b0010,
        PRESSED_DEBOUNCE = 4'b0011
    } state;

    state current_state = IDLE;
    reg [25:0] debounce_timer;
    reg button_clean = 0;
    reg button_sync

    reg [25:0] led_timer;

    always @(posedge clk) begin
        button_clean <= button;
        case (current_state)
            IDLE: begin
                if (button_clean != button) begin
                    current_state <= DEBOUNCE;
                end
            end
            DEBOUNCE: begin
                debounce_timer <= debounce_timer + 1;
                if(button_clean != button) begin
                    debounce_timer <= 0;
                    current_state <= IDLE;
                end else
                if (debounce_timer == DEBOUNCE_COUNT) begin
                    debounce_timer <= 0;
                    current_state <= PRESSED;
                end              
            end
            PRESSED: begin
                led_timer <= LED_ON_TIME;
                if (button_clean != button) begin
                    current_state <= PRESSED_DEBOUNCE;
                end
            end
            PRESSED_DEBOUNCE: begin
                debounce_timer <= debounce_timer + 1;
                if(button_clean != button) begin
                    debounce_timer <= 0;
                    current_state <= PRESSED;
                end else
                if (debounce_timer == DEBOUNCE_COUNT) begin
                    debounce_timer <= 0;
                    current_state <= IDLE;
                end              
            end
        endcase

        if (led_timer > 0) begin
            led_timer <= led_timer - 1;
            led <= 1;       
        end else begin
            led <= 0;
        end
    end

endmodule