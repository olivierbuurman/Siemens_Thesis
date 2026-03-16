


struct Turbine
    m::Float64          # Modal mass
    f0::Float64         # Natural frequency
    ϵ::Float64          # Damping ratio
    k::Float64          # Modal Stiffness
    c::Float64          # Modal Damping
    ω0::Float64         # Natural angular frequency
    D::Float64          # Diameter
end

function Turbine(m, f0, ϵ, D)

    ω0 = 2 * π * f0
    k = m * ω0^2
    c = 2 * ϵ * m * ω0

    return Turbine(m, f0, ϵ, k, c, ω0, D)
end

function H(ω, turbine::Turbine)     # Returns the transfer function H(ω) for the given turbine and frequency array

    m = turbine.m
    k = turbine.k
    c = turbine.c

    return 1 ./ (k .- m .* ω.^2 .+ im .* c .* ω)
end

