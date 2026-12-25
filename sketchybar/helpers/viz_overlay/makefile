all: bin/viz_overlay

bin/viz_overlay: viz_overlay.swift
	mkdir -p bin
	swiftc -O viz_overlay.swift -o bin/viz_overlay -framework AppKit -framework QuartzCore

clean:
	rm -rf bin
