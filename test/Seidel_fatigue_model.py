import numpy as np

# -----------------------------
# Physical constants
# -----------------------------
rho = 1025        # seawater density [kg/m3]
g = 9.81

# -----------------------------
# Turbine / structure parameters
# -----------------------------
f0 = 0.20         # natural frequency [Hz]
omega0 = 2*np.pi*f0

xi = 0.01         # damping ratio

K0 = 1e10         # modal stiffness [Nm/rad] (example value)

# Transfer constants (simplified placeholders)
Ha = 1e6          # hydrodynamic transfer function
HTB = 5e7         # displacement -> tower base moment

# -----------------------------
# JONSWAP spectrum
# -----------------------------
def jonswap_spectrum(omega, Hs, Tp, gamma=3.3):

    wp = 2*np.pi/Tp
    alpha = 0.076*(Hs**2 * wp**4 / g**2)**(-0.22)

    sigma = np.where(omega <= wp, 0.07, 0.09)

    r = np.exp(-(omega-wp)**2 / (2*sigma**2 * wp**2))

    S = (alpha * g**2 / omega**5 *
         np.exp(-1.25*(wp/omega)**4) *
         gamma**r)

    return S


# -----------------------------
# RMS displacement
# -----------------------------
def rms_displacement(S_omega0):

    sigma_u = np.sqrt(
        (np.pi / (4 * xi * omega0**3 * K0**2))
        * Ha**2
        * S_omega0
    )

    return sigma_u


# -----------------------------
# RMS bending moment
# -----------------------------
def rms_bending_moment(sigma_u):

    sigma_M = HTB * sigma_u
    return sigma_M


# -----------------------------
# DEL from RMS moment
# -----------------------------
def damage_equivalent_load(sigma_M):

    DEL = 3.363 * sigma_M
    return DEL


# -----------------------------
# Example sea state
# -----------------------------
Hs = 2.0      # significant wave height [m]
Tp = 6.0      # peak period [s]

# spectrum at natural frequency
S_omega0 = jonswap_spectrum(omega0, Hs, Tp)

# compute response
sigma_u = rms_displacement(S_omega0)

sigma_M = rms_bending_moment(sigma_u)

DEL = damage_equivalent_load(sigma_M)

print("DEL =", DEL)