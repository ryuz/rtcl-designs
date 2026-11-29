// ---------------------------------------------------------------------------
//  Real-time Computing Lab
//
//  Copyright (C) 2026 Ryuji Fuchikami. All Rights Reserved.
//  https://rtc-lab.com/
// ---------------------------------------------------------------------------


`timescale 1ns / 1ps
`default_nettype none


module dphy_rx_lane
        (
            input   var logic           clk         ,

            input   var logic           data_lp_p   ,
            input   var logic           data_lp_n   ,
            input   var logic   [7:0]   data_hs     ,

            output  var logic   [7:0]   rxdatahs    ,
            output  var logic           rxvalidhs
        );


    typedef enum logic [1:0] {
        LP_11   ,
        LP_01   ,
        HS_SYNC ,
        HS_ACT
    } state_t;

    state_t             state   ;
    logic   [4:0]       counter ;
    logic   [15:0]      data_buf;
    logic   [2:0]       position;

    // Clock domain crossing for LP signals
    (* ASYNC_REG = "TRUE" *)  logic     ff0_data_lp_p, ff0_data_lp_n;
    (* ASYNC_REG = "TRUE" *)  logic     ff1_data_lp_p, ff1_data_lp_n;
    (* ASYNC_REG = "TRUE" *)  logic     ff2_data_lp_p, ff2_data_lp_n;
    always_ff @(posedge clk) begin
        ff0_data_lp_p <= data_lp_p;
        ff0_data_lp_n <= data_lp_n;
        ff1_data_lp_p <= ff0_data_lp_p;
        ff1_data_lp_n <= ff0_data_lp_n;
        ff2_data_lp_p <= ff1_data_lp_p;
        ff2_data_lp_n <= ff1_data_lp_n;
    end

    always_ff @(posedge clk) begin
        rxdatahs <= data_buf[4'(position) +: 8];
        data_buf <= {data_hs, data_buf[15:8]};

        case ( {ff2_data_lp_p, ff2_data_lp_n} )
        2'b11:
            begin
                state     <= LP_11;
                rxvalidhs <= 1'b0;
            end

        2'b01:
            begin
                if ( state == LP_11 ) begin
                    state   <= LP_01;
                end
                rxvalidhs <= 1'b0;
            end

        2'b00:
            begin
                rxvalidhs <= 1'b0;
                case ( state )
                LP_01:
                    begin
                        state   <= HS_SYNC  ;
                        counter <= 5'd20    ;
                    end

                HS_SYNC:
                    begin
                        if ( counter == 0 ) begin
                            for ( int i = 0; i < 8; i++  ) begin
                                if ( data_buf[i +: 8] == 8'hb8 ) begin
                                    state    <= HS_ACT  ;
                                    rxdatahs <= 8'hb8   ;
                                    position <= 3'(i)   ;
                                end
                            end
                        end
                        else begin
                            counter <= counter - 1;
                        end
                    end
                
                HS_ACT:
                    begin
                        rxvalidhs <= 1'b1;
                    end

                default:
                    begin
                        state <= LP_11;
                    end
                endcase
            end

        default:
            begin
                state     <= LP_11;
                rxvalidhs <= 1'b0;
            end
        endcase
    end

endmodule

`default_nettype wire
