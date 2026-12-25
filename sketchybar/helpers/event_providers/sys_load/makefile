bin/sys_load: sys_load.c ../cpu_load/cpu.h ../network_load/network.h ../sketchybar.h | bin
	clang -std=c99 -O3 $< -o $@ -framework IOKit -framework CoreFoundation

bin:
	mkdir bin
