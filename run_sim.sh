#!/usr/bin/env bash
set -e
mkdir -p sim
iverilog -g2012 -Wall -o sim/aes_top.vvp \
  rtl/sbox.v \
  rtl/addroundkey.v \
  rtl/subbytes.v \
  rtl/shiftrows.v \
  rtl/mixcolumns.v \
  rtl/key_expansion.v \
  rtl/round.v \
  rtl/controller.v \
  rtl/aes_top.v \
  tb/tb_aes_top.v
cd sim
vvp aes_top.vvp | tee aes_top.log

