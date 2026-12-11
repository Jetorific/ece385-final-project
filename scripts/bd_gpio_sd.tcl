# Repurpose gpio_midi channel 2 (was the 1-bit MIDI toggle) as the SD loader control port.
#   bit 0 (output from MicroBlaze): SD loader reset, active high (0 at power-up, so the load starts on its own)
#   bit 1 (input to MicroBlaze):    SD loader done (ram_init_done)
# Run in the Vivado Tcl console with the paperSynthesis project open:
#   source <repo>/scripts/bd_gpio_sd.tcl

open_bd_design [get_files mb_block.bd]

delete_bd_objs [get_bd_intf_nets gpio_midi_GPIO2] [get_bd_intf_ports gpio_midi_toggle]

set_property -dict [list \
    CONFIG.C_IS_DUAL {1} \
    CONFIG.C_GPIO2_WIDTH {2} \
    CONFIG.C_ALL_OUTPUTS_2 {0} \
    CONFIG.C_ALL_INPUTS_2 {0} \
    CONFIG.C_TRI_DEFAULT_2 {0xFFFFFFFE} \
    CONFIG.C_DOUT_DEFAULT_2 {0x00000000} \
] [get_bd_cells gpio_midi]

create_bd_intf_port -mode Master -vlnv xilinx.com:interface:gpio_rtl:1.0 gpio_sd
connect_bd_intf_net [get_bd_intf_pins gpio_midi/GPIO2] [get_bd_intf_ports gpio_sd]

validate_bd_design
save_bd_design
