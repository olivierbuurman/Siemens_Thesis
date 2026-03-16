## Loading
using Plots
include("import_data.jl")

## Check
println("Type of df: ", typeof(df))
println("Size of df: ", size(df))


## Running main code


println("Data imported successfully!")
println(first(df, 5))
println("\nDataFrame info:")
println(typeof(df))



## Include main code
# println(column_names)
println(column_names[20])
println("Size of dataset:")

println("Type of df: ", typeof(df))
println(size(df))

# println(df[:, 20])

d_f = 0.1
d_t = 0.1

freq = 0.01:0.01:0.5
c = []
c_t = []

# df has 999 rows, 30 colummns, and the 20th column is "T"
for f in freq
    count = 0
    target_T = 1 / f
    for i in 1:size(df, 1)
        if df[i, 20] >= target_T - d_f && df[i, 20] <= target_T + d_f
            count += 1
        end
    end
    push!(c, count)
end

T_list = 1 ./ freq
for T in T_list
    count_t = 0
    for i in 1:size(df, 1)
        if df[i, 20] >= T - d_t && df[i, 20] <= T + d_t
            count_t += 1
        end
    end
    push!(c_t, count_t)
end


plot(T_list, c_t, xlabel="T (s)", ylabel="Count", title="Count of T values")

plot(freq, c, xlabel="Frequency (Hz)", ylabel="Count", title="Count of frequency values")