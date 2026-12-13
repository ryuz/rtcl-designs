



connect_debug_port u_ila_0/probe0 [get_nets [list {u_fmc_pcam_rx/mon_data_out[1]_5[0]} {u_fmc_pcam_rx/mon_data_out[1]_5[1]} {u_fmc_pcam_rx/mon_data_out[1]_5[2]} {u_fmc_pcam_rx/mon_data_out[1]_5[3]} {u_fmc_pcam_rx/mon_data_out[1]_5[4]} {u_fmc_pcam_rx/mon_data_out[1]_5[5]} {u_fmc_pcam_rx/mon_data_out[1]_5[6]} {u_fmc_pcam_rx/mon_data_out[1]_5[7]}]]
connect_debug_port u_ila_0/probe1 [get_nets [list {u_fmc_pcam_rx/mon_data_out[0]_6[0]} {u_fmc_pcam_rx/mon_data_out[0]_6[1]} {u_fmc_pcam_rx/mon_data_out[0]_6[2]} {u_fmc_pcam_rx/mon_data_out[0]_6[3]} {u_fmc_pcam_rx/mon_data_out[0]_6[4]} {u_fmc_pcam_rx/mon_data_out[0]_6[5]} {u_fmc_pcam_rx/mon_data_out[0]_6[6]} {u_fmc_pcam_rx/mon_data_out[0]_6[7]}]]


connect_debug_port u_ila_0/probe0 [get_nets [list {u_fmc_pcam_rx/mon_data_out[1]_11[0]} {u_fmc_pcam_rx/mon_data_out[1]_11[1]} {u_fmc_pcam_rx/mon_data_out[1]_11[2]} {u_fmc_pcam_rx/mon_data_out[1]_11[3]} {u_fmc_pcam_rx/mon_data_out[1]_11[4]} {u_fmc_pcam_rx/mon_data_out[1]_11[5]} {u_fmc_pcam_rx/mon_data_out[1]_11[6]} {u_fmc_pcam_rx/mon_data_out[1]_11[7]}]]
connect_debug_port u_ila_0/probe1 [get_nets [list {u_fmc_pcam_rx/mon_data_serdes[0]_10[0]} {u_fmc_pcam_rx/mon_data_serdes[0]_10[1]} {u_fmc_pcam_rx/mon_data_serdes[0]_10[2]} {u_fmc_pcam_rx/mon_data_serdes[0]_10[3]} {u_fmc_pcam_rx/mon_data_serdes[0]_10[4]} {u_fmc_pcam_rx/mon_data_serdes[0]_10[5]} {u_fmc_pcam_rx/mon_data_serdes[0]_10[6]} {u_fmc_pcam_rx/mon_data_serdes[0]_10[7]}]]
connect_debug_port u_ila_0/probe3 [get_nets [list {u_fmc_pcam_rx/mon_state[0]} {u_fmc_pcam_rx/mon_state[1]}]]
connect_debug_port u_ila_0/probe4 [get_nets [list {u_fmc_pcam_rx/mon_position[0]_14[0]} {u_fmc_pcam_rx/mon_position[0]_14[1]} {u_fmc_pcam_rx/mon_position[0]_14[2]}]]
connect_debug_port u_ila_0/probe7 [get_nets [list {u_fmc_pcam_rx/mon_position[1]_13[0]} {u_fmc_pcam_rx/mon_position[1]_13[1]} {u_fmc_pcam_rx/mon_position[1]_13[2]}]]
connect_debug_port u_ila_0/probe9 [get_nets [list {u_fmc_pcam_rx/mon_data_serdes[1]_9[0]} {u_fmc_pcam_rx/mon_data_serdes[1]_9[1]} {u_fmc_pcam_rx/mon_data_serdes[1]_9[2]} {u_fmc_pcam_rx/mon_data_serdes[1]_9[3]} {u_fmc_pcam_rx/mon_data_serdes[1]_9[4]} {u_fmc_pcam_rx/mon_data_serdes[1]_9[5]} {u_fmc_pcam_rx/mon_data_serdes[1]_9[6]} {u_fmc_pcam_rx/mon_data_serdes[1]_9[7]}]]
connect_debug_port u_ila_0/probe10 [get_nets [list {u_fmc_pcam_rx/mon_data_out[0]_12[0]} {u_fmc_pcam_rx/mon_data_out[0]_12[1]} {u_fmc_pcam_rx/mon_data_out[0]_12[2]} {u_fmc_pcam_rx/mon_data_out[0]_12[3]} {u_fmc_pcam_rx/mon_data_out[0]_12[4]} {u_fmc_pcam_rx/mon_data_out[0]_12[5]} {u_fmc_pcam_rx/mon_data_out[0]_12[6]} {u_fmc_pcam_rx/mon_data_out[0]_12[7]}]]
connect_debug_port u_ila_1/clk [get_nets [list u_fmc_pcam_rx/u_bufgce_div_n_0]]
connect_debug_port u_ila_1/probe0 [get_nets [list {u_fmc_pcam_rx/rxdatahs[0]} {u_fmc_pcam_rx/rxdatahs[1]} {u_fmc_pcam_rx/rxdatahs[2]} {u_fmc_pcam_rx/rxdatahs[3]} {u_fmc_pcam_rx/rxdatahs[4]} {u_fmc_pcam_rx/rxdatahs[5]} {u_fmc_pcam_rx/rxdatahs[6]} {u_fmc_pcam_rx/rxdatahs[7]}]]
connect_debug_port u_ila_1/probe1 [get_nets [list u_fmc_pcam_rx/rxvalidhs]]

create_debug_core u_ila_0 ila
set_property ALL_PROBE_SAME_MU true [get_debug_cores u_ila_0]
set_property ALL_PROBE_SAME_MU_CNT 1 [get_debug_cores u_ila_0]
set_property C_ADV_TRIGGER false [get_debug_cores u_ila_0]
set_property C_DATA_DEPTH 1024 [get_debug_cores u_ila_0]
set_property C_EN_STRG_QUAL false [get_debug_cores u_ila_0]
set_property C_INPUT_PIPE_STAGES 0 [get_debug_cores u_ila_0]
set_property C_TRIGIN_EN false [get_debug_cores u_ila_0]
set_property C_TRIGOUT_EN false [get_debug_cores u_ila_0]
set_property port_width 1 [get_debug_ports u_ila_0/clk]
connect_debug_port u_ila_0/clk [get_nets [list u_design_1/clk_wiz_0/inst/clk_out2]]
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe0]
set_property port_width 8 [get_debug_ports u_ila_0/probe0]
connect_debug_port u_ila_0/probe0 [get_nets [list {u_fmc_pcam_rx/mon_data_serdes[1][0]} {u_fmc_pcam_rx/mon_data_serdes[1][1]} {u_fmc_pcam_rx/mon_data_serdes[1][2]} {u_fmc_pcam_rx/mon_data_serdes[1][3]} {u_fmc_pcam_rx/mon_data_serdes[1][4]} {u_fmc_pcam_rx/mon_data_serdes[1][5]} {u_fmc_pcam_rx/mon_data_serdes[1][6]} {u_fmc_pcam_rx/mon_data_serdes[1][7]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe1]
set_property port_width 8 [get_debug_ports u_ila_0/probe1]
connect_debug_port u_ila_0/probe1 [get_nets [list {u_fmc_pcam_rx/mon_data_serdes[0][0]} {u_fmc_pcam_rx/mon_data_serdes[0][1]} {u_fmc_pcam_rx/mon_data_serdes[0][2]} {u_fmc_pcam_rx/mon_data_serdes[0][3]} {u_fmc_pcam_rx/mon_data_serdes[0][4]} {u_fmc_pcam_rx/mon_data_serdes[0][5]} {u_fmc_pcam_rx/mon_data_serdes[0][6]} {u_fmc_pcam_rx/mon_data_serdes[0][7]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe2]
set_property port_width 2 [get_debug_ports u_ila_0/probe2]
connect_debug_port u_ila_0/probe2 [get_nets [list {u_fmc_pcam_rx/mon_data_lp_p[0]} {u_fmc_pcam_rx/mon_data_lp_p[1]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe3]
set_property port_width 2 [get_debug_ports u_ila_0/probe3]
connect_debug_port u_ila_0/probe3 [get_nets [list {u_fmc_pcam_rx/mon_data_lp_n[0]} {u_fmc_pcam_rx/mon_data_lp_n[1]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe4]
set_property port_width 2 [get_debug_ports u_ila_0/probe4]
connect_debug_port u_ila_0/probe4 [get_nets [list {u_fmc_pcam_rx/dbg_data_lp_n[0]} {u_fmc_pcam_rx/dbg_data_lp_n[1]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe5]
set_property port_width 2 [get_debug_ports u_ila_0/probe5]
connect_debug_port u_ila_0/probe5 [get_nets [list {u_fmc_pcam_rx/dbg_data_lp_p[0]} {u_fmc_pcam_rx/dbg_data_lp_p[1]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe6]
set_property port_width 1 [get_debug_ports u_ila_0/probe6]
connect_debug_port u_ila_0/probe6 [get_nets [list u_fmc_pcam_rx/dbg_clk_lp_n]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe7]
set_property port_width 1 [get_debug_ports u_ila_0/probe7]
connect_debug_port u_ila_0/probe7 [get_nets [list u_fmc_pcam_rx/dbg_clk_lp_p]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe8]
set_property port_width 1 [get_debug_ports u_ila_0/probe8]
connect_debug_port u_ila_0/probe8 [get_nets [list u_fmc_pcam_rx/mon_clk_lp_n]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe9]
set_property port_width 1 [get_debug_ports u_ila_0/probe9]
connect_debug_port u_ila_0/probe9 [get_nets [list u_fmc_pcam_rx/mon_clk_lp_p]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe10]
set_property port_width 1 [get_debug_ports u_ila_0/probe10]
connect_debug_port u_ila_0/probe10 [get_nets [list u_fmc_pcam_rx/mon_valid]]
create_debug_core u_ila_1 ila
set_property ALL_PROBE_SAME_MU true [get_debug_cores u_ila_1]
set_property ALL_PROBE_SAME_MU_CNT 1 [get_debug_cores u_ila_1]
set_property C_ADV_TRIGGER false [get_debug_cores u_ila_1]
set_property C_DATA_DEPTH 1024 [get_debug_cores u_ila_1]
set_property C_EN_STRG_QUAL false [get_debug_cores u_ila_1]
set_property C_INPUT_PIPE_STAGES 0 [get_debug_cores u_ila_1]
set_property C_TRIGIN_EN false [get_debug_cores u_ila_1]
set_property C_TRIGOUT_EN false [get_debug_cores u_ila_1]
set_property port_width 1 [get_debug_ports u_ila_1/clk]
connect_debug_port u_ila_1/clk [get_nets [list u_fmc_pcam_rx/rxbyteclkhs]]
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_1/probe0]
set_property port_width 8 [get_debug_ports u_ila_1/probe0]
connect_debug_port u_ila_1/probe0 [get_nets [list {rxdatahs[0][0]} {rxdatahs[0][1]} {rxdatahs[0][2]} {rxdatahs[0][3]} {rxdatahs[0][4]} {rxdatahs[0][5]} {rxdatahs[0][6]} {rxdatahs[0][7]}]]
create_debug_port u_ila_1 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_1/probe1]
set_property port_width 2 [get_debug_ports u_ila_1/probe1]
connect_debug_port u_ila_1/probe1 [get_nets [list {rxvalidhs[0]} {rxvalidhs[1]}]]
create_debug_port u_ila_1 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_1/probe2]
set_property port_width 8 [get_debug_ports u_ila_1/probe2]
connect_debug_port u_ila_1/probe2 [get_nets [list {rxdatahs[1][0]} {rxdatahs[1][1]} {rxdatahs[1][2]} {rxdatahs[1][3]} {rxdatahs[1][4]} {rxdatahs[1][5]} {rxdatahs[1][6]} {rxdatahs[1][7]}]]
set_property C_CLK_INPUT_FREQ_HZ 300000000 [get_debug_cores dbg_hub]
set_property C_ENABLE_CLK_DIVIDER false [get_debug_cores dbg_hub]
set_property C_USER_SCAN_CHAIN 1 [get_debug_cores dbg_hub]
connect_debug_port dbg_hub/clk [get_nets [list u_design_1/clk_wiz_0/inst/clk_out2]]
