import numpy as np

G0 = 9.80665
H_DISS_H2O = 13.1e6
ETA_PPLM_COUPLING = 0.96
ETA_MHD_NOZZLE = 0.573

PPLM_H2O_MODES = {
    "H2O_ELECTROTHERMAL":  {"mode_id": 0x04, "isp_s": 428.0,  "dissociation_frac": 0.15, "phase_offset_deg": 168.0},
    "H2O_DISSOCIATED_MET": {"mode_id": 0x05, "isp_s": 800.0,  "dissociation_frac": 0.65, "phase_offset_deg": 171.0},
    "H2O_HELICON_MHD":     {"mode_id": 0x06, "isp_s": 1200.0, "dissociation_frac": 0.92, "phase_offset_deg": 174.5},
}

def evaluate_pplm_h2o_telemetry(power_kw=65.0, mode_key="H2O_HELICON_MHD"):
    cfg = PPLM_H2O_MODES[mode_key]
    p_in = power_kw * 1e3
    v_e = cfg["isp_s"] * G0
    eta_total = ETA_PPLM_COUPLING * ETA_MHD_NOZZLE
    m_dot_kg_s = (eta_total * p_in) / (0.5 * v_e**2 + 0.35 * cfg["dissociation_frac"] * H_DISS_H2O)
    return {
        "mode_id": hex(cfg["mode_id"]),
        "power_kw": power_kw,
        "isp_s": cfg["isp_s"],
        "exhaust_vel_m_s": round(v_e, 1),
        "h2o_mass_flow_g_s": round(m_dot_kg_s * 1e3, 3),
        "thrust_n": round(m_dot_kg_s * v_e, 2),
        "phase_offset_cycles": int(round((cfg["phase_offset_deg"] / 360.0) * (100e6 / 200e3))),
        "fault_mask_oxygen_liner": 0x0000,
    }
