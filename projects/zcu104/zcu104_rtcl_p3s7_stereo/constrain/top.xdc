################################
# Timing
################################


# cam_clk_p 1250MHz
create_clock -period 1.600 -name {cam_clk_hs_p[0]} -waveform {0.000 0.800} [get_ports {cam_clk_hs_p[0]}]
create_clock -period 1.600 -name {cam_clk_hs_p[1]} -waveform {0.000 0.800} [get_ports {cam_clk_hs_p[1]}]

create_clock -period 3.333 -name in_clk300_p -waveform {0.000 1.666} [get_ports in_clk300_p]

set_clock_groups -asynchronous -group in_clk300_p -group cam_clk_hs_p[0] -group cam_clk_hs_p[1] \
        -group clk_out1_design_1_clk_wiz_0_0 -group clk_out2_design_1_clk_wiz_0_0 \
        -group clk_out3_design_1_clk_wiz_0_0 -group u_design_1/clk_wiz_0/inst/clk_in1 \
        -group gen_mipi_rx[0].rxbyteclkhs -group gen_mipi_rx[1].rxbyteclkhs


################################
# Pin assignments
################################

# 300MHz 基板で終端
set_property PACKAGE_PIN AH18 [get_ports in_clk300_p]
set_property PACKAGE_PIN AH17 [get_ports in_clk300_n]
set_property IOSTANDARD DIFF_HSTL_I_12 [get_ports in_clk300_p]


# MIPI(CH-A)
# set_property PACKAGE_PIN E18 [get_ports {cam_clk_lp_p[0]}]
# set_property PACKAGE_PIN E17 [get_ports {cam_clk_lp_n[0]}]
# set_property PACKAGE_PIN K19 [get_ports {cam_data_lp_p[0][0]}]
# set_property PACKAGE_PIN K18 [get_ports {cam_data_lp_n[0][0]}]
# set_property PACKAGE_PIN G18 [get_ports {cam_data_lp_p[0][1]}]
# set_property PACKAGE_PIN F18 [get_ports {cam_data_lp_n[0][1]}]
# set_property PACKAGE_PIN H18 [get_ports {cam_clk_hs_p[0]}]
# set_property PACKAGE_PIN H17 [get_ports {cam_clk_hs_n[0]}]
# set_property PACKAGE_PIN L15 [get_ports {cam_data_hs_p[0][0]}]
# set_property PACKAGE_PIN K15 [get_ports {cam_data_hs_n[0][0]}]
# set_property PACKAGE_PIN H19 [get_ports {cam_data_hs_p[0][1]}]
# set_property PACKAGE_PIN G19 [get_ports {cam_data_hs_n[0][1]}]
# set_property PACKAGE_PIN J15 [get_ports {cam_gpio[0]}]

# MIPI(CH-B)
set_property PACKAGE_PIN H16 [get_ports {cam_clk_lp_p[0]}]
set_property PACKAGE_PIN G16 [get_ports {cam_clk_lp_n[0]}]
set_property PACKAGE_PIN G15 [get_ports {cam_data_lp_p[0][0]}]
set_property PACKAGE_PIN F15 [get_ports {cam_data_lp_n[0][0]}]
set_property PACKAGE_PIN K17 [get_ports {cam_data_lp_p[0][1]}]
set_property PACKAGE_PIN J17 [get_ports {cam_data_lp_n[0][1]}]
set_property PACKAGE_PIN F17 [get_ports {cam_clk_hs_p[0]}]
set_property PACKAGE_PIN F16 [get_ports {cam_clk_hs_n[0]}]
set_property PACKAGE_PIN L20 [get_ports {cam_data_hs_p[0][0]}]
set_property PACKAGE_PIN K20 [get_ports {cam_data_hs_n[0][0]}]
set_property PACKAGE_PIN L17 [get_ports {cam_data_hs_p[0][1]}]
set_property PACKAGE_PIN L16 [get_ports {cam_data_hs_n[0][1]}]
set_property PACKAGE_PIN A13 [get_ports {cam_gpio[0]}]

# MIPI(CH-C)
set_property PACKAGE_PIN H13 [get_ports {cam_clk_lp_p[1]}]
set_property PACKAGE_PIN H12 [get_ports {cam_clk_lp_n[1]}]
set_property PACKAGE_PIN C7  [get_ports {cam_data_lp_p[1][0]}]
set_property PACKAGE_PIN C6  [get_ports {cam_data_lp_n[1][0]}]
set_property PACKAGE_PIN B6  [get_ports {cam_data_lp_p[1][1]}]
set_property PACKAGE_PIN A6  [get_ports {cam_data_lp_n[1][1]}]
set_property PACKAGE_PIN F11 [get_ports {cam_clk_hs_p[1]}]
set_property PACKAGE_PIN E10 [get_ports {cam_clk_hs_n[1]}]
set_property PACKAGE_PIN F12 [get_ports {cam_data_hs_p[1][0]}]
set_property PACKAGE_PIN E12 [get_ports {cam_data_hs_n[1][0]}]
set_property PACKAGE_PIN D12 [get_ports {cam_data_hs_p[1][1]}]
set_property PACKAGE_PIN C11 [get_ports {cam_data_hs_n[1][1]}]
set_property PACKAGE_PIN A12 [get_ports {cam_gpio[1]}]

# MIPI(Common)
set_property PACKAGE_PIN J16 [get_ports cam_pwup]
set_property PACKAGE_PIN C13 [get_ports cam_gpio0_oe_n]
set_property PACKAGE_PIN C16 [get_ports cam_gpio0_dir]


set_property IOSTANDARD LVCMOS18 [get_ports {cam_clk_lp_n[0]}]
set_property IOSTANDARD LVCMOS18 [get_ports {cam_clk_lp_p[0]}]
set_property IOSTANDARD LVCMOS18 [get_ports {cam_data_lp_n[0][1]}]
set_property IOSTANDARD LVCMOS18 [get_ports {cam_data_lp_n[0][0]}]
set_property IOSTANDARD LVCMOS18 [get_ports {cam_data_lp_p[0][1]}]
set_property IOSTANDARD LVCMOS18 [get_ports {cam_data_lp_p[0][0]}]
set_property IOSTANDARD LVDS [get_ports {cam_clk_hs_p[0]}]
set_property IOSTANDARD LVDS [get_ports {cam_data_hs_p[0][1]}]
set_property IOSTANDARD LVDS [get_ports {cam_data_hs_p[0][0]}]
set_property DIFF_TERM_ADV TERM_100 [get_ports {cam_clk_hs_p[0]}]
set_property DIFF_TERM_ADV TERM_100 [get_ports {cam_data_hs_p[0][1]}]
set_property DIFF_TERM_ADV TERM_100 [get_ports {cam_data_hs_p[0][0]}]
set_property IOSTANDARD LVCMOS18 [get_ports {cam_gpio[0]}]

set_property IOSTANDARD LVCMOS18 [get_ports {cam_clk_lp_n[1]}]
set_property IOSTANDARD LVCMOS18 [get_ports {cam_clk_lp_p[1]}]
set_property IOSTANDARD LVCMOS18 [get_ports {cam_data_lp_n[1][1]}]
set_property IOSTANDARD LVCMOS18 [get_ports {cam_data_lp_n[1][0]}]
set_property IOSTANDARD LVCMOS18 [get_ports {cam_data_lp_p[1][1]}]
set_property IOSTANDARD LVCMOS18 [get_ports {cam_data_lp_p[1][0]}]
set_property IOSTANDARD LVDS [get_ports {cam_clk_hs_p[1]}]
set_property IOSTANDARD LVDS [get_ports {cam_data_hs_p[1][1]}]
set_property IOSTANDARD LVDS [get_ports {cam_data_hs_p[1][0]}]
set_property DIFF_TERM_ADV TERM_100 [get_ports {cam_clk_hs_p[1]}]
set_property DIFF_TERM_ADV TERM_100 [get_ports {cam_data_hs_p[1][1]}]
set_property DIFF_TERM_ADV TERM_100 [get_ports {cam_data_hs_p[1][0]}]
set_property IOSTANDARD LVCMOS18 [get_ports {cam_gpio[1]}]

set_property IOSTANDARD LVCMOS18 [get_ports cam_pwup]
set_property IOSTANDARD LVCMOS18 [get_ports cam_gpio0_oe_n]
set_property IOSTANDARD LVCMOS18 [get_ports cam_gpio0_dir]


# LED
set_property PACKAGE_PIN D5 [get_ports {led[0]}]
set_property PACKAGE_PIN D6 [get_ports {led[1]}]
set_property PACKAGE_PIN A5 [get_ports {led[2]}]
set_property PACKAGE_PIN B5 [get_ports {led[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {led[3]}]

# PUSH SWITCH
set_property PACKAGE_PIN B4 [get_ports {push_sw[0]}]
set_property PACKAGE_PIN C4 [get_ports {push_sw[1]}]
set_property PACKAGE_PIN B3 [get_ports {push_sw[2]}]
set_property PACKAGE_PIN C3 [get_ports {push_sw[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {push_sw[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {push_sw[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {push_sw[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {push_sw[3]}]

# DIP SWITCH
set_property PACKAGE_PIN E4 [get_ports {dip_sw[0]}]
set_property PACKAGE_PIN D4 [get_ports {dip_sw[1]}]
set_property PACKAGE_PIN F5 [get_ports {dip_sw[2]}]
set_property PACKAGE_PIN F4 [get_ports {dip_sw[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {dip_sw[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {dip_sw[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {dip_sw[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {dip_sw[3]}]

