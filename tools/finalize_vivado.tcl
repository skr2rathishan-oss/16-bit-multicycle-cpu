# Finalize the existing routed Nexys A7-100T design without modifying the GUI project.
set checkpoint {C:/Users/Rathishan/Desktop/Desktop/Git/HDL/RTL Project/RTL Project.runs/impl_1/fpga_top_routed.dcp}
set output_dir {C:/Users/Rathishan/Desktop/Desktop/Git/HDL_Projrct/output/vivado}
file mkdir $output_dir
open_checkpoint $checkpoint
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
report_drc -file "$output_dir/drc_final.rpt"
report_utilization -file "$output_dir/utilization_final.rpt"
report_timing_summary -report_unconstrained -file "$output_dir/timing_final.rpt"
write_bitstream -force "$output_dir/fpga_top.bit"
puts "FINAL_BITSTREAM_CREATED $output_dir/fpga_top.bit"
exit
