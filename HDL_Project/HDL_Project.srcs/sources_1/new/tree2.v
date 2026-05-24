module tree2(
    input signed [15:0] f1,
    input signed [15:0] f2,
    input signed [15:0] f3,
    input signed [15:0] f4,
    output reg result
);

always @(*) begin
    if (f2 <= -16'sd181) begin
        if (f1 <= -16'sd68) begin
            if (f3 <= -16'sd316)
                result = 1;
            else
                result = 0;
        end else begin
            result = 1;
        end
    end else begin
        if (f3 <= -16'sd239)
            result = 1;
        else begin
            if (f4 <= -16'sd79)
                result = 0;
            else
                result = 0;
        end
    end
end

endmodule