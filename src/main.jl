include("JONSWAP.jl")
include("Structural_Model_1.jl")
include("Wave_Load.jl")


## 
turbine1 = Turbine(5e5, 0.25, 0.015, 8.0)
df = 0.01
freq = 0.01:df:2
ω = 2π .* freq
CF = CF_f(turbine1.D)
water_depth = 50.0
zF = 0.7 * water_depth


wave1 = SeaState(1, 4.0, 6.0)
T_life = 25 * 365 * 24 * 3600   # 25 years in seconds

Hω = H(ω, turbine1)
S_JW_f = jonswap(freq, wave1) # in freqency domain, S_nn(f)
S_JW = S_JW_f .* 2*pi  # Convert to angular frequency domain, S_nn(ω) = S_nn(f) * df/dω = S_nn(f) * 2π

Sf = CF^2 .* Sn    # Wave load power spectral density, S_FF(ω) = CF^2 * ω^4 * S_JW(ω)
Sx = abs.(Hω).^2 .* Sf      # Response power spectral density, S_xx(ω) = |H(ω)|^2 * S_FF(ω)
Sm = zF^2 * Sx      # Moment power spectral density, S_mm(ω) = zF^2 * S_xx(ω)

##
#Dirlik
m0 = sum(Sm .* df)
m1 = sum(Sm .* freq .* df)
m2 = sum(freq.^2 .* Sm .* df)
m4 = sum(freq.^4 .*Sm .* df)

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
verification = sum(pL .* diff(L)[1])  # Should be close to 1

if verification < 1.01 && verification > 0.99
    println("The PDF is properly normalized.")
else
    println("The PDF is not properly normalized. Check calculations.")
end

plot(Z, pL, xlabel="Z (-)", ylabel="p(L)", title="Dirlik PDF of wave load")


## Wohler
m = 4

E_L = (sum(L.^m .* pL .* diff(L)[1])).^(1/m)
E_n = T_life / Tc

println("Equivalent load E_L: ", E_L)
println("Equivalent number of cycles E_n: ", E_n)
println("Wave load coefficient: ", CF)
println("max Sm = ", maximum(Sm))