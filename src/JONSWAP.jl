using Plots
gr()

# This file contains the function of the JONSWAP wave spectra
# Input: peak enhancement factor, significant wave height, period, frequency
# Output: Wave spectra, S_nn(f)


struct SeaState
    γ::Float64      # peak enhancement factor
    Hs::Float64     # significant wave height
    Tp::Float64     # peak period
end


function jonswap(f, wave::SeaState)

    fp = 1 / wave.Tp

    σ = ifelse.(f .<= fp, 0.07, 0.09)

    Cγ = 1 - 0.287 * log(wave.γ)

    S = Cγ .* 0.3125 .* wave.Hs^2 .* fp^4 .* f.^(-5) .*
        exp.(-5/4 .* (fp ./ f).^4) .*
        wave.γ .^ exp.(-(f .- fp).^2 ./ (2 .* σ.^2 .* fp^2))

    return S
end


function plot_seastate(wave::SeaState)
    f = 0.01:0.01:1
    S = jonswap(f, wave)

    S_max = argmax(S)
    f_max = f[S_max]

    plot(f, S, xlabel="Frequency (Hz)", ylabel="S_nn(f) (m^2/Hz)", title="JONSWAP Spectrum")
    vline!(f, [f_max], label="Peak at f = $(round(f_max, digits=2)) Hz", color=:red, linestyle=:dash)
end


# wave1 = SeaState(1, 4.0, 6.0)

# freq = 0.01:0.01:3   

# S = jonswap(freq, wave1)

# display(plot(freq, S))