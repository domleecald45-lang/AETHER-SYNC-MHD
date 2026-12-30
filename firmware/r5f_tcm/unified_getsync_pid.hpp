#pragma once
#include <cstdint>

namespace aether_sync {

enum class PropellantModeId : uint8_t {
    AIR_BREATHING_MHD   = 0x01,
    ARGON_HELICON_MHD   = 0x02,
    XENON_HALL_MHD      = 0x03,
    H2O_ELECTROTHERMAL  = 0x04,
    H2O_DISSOCIATED_MET = 0x05,
    H2O_HELICON_MHD     = 0x06
};

struct H2OPplmTelemetryQ16 {
    uint8_t  mode_id;
    uint16_t h2o_m_dot_mg_s;       // Micro-injector flow setpoint (mg/s)
    uint16_t pplm_cavity_vswr_q8;  // Q8.8 VSWR (1.00 = 256; trip > 384 [1.50])
    uint16_t phase_offset_cycles;  // Dual-bank delay @ 100 MHz / 200 kHz (233..242)
    uint32_t thrust_q16;           // Thrust in Q16.16 Newtons
    uint32_t q_rej_watts;          // Waste thermal load to radiator (W)
    uint16_t fault_mask;           // Bit 0: Liner > 1850 K | Bit 1: VSWR > 1.50
};

// Packed 64-bit AXI4-Lite command word for PL registers 0x2C..0x30
inline uint64_t pack_h2o_pplm_command(
    PropellantModeId mode,
    uint32_t power_watts,
    uint16_t liner_temp_k,
    uint16_t cavity_vswr_q8,
    H2OPplmTelemetryQ16& out_telem) noexcept
{
    constexpr uint32_t K_FLOW_SCALE_NUM = 749U;   // 7.49 mg/s per kW (Isp = 1200 s)
    constexpr uint32_t K_THRUST_Q16_NUM = 5780U;  // 0.0882 N/kW in Q16.16
    constexpr uint16_t LINER_MAX_K      = 1850U;
    constexpr uint16_t VSWR_MAX_Q8      = 384U;   // 1.50 * 256

    uint16_t phase_cycles    = 242U;
    uint32_t flow_mult_num   = K_FLOW_SCALE_NUM;
    uint32_t thrust_mult_q16 = K_THRUST_Q16_NUM;

    if (mode == PropellantModeId::H2O_ELECTROTHERMAL) {
        phase_cycles    = 233U;   // 168.0 deg
        flow_mult_num   = 6240U;  // 62.40 mg/s per kW (Isp = 428 s)
        thrust_mult_q16 = 17170U; // 0.2620 N/kW in Q16.16
    } else if (mode == PropellantModeId::H2O_DISSOCIATED_MET) {
        phase_cycles    = 237U;   // 171.0 deg
        flow_mult_num   = 1785U;  // 17.85 mg/s per kW (Isp = 800 s)
        thrust_mult_q16 = 9188U;  // 0.1402 N/kW in Q16.16
    }

    const uint32_t power_kw_x100 = power_watts / 10U;
    const uint16_t m_dot_mg_s = static_cast<uint16_t>((flow_mult_num * power_kw_x100) / 10000U);
    const uint32_t thrust_q16 = (thrust_mult_q16 * power_kw_x100) / 100U;
    const uint32_t q_rej_w    = (power_watts * 45U) / 100U;

    uint16_t faults = 0x0000U;
    if (liner_temp_k > LINER_MAX_K) {
        faults |= 0x0001U;  // Oxygen ceramic throat over-temperature trip
    }
    if (cavity_vswr_q8 > VSWR_MAX_Q8) {
        faults |= 0x0002U;  // PPLM resonant cavity impedance mismatch trip
    }

    out_telem.mode_id             = static_cast<uint8_t>(mode);
    out_telem.h2o_m_dot_mg_s      = m_dot_mg_s;
    out_telem.pplm_cavity_vswr_q8 = cavity_vswr_q8;
    out_telem.phase_offset_cycles = phase_cycles;
    out_telem.thrust_q16          = thrust_q16;
    out_telem.q_rej_watts         = q_rej_w;
    out_telem.fault_mask          = faults;

    const uint8_t crowbar_en = (faults != 0U) ? 0x01U : 0x00U;
    uint64_t cmd_word = 0ULL;
    cmd_word |= (static_cast<uint64_t>(faults)            << 48);
    cmd_word |= (static_cast<uint64_t>(phase_cycles)      << 32);
    cmd_word |= (static_cast<uint64_t>(m_dot_mg_s)        << 16);
    cmd_word |= (static_cast<uint64_t>(out_telem.mode_id) << 8);
    cmd_word |= static_cast<uint64_t>(crowbar_en);

    return cmd_word;
}

} // namespace aether_sync
