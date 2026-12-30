# AETHER-SYNC-MHD

[![CI](https://github.com/domleecald45-lang/AETHER-SYNC-MHD/actions/workflows/ci.yml/badge.svg)](https://github.com/domleecald45-lang/AETHER-SYNC-MHD/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/domleecald45-lang/AETHER-SYNC-MHD)](https://github.com/domleecald45-lang/AETHER-SYNC-MHD/releases/latest)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25810521.svg)](https://doi.org/10.5281/zenodo.25810521)

Dual-clock Zynq-7000 FPGA and ARM Cortex-R5F propulsion control suite featuring a 50–73 kW PPLM-coupled electrodeless water-propellant MHD operating envelope (`mode_id` `0x04`–`0x06`) and 10 ns hardware crowbar interlocks.

## Operating Envelope (50–73 kW)
- **Electrothermal (`0x04`)**: 428 s Isp | 13.10–19.13 N thrust | 3.120–4.555 g/s
- **Dissociated MET (`0x05`)**: 800 s Isp | 7.01–10.24 N thrust | 0.893–1.304 g/s
- **Helicon-MHD (`0x06`)**: 1,200 s Isp | 4.41–6.44 N thrust | 0.374–0.546 g/s

## AXI4-Lite Slave Register Map (`0x2C` & `0x30`)
Packed by `pack_h2o_pplm_command()` in `firmware/r5f_tcm/unified_getsync_pid.hpp` and decoded in `fpga/rtl/axi_pplm_h2o_decode.v`:

- **Offset `0x2C` (Flow, Mode & Software Crowbar)**
  - `[31:16]` `h2o_m_dot_mg_s` (`uint16_t`): Micro-injector flow setpoint in mg/s
  - `[15:8]` `propellant_mode_id` (`uint8_t`): Active propellant regime (`0x01`–`0x06`)
  - `[7:0]` `sw_crowbar_en` (`uint8_t`): Bit `0` asserts software crowbar blanking
- **Offset `0x30` (Fault Interlock Mask & Dual-Bank Phase Delay)**
  - `[31:16]` `pplm_fault_mask` (`uint16_t`): Bit `0` = ceramic liner `> 1,850 K`; Bit `1` = cavity `VSWR > 1.50`
  - `[15:0]` `phase_offset_cycles` (`uint16_t`): Dual-bank delay cycles (`233`–`242` at 100 MHz PL clock / 200 kHz PWM)
