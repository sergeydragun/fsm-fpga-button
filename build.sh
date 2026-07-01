#!/bin/bash

set -e

PROJECT=$(basename "$PWD")

SRC=$(find . -maxdepth 1 \( -name "*.sv" -o -name "*.v" \) | head -n1)

TOP="buttonSFM"

echo "Source: $SRC"
echo "Top module: $TOP"
echo "Output prefix: $PROJECT"

yosys -p "
    read_verilog -sv $SRC
    synth_ice40 -top $TOP -json ${PROJECT}.json
"

nextpnr-ice40 \
    --up5k \
    --package sg48 \
    --json "${PROJECT}.json" \
    --pcf icebreaker.pcf \
    --asc "${PROJECT}.asc"

icepack "${PROJECT}.asc" "${PROJECT}.bin"