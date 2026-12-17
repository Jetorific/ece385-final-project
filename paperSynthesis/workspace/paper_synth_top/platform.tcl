# 
# Usage: To re-create this platform project launch xsct with below options.
# xsct X:\Xilinx\VivadoProjects\final-project\paperSynthesis\workspace\paper_synth_top\platform.tcl
# 
# OR launch xsct and run below command.
# source X:\Xilinx\VivadoProjects\final-project\paperSynthesis\workspace\paper_synth_top\platform.tcl
# 
# To create the platform in a different location, modify the -out option of "platform create" command.
# -out option specifies the output directory of the platform project.

platform create -name {paper_synth_top}\
-hw {X:\Xilinx\VivadoProjects\final-project\paperSynthesis\paper_synth_top.xsa}\
-out {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/workspace}

platform write
domain create -name {standalone_microblaze_0} -display-name {standalone_microblaze_0} -os {standalone} -proc {microblaze_0} -runtime {cpp} -arch {32-bit} -support-app {hello_world}
platform generate -domains 
platform active {paper_synth_top}
platform generate -quick
platform clean
platform generate
platform active {paper_synth_top}
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform generate
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform active {paper_synth_top}
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform generate
platform active {paper_synth_top}
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform generate
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform generate
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform generate
platform active {paper_synth_top}
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform clean
platform generate
platform clean
platform generate
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform generate
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform generate
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform generate -domains 
platform clean
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform generate
platform active {paper_synth_top}
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform generate
platform config -updatehw {C:/Users/jettr/Downloads/paper_synth_top.xsa}
platform clean
platform generate
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform generate
platform active {paper_synth_top}
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform clean
platform generate
platform active {paper_synth_top}
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform clean
platform generate
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform generate
platform config -updatehw {C:/Users/jettr/Downloads/paper_synth_top (1).xsa}
platform clean
platform generate
platform active {paper_synth_top}
platform config -updatehw {X:/Xilinx/VivadoProjects/final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform clean
platform generate
platform create -name {paper_synth_top}\
-hw {C:\Users\bauer\Documents\VivadoProjects\ece385-final-project\paperSynthesis\paper_synth_top.xsa}\
-out {C:/Users/bauer/Documents/VivadoProjects/ece385-final-project/paperSynthesis/workspace}

platform write
domain create -name {standalone_microblaze_0} -display-name {standalone_microblaze_0} -os {standalone} -proc {microblaze_0} -runtime {cpp} -arch {32-bit} -support-app {hello_world}
platform generate -domains 
platform active {paper_synth_top}
platform generate -quick
platform clean
platform config -updatehw {C:/Users/bauer/Documents/VivadoProjects/ece385-final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform generate
platform config -updatehw {C:/Users/bauer/Documents/VivadoProjects/ece385-final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform generate
platform active {paper_synth_top}
platform config -updatehw {C:/Users/bauer/Documents/VivadoProjects/ece385-final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform clean
platform clean
platform generate
platform config -updatehw {C:/Users/bauer/Documents/VivadoProjects/ece385-final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform generate
platform config -updatehw {C:/Users/bauer/Documents/VivadoProjects/ece385-final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform generate
platform config -updatehw {C:/Users/bauer/Documents/VivadoProjects/ece385-final-project/paperSynthesis/paper_synth_top.xsa}
platform generate -domains 
platform clean
platform generate
platform config -updatehw {C:/Users/bauer/Documents/VivadoProjects/ece385-final-project/paperSynthesis/paper_synth_top.xsa}
platform clean
platform generate
platform active {paper_synth_top}
platform config -updatehw {C:/Users/bauer/Documents/VivadoProjects/ece385-final-project/paperSynthesis/paper_synth_top.xsa}
platform generate -domains 
