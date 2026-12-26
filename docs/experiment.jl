using EpidemicsCFTP
using EpidemicsCFTP.abbreviations
using DocStringExtensions
@template DEFAULT =
    """
    ------------------
    $(TYPEDSIGNATURES)
    $(DOCSTRING)
    ------------------
    """
@template (TYPES) =
    """
    ------------------
    $(TYPEDEF)
    $(DOCSTRING)
    ------------------
    """


function shift(z::SIR, u::Real)::SIR
    return typeof(z)(u + z.t, z.s, z.i, z.r)
end
function shift(z::AbstractRemoval, u::Real)::AbstractRemoval
    return typeof(z)(u + z.t, z.target)
end
function shift(z::AbstractInfection, u::Real)::AbstractInfection
    return typeof(z)(u + z.t, z.target, z.infectee)
end
function shift(zlist::Vector{T}, u::Real)::Vector{T} where T<:AbstractTimedOccurrence
        map(z -> shift(z,u), zlist)
end

function shift(iv::Innovation, u::Real)::Innovation
    return Innovation(iv.population,
                      shift(iv.infections, u),
                      shift(iv.removals, u),
                      shift(iv.cremovals, u),
                      t0=u+iv.t0, duration=iv.duration, size=iv.size,
                      α=iv.α, β=iv.β)
end

"""
Shift various quantities in time by a specified amount.
"""
shift

zlist = [SIR(0.0,1,2,3), C(0.0,1), R(0.0,1), I(0.0, 1, 2), P(0.0, 1, 2)]

for z in zlist
    println(z, " --> ", shift(z, 1))
end

shift(zlist, 1)

iv = Innovation(5,
                [I(0.1,1,2), I(0.2,1,3), I(0.3,2,3), I(0.5,2,4)],
                [R(0.15,1), R(0.35,2)],
                C[];
                t0=0, duration=1, size=0, α=0.1, β=0.2
    )
iv1 = shift(iv, 1)
println(iv1)
for x in [iv1.t0, iv1.duration, iv1.size, iv1.α, iv1.β]
    println(x)
end

iv = Innovation(5,
                [I(0.1,1,2), I(0.2,1,3), I(0.3,2,3), I(0.5,2,4)],
                [R(0.15,1), R(0.35,2)],
                C[C(0.4,3)];
                t0=0, duration=1, size=0, α=0.1, β=0.2
    )
iv1 = shift(iv, 1)
println(iv1)
for x in [iv1.t0, iv1.duration, iv1.size, iv1.α, iv1.β]
    println(x)
end
