# -----------------------------
# Julia Engineering Cheat Sheet
# -----------------------------

# Arrays
A = [1,2,3]              # vector
M = [1 2; 3 4]           # matrix
A[1]                     # first element (1-based indexing)
A[2:3]                   # slicing
M[:,2]                   # column 2
M[1,:]                   # row 1

# Elementwise operations (broadcasting)
A .* B                   # elementwise multiply
A ./ B                   # elementwise divide
A .^ 2                   # elementwise power
sin.(A)                  # apply function elementwise

# Linear algebra (no dot)
A * B                    # matrix multiplication
A'                       # transpose

# Structures (like lightweight classes)
struct Monopile
    diameter::Float64
end

pile = Monopile(6.0)

# Functions
function area(pile::Monopile)
    return π * pile.diameter^2 / 4
end

area(pile)

# Loops
for i in 1:10
    println(i)
end

# Conditions
if x > 0
    println("positive")
end

# Useful array functions
length(A)                # number of elements
size(M)                  # matrix dimensions
sum(A)                   # sum of elements
maximum(A)               # largest element

# Mutating functions (! modify input)
push!(A,4)               # add element to array
sort!(A)                 # sort array in-place

# Broadcasting assignment
A .= 0                   # fill array with zeros

# Include other files
include("model.jl")


# | Concept           | Convention       | Example            |
# | ----------------- | ---------------- | ------------------ |
# | Variable          | lowercase        | `wave_height`      |
# | Function          | lowercase verb   | `compute_force`    |
# | Mutating function | `!` suffix       | `update_state!`    |
# | Struct / Type     | CamelCase        | `Monopile`         |
# | Module            | CamelCase        | `WindTurbineModel` |
# | Constant          | ALL_CAPS         | `GRAVITY`          |
# | Type parameter    | single uppercase | `T`                |
# | Macro             | `@` prefix       | `@time`            |
