# Siemens_Thesis

`monopile_spectral_fatigue.py` is a minimal standalone script for fast fatigue-life estimation of an offshore wind monopile from environmental inputs. It uses a spectral method with:

- `JONSWAP` wave spectrum from `Hs` and `Tp`
- `Kaimal` wind spectrum from mean wind speed and turbulence intensity
- A single-degree-of-freedom structural amplification model
- Narrow-band spectral fatigue damage with an `S-N` curve

Example:

```powershell
python .\monopile_spectral_fatigue.py --hs 7.5 --tp 11.0 --wind-speed 16.0 --ti 0.14
```

The transfer factors `--wave-stress-per-m` and `--wind-stress-per-ms` are calibration parameters that should be tuned to your monopile and stress hot-spot.
