from __future__ import annotations

import argparse
import math
from dataclasses import dataclass

import numpy as np


G = 9.81
SECONDS_PER_YEAR = 365.25 * 24.0 * 3600.0


@dataclass
class Environment:
    hs: float = 6.0
    tp: float = 10.0
    wind_speed: float = 14.0
    turbulence_intensity: float = 0.12
    jonswap_gamma: float = 3.3
    wind_length_scale: float = 340.0


@dataclass
class Structure:
    natural_frequency: float = 0.28
    damping_ratio: float = 0.02
    wave_stress_per_m: float = 5.0
    wind_stress_per_ms: float = 1.0


@dataclass
class SNCurve:
    slope_m: float = 3.0
    intercept_c: float = 1.0e12


def build_frequency_grid(f_min: float = 0.01, f_max: float = 2.0, n: int = 4000) -> np.ndarray:
    return np.linspace(f_min, f_max, n)


def jonswap_spectrum(frequencies: np.ndarray, hs: float, tp: float, gamma_peak: float = 3.3) -> np.ndarray:
    fp = 1.0 / tp
    sigma = np.where(frequencies <= fp, 0.07, 0.09)
    peak_shape = np.exp(-0.5 * ((frequencies / fp - 1.0) / sigma) ** 2)
    base = (
        G**2
        * (2.0 * np.pi) ** -4
        * np.maximum(frequencies, 1.0e-6) ** -5
        * np.exp(-1.25 * (fp / np.maximum(frequencies, 1.0e-6)) ** 4)
        * gamma_peak**peak_shape
    )

    target_m0 = (hs / 4.0) ** 2
    current_m0 = np.trapezoid(base, frequencies)
    if current_m0 <= 0.0:
        raise ValueError("JONSWAP normalization failed.")
    return base * (target_m0 / current_m0)


def kaimal_spectrum(
    frequencies: np.ndarray, wind_speed: float, turbulence_intensity: float, length_scale: float
) -> np.ndarray:
    sigma_u = turbulence_intensity * wind_speed
    reduced_frequency = 6.0 * frequencies * length_scale / max(wind_speed, 1.0e-6)
    return 4.0 * sigma_u**2 * length_scale / max(wind_speed, 1.0e-6) / (1.0 + reduced_frequency) ** (5.0 / 3.0)


def dynamic_amplification(frequencies: np.ndarray, natural_frequency: float, damping_ratio: float) -> np.ndarray:
    r = frequencies / natural_frequency
    return 1.0 / ((1.0 - r**2) ** 2 + (2.0 * damping_ratio * r) ** 2)


def spectral_moments(frequencies: np.ndarray, psd: np.ndarray) -> dict[str, float]:
    moments = {}
    for order in (0, 1, 2, 4):
        moments[f"m{order}"] = float(np.trapezoid((frequencies**order) * psd, frequencies))
    return moments


def narrow_band_damage_rate(m0: float, m2: float, sn_curve: SNCurve) -> float:
    if m0 <= 0.0 or m2 <= 0.0:
        return 0.0
    zero_crossing_rate = (1.0 / (2.0 * math.pi)) * math.sqrt(m2 / m0)
    range_moment = (8.0 * m0) ** (sn_curve.slope_m / 2.0) * math.gamma(1.0 + sn_curve.slope_m / 2.0)
    return zero_crossing_rate * range_moment / sn_curve.intercept_c


def evaluate_fatigue(env: Environment, structure: Structure, sn_curve: SNCurve) -> dict[str, float]:
    frequencies = build_frequency_grid()
    wave_elevation_psd = jonswap_spectrum(frequencies, env.hs, env.tp, env.jonswap_gamma)
    wind_speed_psd = kaimal_spectrum(
        frequencies, env.wind_speed, env.turbulence_intensity, env.wind_length_scale
    )
    amplification = dynamic_amplification(
        frequencies, structure.natural_frequency, structure.damping_ratio
    )

    stress_psd_wave = amplification * (structure.wave_stress_per_m**2) * wave_elevation_psd
    stress_psd_wind = amplification * (structure.wind_stress_per_ms**2) * wind_speed_psd
    stress_psd_total = stress_psd_wave + stress_psd_wind

    moments = spectral_moments(frequencies, stress_psd_total)
    damage_rate_per_second = narrow_band_damage_rate(moments["m0"], moments["m2"], sn_curve)
    life_years = math.inf if damage_rate_per_second == 0.0 else 1.0 / (damage_rate_per_second * SECONDS_PER_YEAR)

    return {
        "stress_rms_mpa": math.sqrt(moments["m0"]),
        "damage_rate_per_second": damage_rate_per_second,
        "damage_per_year": damage_rate_per_second * SECONDS_PER_YEAR,
        "fatigue_life_years": life_years,
        "wave_damage_share": float(np.trapezoid(stress_psd_wave, frequencies) / max(moments["m0"], 1.0e-12)),
        "wind_damage_share": float(np.trapezoid(stress_psd_wind, frequencies) / max(moments["m0"], 1.0e-12)),
        "zero_crossing_hz": 0.0 if moments["m0"] <= 0.0 else (1.0 / (2.0 * math.pi)) * math.sqrt(moments["m2"] / moments["m0"]),
    }


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Fast spectral fatigue estimate for a monopile using wave and wind environmental inputs."
    )
    parser.add_argument("--hs", type=float, default=6.0, help="Significant wave height [m]")
    parser.add_argument("--tp", type=float, default=10.0, help="Peak wave period [s]")
    parser.add_argument("--wind-speed", type=float, default=14.0, help="Mean hub-height wind speed [m/s]")
    parser.add_argument("--ti", type=float, default=0.12, help="Wind turbulence intensity [-]")
    parser.add_argument("--gamma", type=float, default=3.3, help="JONSWAP peak enhancement factor [-]")
    parser.add_argument("--wind-length-scale", type=float, default=340.0, help="Kaimal length scale [m]")
    parser.add_argument("--fn", type=float, default=0.28, help="Monopile first natural frequency [Hz]")
    parser.add_argument("--zeta", type=float, default=0.02, help="Structural damping ratio [-]")
    parser.add_argument("--wave-stress-per-m", type=float, default=5.0, help="Stress RAO for wave elevation [MPa/m]")
    parser.add_argument("--wind-stress-per-ms", type=float, default=1.0, help="Stress RAO for wind speed fluctuations [MPa/(m/s)]")
    parser.add_argument("--sn-m", type=float, default=3.0, help="S-N slope m [-]")
    parser.add_argument("--sn-c", type=float, default=1.0e12, help="S-N intercept C, with N = C / S^m")
    return parser.parse_args()


def main() -> None:
    args = parse_args()
    env = Environment(
        hs=args.hs,
        tp=args.tp,
        wind_speed=args.wind_speed,
        turbulence_intensity=args.ti,
        jonswap_gamma=args.gamma,
        wind_length_scale=args.wind_length_scale,
    )
    structure = Structure(
        natural_frequency=args.fn,
        damping_ratio=args.zeta,
        wave_stress_per_m=args.wave_stress_per_m,
        wind_stress_per_ms=args.wind_stress_per_ms,
    )
    sn_curve = SNCurve(slope_m=args.sn_m, intercept_c=args.sn_c)

    results = evaluate_fatigue(env, structure, sn_curve)
    print("Monopile spectral fatigue estimate")
    print(f"Hs = {env.hs:.2f} m, Tp = {env.tp:.2f} s, U = {env.wind_speed:.2f} m/s, TI = {env.turbulence_intensity:.3f}")
    print(f"Stress RMS = {results['stress_rms_mpa']:.3f} MPa")
    print(f"Zero-crossing rate = {results['zero_crossing_hz']:.3f} Hz")
    print(f"Damage rate = {results['damage_rate_per_second']:.6e} 1/s")
    print(f"Damage per year = {results['damage_per_year']:.6e}")
    print(f"Fatigue life = {results['fatigue_life_years']:.2f} years")
    print(f"Wave stress variance share = {results['wave_damage_share']:.3f}")
    print(f"Wind stress variance share = {results['wind_damage_share']:.3f}")


if __name__ == "__main__":
    main()
