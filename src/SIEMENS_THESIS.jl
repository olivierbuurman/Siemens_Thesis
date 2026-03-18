module SIEMENS_THESIS

include("fatigue_life.jl")
include("import_data.jl")
include("JONSWAP.jl")   
include("Structural_Model_1.jl")
include("Wave_Load.jl")

export fatigue_life
export load_hindcast_data
export jonswap
export Turbine 
export SeaState

end # module