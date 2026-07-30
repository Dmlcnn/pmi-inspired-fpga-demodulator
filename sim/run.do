transcript on
if {[file exists work]} {
    vdel -lib work -all
}
vlib work
vmap work work
vcom ../src/spectral_stokes_demod.vhd
vcom tb_spectral_stokes_demod.vhd
vsim work.tb_spectral_stokes_demod
add wave -radix unsigned sim:/tb_spectral_stokes_demod/sample_in
add wave sim:/tb_spectral_stokes_demod/dut/state_idx
add wave sim:/tb_spectral_stokes_demod/spectral_idx
add wave -radix unsigned sim:/tb_spectral_stokes_demod/stokes_i
add wave -radix decimal sim:/tb_spectral_stokes_demod/stokes_q
add wave -radix decimal sim:/tb_spectral_stokes_demod/stokes_u
add wave -radix decimal sim:/tb_spectral_stokes_demod/stokes_v
add wave sim:/tb_spectral_stokes_demod/result_valid
add wave sim:/tb_spectral_stokes_demod/frame_valid
run 1 us
wave zoom full
