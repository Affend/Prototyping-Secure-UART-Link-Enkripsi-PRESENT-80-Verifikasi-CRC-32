set ::env(PDN_CFG) /nix/store/r4mv7hbmydkxxlhzivlk0ghb0q6vbahk-librelane-3.0.3/lib/python3.13/site-packages/librelane/scripts/openroad/common/pdn_cfg.tcl
set ::env(STEP_ID) OpenROAD.GeneratePDN
set ::env(TECH_LEF) /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/techlef/sky130_fd_sc_hd__nom.tlef
set ::env(MACRO_LEFS) ""
set ::env(STD_CELL_LIBRARY) sky130_fd_sc_hd
set ::env(VDD_PIN) VPWR
set ::env(GND_PIN) VGND
set ::env(TECH_LEFS) "\"nom_*\" /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/techlef/sky130_fd_sc_hd__nom.tlef \"min_*\" /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/techlef/sky130_fd_sc_hd__min.tlef \"max_*\" /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/techlef/sky130_fd_sc_hd__max.tlef"
set ::env(PRIMARY_GDSII_STREAMOUT_TOOL) magic
set ::env(DEFAULT_CORNER) nom_tt_025C_1v80
set ::env(STA_CORNERS) "nom_tt_025C_1v80 nom_ss_100C_1v60 nom_ff_n40C_1v95 min_tt_025C_1v80 min_ss_100C_1v60 min_ff_n40C_1v95 max_tt_025C_1v80 max_ss_100C_1v60 max_ff_n40C_1v95"
set ::env(RT_MIN_LAYER) met1
set ::env(RT_MAX_LAYER) met5
set ::env(SCL_GROUND_PINS) "VGND VNB"
set ::env(SCL_POWER_PINS) "VPWR VPB"
set ::env(TRISTATE_CELLS) "\"sky130_fd_sc_hd__ebuf*\""
set ::env(FILL_CELLS) "sky130_fd_sc_hd__fill_2 sky130_fd_sc_hd__fill_1"
set ::env(DECAP_CELLS) sky130_fd_sc_hd__decap_3
set ::env(LIB) "\"*_tt_025C_1v80\" /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib \"*_ss_100C_1v60\" /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__ss_100C_1v60.lib \"*_ff_n40C_1v95\" /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/lib/sky130_fd_sc_hd__ff_n40C_1v95.lib"
set ::env(CELL_LEFS) "/tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/lef/sky130_ef_sc_hd.lef /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/lef/sky130_fd_sc_hd.lef"
set ::env(CELL_GDS) /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/gds/sky130_fd_sc_hd.gds
set ::env(CELL_VERILOG_MODELS) "/tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/verilog/primitives.v /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/verilog/sky130_fd_sc_hd.v"
set ::env(CELL_BB_VERILOG_MODELS) "/tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/verilog/sky130_fd_sc_hd__blackbox.v /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/verilog/sky130_fd_sc_hd__blackbox_pp.v"
set ::env(CELL_SPICE_MODELS) "/tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_ef_sc_hd__decap_12.spice /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_ef_sc_hd__decap_20_12.spice /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_ef_sc_hd__decap_40_12.spice /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_ef_sc_hd__decap_60_12.spice /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_ef_sc_hd__decap_80_12.spice /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_ef_sc_hd__fill_12.spice /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_ef_sc_hd__fill_2.spice /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_ef_sc_hd__fill_4.spice /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_ef_sc_hd__fill_8.spice /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/spice/sky130_fd_sc_hd.spice"
set ::env(CELL_CDLS) /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.ref/sky130_fd_sc_hd/cdl/sky130_fd_sc_hd.cdl
set ::env(SYNTH_EXCLUDED_CELL_FILE) /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.tech/openlane/sky130_fd_sc_hd/no_synth.cells
set ::env(PNR_EXCLUDED_CELL_FILE) /tmp/claude-0/s/330037180782/scratchpad/pdk/sky130A/libs.tech/openlane/sky130_fd_sc_hd/drc_exclude.cells
set ::env(OUTPUT_CAP_LOAD) 33.442
set ::env(MAX_FANOUT_CONSTRAINT) 10
set ::env(MAX_TRANSITION_CONSTRAINT) 0.75
set ::env(MAX_CAPACITANCE_CONSTRAINT) 0.2
set ::env(CLOCK_UNCERTAINTY_CONSTRAINT) 0.25
set ::env(CLOCK_TRANSITION_CONSTRAINT) 0.1499999999999999944488848768742172978818416595458984375
set ::env(TIME_DERATING_CONSTRAINT) 5
set ::env(IO_DELAY_CONSTRAINT) 20
set ::env(SYNTH_DRIVING_CELL) sky130_fd_sc_hd__inv_2/Y
set ::env(SYNTH_TIEHI_CELL) sky130_fd_sc_hd__conb_1/HI
set ::env(SYNTH_TIELO_CELL) sky130_fd_sc_hd__conb_1/LO
set ::env(SYNTH_BUFFER_CELL) sky130_fd_sc_hd__buf_2/A/X
set ::env(PLACE_SITE) unithd
set ::env(CELL_PAD_EXCLUDE) "\"sky130_fd_sc_hd__tap*\" \"sky130_fd_sc_hd__decap*\" \"sky130_ef_sc_hd__decap*\" \"sky130_fd_sc_hd__fill*\""
set ::env(DIODE_CELL) sky130_fd_sc_hd__diode_2/DIODE
set ::env(WELLTAP_CELL) sky130_fd_sc_hd__tapvpwrvgnd_1
set ::env(ENDCAP_CELL) sky130_fd_sc_hd__decap_3
set ::env(DESIGN_NAME) slink_top
set ::env(CLOCK_PERIOD) 20
set ::env(CLOCK_PORT) clk
set ::env(EXTRA_EXCLUDED_CELLS) "\"sky130_fd_sc_hd__clkdlybuf*\""
set ::env(FALLBACK_SDC) /nix/store/r4mv7hbmydkxxlhzivlk0ghb0q6vbahk-librelane-3.0.3/lib/python3.13/site-packages/librelane/scripts/base.sdc
set ::env(PAD_EDGE_SPACING) 0
set ::env(SET_RC_VERBOSE) 0
set ::env(LAYERS_RC) "\"*tt*\" \"li1 \\\"res 0.07176 cap 0.0001499\\\" met1 \\\"res 0.0008929 cap 0.000172375\\\" met2 \\\"res 0.0008929 cap 0.000136233\\\" met3 \\\"res 0.0001567 cap 0.000214962\\\" met4 \\\"res 0.0001567 cap 0.000154087\\\" met5 \\\"res 0.00001781 cap 0.000154087\\\"\" \"*ff*\" \"li1 \\\"res 0.050232 cap 0.00010493\\\" met1 \\\"res 0.00062503 cap 0.0001206625\\\" met2 \\\"res 0.00062503 cap 0.0000953631\\\" met3 \\\"res 0.00010969 cap 0.0001504734\\\" met4 \\\"res 0.00010969 cap 0.0001078609\\\" met5 \\\"res 0.000012467 cap 0.0001078609\\\"\" \"*ss*\" \"li1 \\\"res 0.093288 cap 0.00019487\\\" met1 \\\"res 0.00116077 cap 0.0002240875\\\" met2 \\\"res 0.00116077 cap 0.0001771029\\\" met3 \\\"res 0.00020371 cap 0.0002794506\\\" met4 \\\"res 0.00020371 cap 0.0002003131\\\" met5 \\\"res 0.000023153 cap 0.0002003131\\\"\""
set ::env(PDN_CONNECT_MACROS_TO_GRID) 1
set ::env(PDN_ENABLE_GLOBAL_CONNECTIONS) 1
set ::env(DEDUPLICATE_CORNERS) 0
set ::env(PDN_SKIPTRIM) 0
set ::env(PDN_CORE_RING) 0
set ::env(PDN_ENABLE_RAILS) 1
set ::env(PDN_HORIZONTAL_HALO) 10
set ::env(PDN_VERTICAL_HALO) 10
set ::env(PDN_MULTILAYER) 1
set ::env(PDN_RAIL_OFFSET) 0
set ::env(PDN_VWIDTH) 1.6
set ::env(PDN_HWIDTH) 1.6
set ::env(PDN_VSPACING) 1.7
set ::env(PDN_HSPACING) 1.7
set ::env(PDN_VPITCH) 153.6
set ::env(PDN_HPITCH) 153.18
set ::env(PDN_VOFFSET) 16.32
set ::env(PDN_HOFFSET) 16.65
set ::env(PDN_CORE_RING_VWIDTH) 1.6
set ::env(PDN_CORE_RING_HWIDTH) 1.6
set ::env(PDN_CORE_RING_VSPACING) 1.7
set ::env(PDN_CORE_RING_HSPACING) 1.7
set ::env(PDN_CORE_RING_VOFFSET) 6
set ::env(PDN_CORE_RING_HOFFSET) 6
set ::env(PDN_CORE_RING_CONNECT_TO_PADS) 0
set ::env(PDN_CORE_RING_ALLOW_OUT_OF_DIE) 1
set ::env(PDN_RAIL_LAYER) met1
set ::env(PDN_RAIL_WIDTH) 0.48
set ::env(PDN_HORIZONTAL_LAYER) met5
set ::env(PDN_VERTICAL_LAYER) met4
set ::env(PDN_EXTEND_TO) core_ring
set ::env(PDN_ENABLE_PINS) 1
set ::env(CURRENT_ODB) /home/user/Prototyping-Secure-UART-Link-Enkripsi-PRESENT-80-Verifikasi-CRC-32/librelane/runs/RUN_2026-12-29_10-37-28/19-openroad-tapendcapinsertion/slink_top.odb
set ::env(SAVE_ODB) /home/user/Prototyping-Secure-UART-Link-Enkripsi-PRESENT-80-Verifikasi-CRC-32/librelane/runs/RUN_2026-12-29_10-37-28/21-openroad-generatepdn/slink_top.odb
set ::env(SAVE_DEF) /home/user/Prototyping-Secure-UART-Link-Enkripsi-PRESENT-80-Verifikasi-CRC-32/librelane/runs/RUN_2026-12-29_10-37-28/21-openroad-generatepdn/slink_top.def
set ::env(SAVE_SDC) /home/user/Prototyping-Secure-UART-Link-Enkripsi-PRESENT-80-Verifikasi-CRC-32/librelane/runs/RUN_2026-12-29_10-37-28/21-openroad-generatepdn/slink_top.sdc
set ::env(SAVE_NL) /home/user/Prototyping-Secure-UART-Link-Enkripsi-PRESENT-80-Verifikasi-CRC-32/librelane/runs/RUN_2026-12-29_10-37-28/21-openroad-generatepdn/slink_top.nl.v
set ::env(SAVE_PNL) /home/user/Prototyping-Secure-UART-Link-Enkripsi-PRESENT-80-Verifikasi-CRC-32/librelane/runs/RUN_2026-12-29_10-37-28/21-openroad-generatepdn/slink_top.pnl.v
