SHELL := /bin/sh
MODE ?= full

.PHONY: install minimal linux macos verify uninstall

install:
	./install.sh full

minimal:
	./install.sh minimal

linux:
	./install.sh linux

macos:
	./install.sh macos

verify:
	./verify.sh $(MODE)

uninstall:
	./uninstall.sh
