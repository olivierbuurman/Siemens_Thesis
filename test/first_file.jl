# Test file for learn Julie language!

println("Hello Julia")


# A struct defines a data type that stores variables
struct Monopile
    diameter::Float64
    thickness::Float64
    length::Float64
    Cd::Float64
end

# Creating instances
pile_1 = Monopile(6.0, 0.08, 30.0, 1)
pile_2 = Monopile(4.0, 0.03, 10.0, 1)

println(pile_1.diameter - pile_2.diameter, " m")

# Creating Functions
function bending_stress(moment, pile)
    return moment / (pile.diameter * pile.thickness)
end

function area(pile::Monopile)
    return π * pile.diameter * pile.thickness      
end

# Dispatch function based on type
function bending_stress_specific(moment, pile::Monopile)
    return moment / (pile.diameter * pile.thickness)
end

stress = bending_stress(100000, pile_1)

println("The area of monopile number 1 is ", area(pile_1))
println("And the stress of monopile number 1 is ", stress)


# More complete example
struct Wave
    velocity::Float64
    density::Float64
end


function morison_factor(wave::Wave, pile::Monopile)

    U = wave.velocity
    rho = wave.density
    D = pile.diameter
    Cd = pile.Cd

    return 0.5 * rho * Cd * D * U^2
end

wave = Wave(2.5, 1025)
pile = Monopile(6.0, 0.08, 30, 0.8)

F = morison_factor(wave, pile)

println("Hydrodynamic force = ", F, "[N]")

# Compact functions
area(pile::Monopile) = π * pile.diameter * pile.thickness


# Template from chat

############################
# Hydrodynamic model
############################

function morison_force(wave::Wave, pile::Monopile)

    U = wave.velocity
    ρ = wave.density
    D = pile.diameter
    Cd = pile.Cd

    return 0.5 * ρ * Cd * D * U^2

end


############################
# Structural model
############################

function bending_stress(force, pile::Monopile)

    area = π * pile.diameter * pile.thickness

    return force / area

end


############################
# Fatigue model
############################

function fatigue_damage(stress_series)

    # simplified Miner-like damage
    damage = sum(abs.(stress_series)) * 1e-6

    return damage

end


############################
# Main simulation
############################

wave = Wave(2.5, 1025.0)

pile = Monopile(6.0, 0.08, 1.0)

F = morison_force(wave, pile)

stress = bending_stress(F, pile)

stress_history = [stress, 1.2*stress, 0.8*stress, 1.5*stress]

damage = fatigue_damage(stress_history)

println("Hydrodynamic force = ", F)
println("Stress = ", stress)
println("Fatigue damage = ", damage)