module tree3(
    input signed [15:0] f3,
    input signed [15:0] f4,
    output reg result
);

always @(*) begin
    if (f3 <= -16'sd114) begin
        if (f4 <= -16'sd186)   // NOTE: -0.73 * 255 ? -186
            result = 0;
        else
            result = 1;
    end else begin
        if (f3 <= 16'sd346) begin
            result = 0;
        end else begin
            if (f3 <= 16'sd443)
                result = 1;
            else
                result = 0;
        end
    end
end

endmodule