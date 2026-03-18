## Loading
using XLSX
using DataFrames
using Dates


function normalize_column_name(name)
    lowercase(replace(String(name), r"[^a-z0-9]" => ""))
end

function find_matching_column(columns, candidates)
    normalized_candidates = [normalize_column_name(candidate) for candidate in candidates]

    for col in columns
        normalized_col = normalize_column_name(col)
        if normalized_col in normalized_candidates
            return col
        end
    end

    error("Could not find any of the columns $(candidates) in $(collect(columns)).")
end

function bin_center(value, bin_size)
    floor(value / bin_size) * bin_size + bin_size / 2
end

function load_hindcast_data(;
    file_path="data/Book1.xlsx",
    tp_bin_size=0.5,
    hs_bin_size=0.5,
    verification_print=false,
)
    ## Reading Excel data
    data = XLSX.readdata(file_path, 1, "A1:ZZ1000")

    ## Processing data
    column_names = vec(data[1, :])

    last_valid_col = 0
    for i in length(column_names):-1:1
        if column_names[i] !== missing
            last_valid_col = i
            break
        end
    end

    if last_valid_col == 0
        last_valid_col = 30
    end

    column_names = column_names[1:last_valid_col]
    data_rows = data[2:end, 1:last_valid_col]
    df = DataFrame(data_rows, Symbol.(column_names); makeunique=true)

    first_col_name = Symbol(column_names[1])
    df[!, first_col_name] = DateTime.(df[!, first_col_name])

    for col in names(df)[2:end]
        df[!, col] = parse.(Float64, df[!, col])
    end

    if verification_print
        println("Data imported successfully!")
        println(first(df, 5))
        println("\nDataFrame info:")
        println(describe(df))
    end

    ## Extract sea states
    tp_col = find_matching_column(names(df), ["tp", "T_p", "PeakPeriod"])
    hs_col = find_matching_column(names(df), ["hs", "H_s", "SignificantWaveHeight"])

    sea_state_counts_dict = Dict{Tuple{Float64, Float64}, Int}()
    total_sea_states = 0

    for row in eachrow(df)
        tp = row[tp_col]
        hs = row[hs_col]

        if !isfinite(tp) || !isfinite(hs)
            continue
        end

        tp_binned = bin_center(tp, tp_bin_size)
        hs_binned = bin_center(hs, hs_bin_size)
        sea_state = (tp_binned, hs_binned)

        sea_state_counts_dict[sea_state] = get(sea_state_counts_dict, sea_state, 0) + 1
        total_sea_states += 1
    end

    sorted_sea_states = sort(collect(keys(sea_state_counts_dict)), by=x -> (x[2], x[1]))
    sea_states = [[tp, hs] for (tp, hs) in sorted_sea_states]
    sea_state_counts = [sea_state_counts_dict[state] for state in sorted_sea_states]
    sea_state_probabilities = [count / total_sea_states for count in sea_state_counts]

    return (
        df=df,
        tp_col=tp_col,
        hs_col=hs_col,
        tp_bin_size=tp_bin_size,
        hs_bin_size=hs_bin_size,
        sea_states=sea_states,
        sea_state_counts=sea_state_counts,
        sea_state_probabilities=sea_state_probabilities,
    )
end
