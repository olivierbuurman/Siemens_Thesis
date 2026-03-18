struct Turbine
    m::Float64          # Modal mass
    f0::Float64         # Natural frequency
    ϵ::Float64          # Damping ratio
    k::Float64          # Modal Stiffness
    c::Float64          # Modal Damping
    ω0::Float64         # Natural angular frequency
    D::Float64          # Diameter
    life::Float64       # Design life in years
    water_depth::Float64 # Water depth in meters
end

function Turbine(m, f0, ϵ, D, life, water_depth)

    ω0 = 2 * π * f0
    k = m * ω0^2
    c = 2 * ϵ * sqrt(k * m)

    return Turbine(m, f0, ϵ, k, c, ω0, D, life, water_depth)
end

# So to make a turbine, use function Turbine and provide m, f0, ϵ, D. The other parameters will be calculated automatically.

function H(ω, turbine::Turbine)     # Returns the transfer function H(ω) for the given turbine and frequency array

    m = turbine.m
    k = turbine.k
    c = turbine.c

    return 1 ./ (k .- m .* ω.^2 .+ im .* c .* ω)
end

# NREL 5 MW Turbine
# Nacelle mass: 240 tons = 240,000 kg
# Tower mass: 347,460 kg
# Rotor mass: 110,000 kg
# Total mass = 240,000 + 347,460 + 110,000 = 697,460 kg
# Hub height: 90 m
# Damping ratio: 0.01   
# f0 = 0.32 Hz (fore-aft), 0.31 Hz (side-side) 
