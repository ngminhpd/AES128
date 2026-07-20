#!/bin/bash

# ==============================
# AES128 Innovus Final Launcher
# ==============================

export CDS_LIC_FILE=20030@localhost
export LM_LICENSE_FILE=20030@localhost

export CDS_ROOT=$HOME/cadence/installs/INNOVUS201

export PATH=$CDS_ROOT/bin:$CDS_ROOT/tools.lnx86/bin:$PATH

cd ~/Desktop/AES128

echo "======================================"
echo " AES128 INNOVUS FINAL"
echo " License: $CDS_LIC_FILE"
echo " Database:"
echo " innovus/db/aes_top_final.enc"
echo "======================================"

innovus \
-log innovus/innovus_final_open.log \
-init innovus/load_final.tcl
