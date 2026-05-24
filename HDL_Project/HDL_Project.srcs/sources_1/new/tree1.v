module tree1(
    input signed [15:0] f0,
    input signed [15:0] f2,
    output reg result
);

always @(*) begin
    if (f2 <= 16'sd61) begin
        if (f0 <= 16'sd20) begin
            if (f0 <= -16'sd270)
                result = 1;
            else
                result = 0;
        end else begin
            result = 1;
        end
    end else begin
        result = 0;
    end
end

endmodule