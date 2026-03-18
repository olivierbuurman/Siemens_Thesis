##
include("fatigue_life.jl")
include("import_data.jl")

hindcast_data = load_hindcast_data()

df = hindcast_data.df
sea_states = hindcast_data.sea_states
sea_state_counts = hindcast_data.sea_state_counts
sea_state_probabilities = hindcast_data.sea_state_probabilities

##
include("fatigue_life.jl")

##
include("JONSWAP.jl")
include("Structural_Model_1.jl")

turbine_1 = Turbine(697460.0, 0.32, 0.01, 126.0, 25.0, 50.0) # m, f0, ϵ, D, life, water_depth
gamma = 1.0

E_Ls = []
N_is = []

i = 1
for s in sea_states
    wave = SeaState(gamma, s[1], s[2])

    E_L, E_n, ν0 = fatigue_life(turbine_1, wave)
    N_i = ν0 * sea_state_probabilities[i] * turbine_1.life

    push!(E_Ls, E_L)
    push!(N_is, N_i)
    i += 1
end

m = 4

numerator = sum(N_is[i] * E_Ls[i]^m for i in eachindex(E_Ls))
denominator = sum(N_is)

DEL = (numerator / denominator)^(1/m)

##
println("Sea state contribution:")
for i in eachindex(E_Ls)
    contrib = N_is[i] * E_Ls[i]^m
    println("i=$i → ", contrib)
end

println("Total sea state probability: ", sum(sea_state_probabilities))