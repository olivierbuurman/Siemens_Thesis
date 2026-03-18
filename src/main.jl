include("JONSWAP.jl")
include("Structural_Model_1.jl")
include("Wave_Load.jl")


## 
# Setup turbine
m_nrel = 697460.0  # kg
f0_nrel = 0.32     # Hz 
ϵ_nrel = 0.01     # Damping ratio
D_nrel = 8.0      # Diameter in meters

turbine1 = Turbine(m_nrel, f0_nrel, ϵ_nrel, D_nrel)
T_life = 25 * 365 * 24 * 3600   # 25 years in seconds
water_depth = 50.0

# Frequency inputs
df = 0.01
freq = 0.01:df:2
ω = 2π .* freq
dω = 2π * df

# Wave force estimation (ρ * g * D^2)
CF = CF_f(turbine1.D)

# Moment arm estimation (zF)
zF = 0.8 * water_depth

# Wave conditions
wave1 = SeaState(1, 2, 4)  # γ, Hs, Tp
s = plot_seastate(wave1)
display(s)

# Calculate power spectral densities
Hω = H(ω, turbine1)
S_JW_f = jonswap(freq, wave1) # in freqency domain, S_nn(f)
S_JW = S_JW_f .* 2*pi  # Convert to angular frequency domain, S_nn(ω) = S_nn(f) * df/dω = S_nn(f) * 2π ---- [m^2 / (s * rad/s)] or [m^2 * s / rad]

Sf = CF^2 .* S_JW       # Wave load power spectral density, S_FF(ω) = CF^2 * S_JW(ω) ---- [N^2 / Hz]
Sx = abs.(Hω).^2 .* Sf      # Response power spectral density, S_xx(ω) = |H(ω)|^2 * S_FF(ω) ---- [m^2 / Hz]
Sm = zF^2 * Sx      # Moment power spectral density, S_mm(ω) = zF^2 * S_xx(ω)  ---- [N^2*m^2 / Hz]



##
#Dirlik

m0 = sum(Sm .* dω)
println("m0 = ", m0)

pw_max = maximum(Sm)
pw_max_index = argmax(Sm)
ω_max = ω[pw_max_index]

pf_max = maximum(Sf)
pf_max_index = argmax(Sf)
f_max = freq[pf_max_index]

pw = plot(ω, Sm, xlabel="Angular Frequency (rad/s)", ylabel="Sm(ω) (N^2*m^2/Hz)", title="Moment Power Spectral Density")
vline!(pw, [ω_max], label="Peak at ω = $(round(ω_max, digits=2)) rad/s", color=:red, linestyle=:dash)
pf = plot(freq, Sf, xlabel="Frequency (Hz)", ylabel="Sf(f) (N^2/Hz)", title="Wave Load Power Spectral Density")
vline!(pf, [f_max], label="Peak at f = $(round(f_max, digits=2)) Hz", color=:red, linestyle=:dash)
p = plot(pw, pf, layout=(2, 1), size=(800, 600), title="Power Spectral Densities")  


m1 = sum(Sm .* ω .* dω)
m2 = sum(ω.^2 .* Sm .* dω)
m4 = sum(ω.^4 .* Sm .* dω)

println("RMS moment = ", sqrt(m0))

Tz = sqrt(m0 / m2)  # Mean zero crossing period
Tc = sqrt(m2 / m4)  # Mean time between signal peaks 

gamma = Tc / Tz # irregularity factor

Lmax = 8 * sqrt(m0)  # Why this value?

x_m = (m1 / m0) * sqrt(m2 / m4)
D1 = (2 * (x_m - gamma^2)) / (1 + gamma^2)
R = (gamma - x_m - D1^2) / (1 - gamma - D1 + D1^2)
D2 = (1 - gamma - D1 + D1^2) / (1 - R)
D3 = 1 - D1 - D2
Q = (1.25 * (gamma - D3 - D2 * R)) / D1

L = range(0, Lmax, length=5000)

Z = L / (2 * sqrt(m0))

A1 = D1 ./ Q .* exp.(-Z ./ Q)
A2 = D2 .* Z ./ R^2 .* exp.(-(Z.^2 ./ (2 .* R^2)))
A3 = D3 .* Z .* exp.(-(Z.^2 ./ 2))

pL = 1 ./ (2 .* sqrt.(m0)) .* (A1 .+ A2 .+ A3)

# Verification of PDF normalization
ΔL = L[2] - L[1]
verification = sum(pL) * ΔL

if verification < 1.01 && verification > 0.99
    println("The PDF is properly normalized.")
else
    println("The PDF is not properly normalized. Check calculations.")
end

pdf = plot(Z, pL, xlabel="Z (-)", ylabel="p(L)", title="Dirlik PDF of wave load")



## Fig 1: Plot of the power spectral densities
display(p)

## Fig 2: Plot of the Dirlik PDF
display(pdf)




## Wohler
m = 4

ν0 = sqrt(m2/m0) / (2*pi)   # Hz

cycles_per_hour = ν0 * 3600

E_L = (sum(L.^m .* pL .* diff(L)[1])).^(1/m)
E_n = T_life / Tc
E_n = ν0 * T_life

println("Equivalent load E_L: ", E_L)
println("Equivalent number of cycles E_n: ", E_n)
println("max Sm = ", round(maximum(Sm)/1000, digits=2), " kNm^2/Hz at f = ", round(f_max, digits=2), " Hz")



println("Zero-crossing rate (Hz) = ", ν0)
println("Expected cycles in 1 hour = ", cycles_per_hour)