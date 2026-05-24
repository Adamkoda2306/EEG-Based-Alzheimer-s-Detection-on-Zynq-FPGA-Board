`timescale 1ns / 1ps

module top(
    input clk,
    input [3:0] sw,
    output reg buzzer,
    output reg led_no,
    output reg led_reset,
    output reg [7:0] data,
    output reg lcd_rs,
    output reg lcd_e
);

// ================= CLOCK =================
parameter CLK_FREQ = 50000000;

// ================= INDEX =================
wire [1:0] index = sw[1:0];
reg [1:0] prev_index = 0;

// ================= DATASET =================
reg signed [15:0] dataset [0:3][0:4];

initial begin
    dataset[0][0]=40;   dataset[0][1]=-182; dataset[0][2]=-244; dataset[0][3]=-367; dataset[0][4]=-139; // ALZ
    dataset[1][0]=10;   dataset[1][1]=-78;  dataset[1][2]=-214; dataset[1][3]=-266; dataset[1][4]=-207; // ALZ
    dataset[2][0]=-364; dataset[2][1]=-503; dataset[2][2]=59;   dataset[2][3]=-378; dataset[2][4]=389; // No
    dataset[3][0]=-258; dataset[3][1]=1;    dataset[3][2]=-158; dataset[3][3]=-102; dataset[3][4]=-128; // No
end

// ================= FEATURES =================
wire signed [15:0] f0 = dataset[index][0];
wire signed [15:0] f1 = dataset[index][1];
wire signed [15:0] f2 = dataset[index][2];
wire signed [15:0] f3 = dataset[index][3];
wire signed [15:0] f4 = dataset[index][4];

// ================= RANDOM FOREST =================
wire result;

random_forest rf(
    .f0(f0), .f1(f1), .f2(f2),
    .f3(f3), .f4(f4),
    .result(result)
);

// ================= DELAY (UNCHANGED STYLE) =================
reg [21:0] delay_cnt = 0;
wire tick = (delay_cnt == 2_000_000);

always @(posedge clk) begin
    if (tick)
        delay_cnt <= 0;
    else
        delay_cnt <= delay_cnt + 1;
end

// ================= LCD DRIVER (UNCHANGED) =================
reg [7:0] byte;
reg rs;
reg start = 0;
reg busy = 0;
reg [1:0] phase = 0;

always @(posedge clk) begin
    if (start && !busy) begin
        busy <= 1;
        phase <= 0;
    end

    if (busy) begin
        case (phase)
            0: begin lcd_rs <= rs; data[7:4] <= byte[7:4]; lcd_e <= 1; phase <= 1; end
            1: begin lcd_e <= 0; phase <= 2; end
            2: begin data[7:4] <= byte[3:0]; lcd_e <= 1; phase <= 3; end
            3: begin lcd_e <= 0; busy <= 0; end
        endcase
    end
end

// ================= FSM =================
reg [7:0] step = 0;
reg [31:0] counter = 0;
reg [2:0] blink_count = 0;
reg cleared = 0;

always @(posedge clk) begin
    start <= 0;

    // ? SWITCH CHANGE RESET
    if (index != prev_index) begin
        prev_index <= index;
        step <= 0;
        counter <= 0;
        blink_count <= 0;
        cleared <= 0;
    end

    // ? KEEP YOUR ORIGINAL STYLE
    if (tick && !busy) begin
        case(step)

        // INIT
        0: begin byte<=8'h28; rs<=0; start<=1; step<=1; end
        1: begin byte<=8'h0C; rs<=0; start<=1; step<=2; end
        2: begin byte<=8'h01; rs<=0; start<=1; step<=3; end
        3: begin byte<=8'h06; rs<=0; start<=1; step<=4; end

        // CURSOR
        4: begin byte<=8'h80; rs<=0; start<=1; step<=5; end

        // DECISION
        5: begin
            counter <= 0;
            blink_count <= 0;
            cleared <= 0;
            if(result) step <= 10;
            else step <= 30;
        end

        // ===== DETECTED =====
        10: begin byte<="A"; rs<=1; start<=1; step<=11; end
        11: begin byte<="L"; rs<=1; start<=1; step<=12; end
        12: begin byte<="Z"; rs<=1; start<=1; step<=13; end
        13: begin byte<=" "; rs<=1; start<=1; step<=14; end
        14: begin byte<="D"; rs<=1; start<=1; step<=15; end
        15: begin byte<="E"; rs<=1; start<=1; step<=16; end
        16: begin byte<="T"; rs<=1; start<=1; step<=17; end
        17: begin byte<="E"; rs<=1; start<=1; step<=18; end
        18: begin byte<="C"; rs<=1; start<=1; step<=19; end
        19: begin byte<="T"; rs<=1; start<=1; step<=20; end
        20: begin byte<="E"; rs<=1; start<=1; step<=21; end
        21: begin byte<="D"; rs<=1; start<=1; step<=22; end

        22: begin
//            buzzer <= 1;
            counter <= counter + 1;
            if(counter >= 50_000_000) begin
//                buzzer <= 0;
                counter <= 0;
                step <= 50;
            end
        end

        // ===== NOT DETECTED =====
        30: begin byte<="N"; rs<=1; start<=1; step<=31; end
        31: begin byte<="O"; rs<=1; start<=1; step<=32; end
        32: begin byte<="T"; rs<=1; start<=1; step<=33; end
        33: begin byte<=" "; rs<=1; start<=1; step<=34; end
        34: begin byte<="D"; rs<=1; start<=1; step<=35; end
        35: begin byte<="E"; rs<=1; start<=1; step<=36; end
        36: begin byte<="T"; rs<=1; start<=1; step<=37; end
        37: begin byte<="E"; rs<=1; start<=1; step<=38; end
        38: begin byte<="C"; rs<=1; start<=1; step<=39; end
        39: begin byte<="T"; rs<=1; start<=1; step<=40; end
        40: begin byte<="E"; rs<=1; start<=1; step<=41; end
        41: begin byte<="D"; rs<=1; start<=1; step<=42; end

        42: begin
            counter <= counter + 1;
            if(counter >= 25_000_000) begin
                counter <= 0;
                led_no <= ~led_no;
                if(led_no) blink_count <= blink_count + 1;
            end

            if(blink_count == 2) begin
                led_no <= 0;
                blink_count <= 0;
                step <= 50;
            end
        end

        // RESET
        50: begin
            counter <= counter + 1;

            if(counter >= 25_000_000) begin
                counter <= 0;
                led_reset <= ~led_reset;
                if(led_reset) blink_count <= blink_count + 1;
            end

            if(blink_count == 3 && !cleared) begin
                byte <= 8'h01;
                rs <= 0;
                start <= 1;
                cleared <= 1;
            end

            if(blink_count == 4) begin
                led_reset <= 0;
                blink_count <= 0;
                step <= 4;
            end
        end

        endcase
    end
end

endmodule