module smart_vending_machine (
    input wire clk,
    input wire rst_n,
    input wire [1:0] coin_in,
    input wire [1:0] item_sel,
    input wire cancel,
    input wire restock,
    output reg [1:0] dispense_item,
    output reg [1:0] change_out,
    output reg out_of_stock,
    output reg invalid_coin
);

    localparam [1:0] IDLE   = 2'b00,
                     ACTIVE = 2'b01,
                     REFUND = 2'b10;

    reg [1:0] state, next_state;
    reg [5:0] balance;
    reg [5:0] change_due;
    reg [1:0] stock_a, stock_b, stock_c;
    reg [3:0] counter;
    reg [1:0] saved_item;

    wire valid_coin = (coin_in == 2'b01) || (coin_in == 2'b10);
    wire valid_sel  = (item_sel == 2'b01 && stock_a > 0) ||
                      (item_sel == 2'b10 && stock_b > 0) ||
                      (item_sel == 2'b11 && stock_c > 0);

    always @(*) begin
        next_state    = state;
        dispense_item = 2'b00;
        change_out    = 2'b00;
        out_of_stock  = 1'b0;
        invalid_coin  = 1'b0;

        case (state)
            IDLE: begin
                if (!restock && !cancel) begin
                    if (coin_in == 2'b11)
                        invalid_coin = 1'b1;

                    if ((item_sel == 2'b01 && stock_a == 0) ||
                        (item_sel == 2'b10 && stock_b == 0) ||
                        (item_sel == 2'b11 && stock_c == 0))
                        out_of_stock = 1'b1;

                    if (valid_coin || valid_sel)
                        next_state = ACTIVE;
                end
            end

            ACTIVE: begin
                if (cancel) begin
                    next_state = (balance > 0) ? REFUND : IDLE;
                end else begin
                    if (coin_in == 2'b11)
                        invalid_coin = 1'b1;

                    // Reject coin if bal > 30
                    if ((coin_in == 2'b01 && balance > 25) ||
                        (coin_in == 2'b10 && balance > 20))
                        change_out = coin_in;

                    if ((item_sel == 2'b01 && stock_a == 0) ||
                        (item_sel == 2'b10 && stock_b == 0) ||
                        (item_sel == 2'b11 && stock_c == 0))
                        out_of_stock = 1'b1;

                    // A
                    if ((item_sel == 2'b01 || (item_sel == 2'b00 && saved_item == 2'b01)) &&
                        (stock_a > 0) &&
                        (balance >= 15 || (coin_in == 2'b01 && balance >= 10) || (coin_in == 2'b10 && balance >= 5))) begin
                        dispense_item = 2'b01;
                        if (balance > 15 || (coin_in == 2'b01 && balance > 10) || (coin_in == 2'b10 && balance > 5))
                            next_state = REFUND;
                        else
                            next_state = IDLE;

                    // B 
                    end else if ((item_sel == 2'b10 || (item_sel == 2'b00 && saved_item == 2'b10)) &&
                               (stock_b > 0) &&
                               (balance >= 20 || (coin_in == 2'b01 && balance >= 15) || (coin_in == 2'b10 && balance >= 10))) begin
                        dispense_item = 2'b10;
                        if (balance > 20 || (coin_in == 2'b01 && balance > 15) || (coin_in == 2'b10 && balance > 10))
                            next_state = REFUND;
                        else
                            next_state = IDLE;

                    // C
                    end else if ((item_sel == 2'b11 || (item_sel == 2'b00 && saved_item == 2'b11)) &&
                               (stock_c > 0) &&
                               (balance >= 25 || (coin_in == 2'b01 && balance >= 20) || (coin_in == 2'b10 && balance >= 15))) begin
                        dispense_item = 2'b11;
                        if (balance > 25 || (coin_in == 2'b01 && balance > 20) || (coin_in == 2'b10 && balance > 15))
                            next_state = REFUND;
                        else
                            next_state = IDLE;

                    // 10-cycle timeout
                    end else if (counter == 4'd9 && balance > 0 && !valid_coin && !valid_sel) begin
                        next_state = REFUND;
                    end
                end
            end

            REFUND: begin
                if (change_due >= 10) begin
                    change_out = 2'b10;
                    if (change_due == 10)
                        next_state = IDLE;
                end else if (change_due >= 5) begin
                    change_out = 2'b01;
                    next_state = IDLE;
                end else begin
                    next_state = IDLE;
                end
            end

            default: next_state = IDLE;
        endcase
    end
	 
    always @(posedge clk) begin
        if (!rst_n) begin
            state      <= IDLE;
            balance    <= 0;
            change_due <= 0;
            stock_a    <= 3;
            stock_b    <= 2;
            stock_c    <= 2;
            counter    <= 0;
            saved_item <= 0;
        end else begin
            state <= next_state;

            case (state)
                IDLE: begin
                    if (restock && balance == 0) begin
                        stock_a <= 3;
                        stock_b <= 2;
                        stock_c <= 2;
                    end else if (!cancel) begin
                        if (coin_in == 2'b01)
                            balance <= 5;
                        else if (coin_in == 2'b10)
                            balance <= 10;

                        if (valid_sel)
                            saved_item <= item_sel;

                        counter <= 0;
                    end
                end

                ACTIVE: begin
                    if (cancel) begin
                        change_due <= balance;
                        balance    <= 0;
                        saved_item <= 0;
                        counter    <= 0;
                    end else if (dispense_item == 2'b01) begin
                        stock_a    <= stock_a - 1'b1;
                        balance    <= 0;
                        saved_item <= 0;
                        counter    <= 0;
                        if (coin_in == 2'b01 && balance <= 25)
                            change_due <= (balance + 6'd5) - 6'd15;
                        else if (coin_in == 2'b10 && balance <= 20)
                            change_due <= (balance + 6'd10) - 6'd15;
                        else
                            change_due <= balance - 6'd15;
                    end else if (dispense_item == 2'b10) begin
                        stock_b    <= stock_b - 1'b1;
                        balance    <= 0;
                        saved_item <= 0;
                        counter    <= 0;
                        if (coin_in == 2'b01 && balance <= 25)
                            change_due <= (balance + 6'd5) - 6'd20;
                        else if (coin_in == 2'b10 && balance <= 20)
                            change_due <= (balance + 6'd10) - 6'd20;
                        else
                            change_due <= balance - 6'd20;
                    end else if (dispense_item == 2'b11) begin
                        stock_c    <= stock_c - 1'b1;
                        balance    <= 0;
                        saved_item <= 0;
                        counter    <= 0;
                        if (coin_in == 2'b01 && balance <= 25)
                            change_due <= (balance + 6'd5) - 6'd25;
                        else if (coin_in == 2'b10 && balance <= 20)
                            change_due <= (balance + 6'd10) - 6'd25;
                        else
                            change_due <= balance - 6'd25;
                    end else if (next_state == REFUND) begin
                        change_due <= balance;
                        balance    <= 0;
                        saved_item <= 0;
                        counter    <= 0;
                    end else begin
                        if (coin_in == 2'b01 && balance <= 25)
                            balance <= balance + 6'd5;
                        else if (coin_in == 2'b10 && balance <= 20)
                            balance <= balance + 6'd10;

                        if (valid_sel)
                            saved_item <= item_sel;

                        if (valid_coin || valid_sel)
                            counter <= 0;
                        else if (balance > 0)
                            counter <= counter + 1'b1;
                    end
                end

                REFUND: begin
                    if (change_due >= 10)
                        change_due <= change_due - 6'd10;
                    else if (change_due >= 5)
                        change_due <= change_due - 6'd5;
                end
            endcase
        end
    end

endmodule