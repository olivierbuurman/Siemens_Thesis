## Loading
using XLSX
using DataFrames
using Dates


## Reading Excel data
# Read the Excel file
file_path = "data/Book1.xlsx"

# Read the Excel sheet
xf = XLSX.readxlsx(file_path)
sheet = xf[1]  # Get the first sheet




## Sorting data
# Get the data range (assuming data starts at A1)
data = XLSX.readdata(file_path, 1, "A1:ZZ1000")





## Processing data
verification_print = false # Set to true to print raw data for verification

# Extract column names from the first row
column_names = vec(data[1, :])

# Find the last non-nothing column index
last_valid_col = 0
for i in length(column_names):-1:1
    if column_names[i] !== missing
        last_valid_col = i
        break
    end
end

# Back up (specific for this file)
if last_valid_col == 0
    last_valid_col = 30  # Set to 30 if no valid columns found
end

# Keep only columns up to the last valid column
column_names = column_names[1:last_valid_col]

# Extract data rows (skip the header row)
data_rows = data[2:end, 1:last_valid_col]

# Create a DataFrame with proper types
# Use makeunique=true to handle any duplicate or missing column names
df = DataFrame(data_rows, Symbol.(column_names); makeunique=true)


# Convert first column to DateTime
first_col_name = Symbol(column_names[1])
df[!, first_col_name] = DateTime.(df[!, first_col_name])

# Convert remaining columns to Float64
for col in names(df)[2:end]
    df[!, col] = parse.(Float64, df[!, col])
    # df[!, col] = convert.(Float64, df[!, col])
end

# Display first few rows
if verification_print
    println("Data imported successfully!")
    println(first(df, 5))
    println("\nDataFrame info:")
    println(describe(df))
end

println(typeof)
# You can now use the df variable for further processing
# For example, save it or perform analyses
