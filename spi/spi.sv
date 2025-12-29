module spi_host #(
    parameter DATA_WIDTH = 32,
    parameter USER_WIDTH = 4
) (
    input                      aclk,
    input                      resetn,
    input                      s_axis_spi_tvalid,
    output                     s_axis_spi_tready,
    input [DATA_WIDTH-1:0):0]  s_axis_spi_tdata,
    input [(DATA_WIDTH/4)-1:0] s_axis_spi_tkeep,
    input [(USER_WIDTH)-1:0]   s_axis_spi_tuser,
    input                      s_axis_spi_tlast,

    output                     spi_sck,
    output                     spi_mosi,
    output                     spi_ss
);

logic s_axis_transfer;
assign s_axis_transfer = s_axis_spi_tvalid && s_axis_spi_tready;

logic [$clog2(DATA_WIDTH)-1:0] shift_count;

// state definitions
enum int unsigned {
    STATE_RESET, // reset
    STATE_IDLE, // wait for a word on the AXI stream
    STATE_SEND // send the last received word over SPI
} state, next_state;

// state transition
always_ff @(posedge aclk) begin
    if (~resetn) begin
        state <= STATE_RESET;
    end else begin
        state <= next_state;
    end
end

// state table
always_comb begin
    // default
    next_state = STATE_RESET;
    case (state)
        STATE_RESET: next_state = STATE_IDLE;
        STATE_IDLE: begin
            if (s_axis_tvalid)
                next_state = STATE_SEND;
            else
                next_state = STATE_IDLE;
        end
        STATE_SEND: begin
            if (shift_count == DATA_WIDTH)
                next_state = STATE_IDLE;
            else
                next_state = STATE_SEND;
        end
    endcase
end

// state outputs
always_comb begin
    // defaults
    
    case (state)
        
    endcase
end

// serializer
// we need to convert the parallel AXI stream to a serial stream and send it over MOSI
// if we're in SEND:
// MOSI is the LSB of the shifted word
// SCK is the input clock
// SS is zero
// otherwise, 
// MOSI is one
// SCK is one
// SS is one
// transition from SEND to IDLE once we send the whole word

endmodule
