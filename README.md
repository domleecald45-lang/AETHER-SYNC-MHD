# AETHER-SYNC-MHD

[![CI](https://github.com/domleecald45-lang/AETHER-SYNC-MHD/actions/workflows/ci.yml/badge.svg)](https://github.com/domleecald45-lang/AETHER-SYNC-MHD/actions/workflows/ci.yml)
[![Release](https://shields.iodomleecald45-lang/AETHER-SYNC-MHD)](https://github.com/domleecald45-lang/AETHER-SYNC-MHD/releases/latest)
[![DOI](https://zenodo.org)](https://doi.org)

Dual-clock Zynq-7000 FPGA and ARM Cortex-R5F propulsion control suite featuring a 50–73 kW PPLM-coupled electrodeless water-propellant MHD operating envelope (`mode_id` `0x04`–`0x06`) and 10 ns hardware crowbar interlocks.

## Operating Envelope (50–73 kW)
- **Electrothermal (`0x04`)**: 428 s Isp | 13.10–19.13 N thrust
- **Dissociated MET (`0x05`)**: 800 s Isp | 7.01–10.24 N thrust
- **Helicon-MHD (`0x06`)**: 1,200 s Isp | 4.41–6.44 N thrust
