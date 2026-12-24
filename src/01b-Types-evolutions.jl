# Structures for `S-I-R` epidemics
# -------------------------------

# ### An `SIR` state for an $\SIR$ epidemic
"""
$(TYPEDEF)
$(TYPEDFIELDS)

This represents a state `sir` of a `S-I-R` epidemic.

### Example
```jldoctest; setup = :(using EpidemicsCFTP)
julia> sir = SIR(0.1, 1, 2, 3)
SIR₀.₁₀(1:2:3)

julia> sir.n
6
```
"""
struct SIR <: AbstractTimedOccurrence
    "Time of occurrence of SIR"
    t::Float64
    "Number of susceptibles"
    s::Int
    "Number of infectives"
    i::Int
    "Number of removed"
    r::Int
    "Total population number (computed as `n=s+i+r`)"
    n::Int

    function SIR(t::Real, s::Int, i::Int, r::Int, n::Int)
        noun = "SIR($t, $s, $i, $r, $n)"
        if s < 0
            throw(DomainError(noun, "negative number $s of susceptibles"))
        elseif i < 0
            throw(DomainError(noun, "negative number $i of infectives"))
        elseif r < 0
            throw(DomainError(noun, "negative number $r of removals"))
        elseif s + i + r == 0
            throw(DomainError(noun, "zero total computed population"))
        elseif s + i + r != n
            throw(DomainError(noun, "population n=$n is not sum of s=$s, i=$i, r=$r"))
        end
        
        return new(t, s, i, r, n)
    end

    function SIR(t::Real, s::Int, i::Int, r::Int)
        noun = "SIR($t, $s, $i, $r)"
        if s < 0
            throw(DomainError(noun, "negative number $s of susceptibles"))
        elseif i < 0
            throw(DomainError(noun, "negative number $i of infectives"))
        elseif r < 0
            throw(DomainError(noun, "negative number $r of removals"))
        elseif s + i + r == 0
            throw(DomainError(noun, "zero total computed population"))
        end
        return new(t, s, i, r, s + i + r)
    end

end

# ### Abstract environment for an $\SIR$ epidemic
"""
Represents variants of an entire innovation or environment structure
for a single step of algorithmic time.
"""
abstract type AbstractEnvironment end

# ### Innovations
"""
Represents variants of an entire innovation
for a single step of algorithmic time.
It is a generic sub-type of [`AbstractEnvironment`](@ref)
"""
abstract type AbstractInnovation <: AbstractEnvironment end

"""
($TYPEDFIELDS)

This represents an entire unconditioned innovation corresponding to a single step of _algorithmic_ time,
stored as a sequence of three **time-ordered** lists 
(realized and unrealized infections, unrealized removals, conditional removals).

Note that there is a first argument `population` (an `Int`),
incident lists of `AbstractInfection`, `AbstractRemoval`, and `CRemoval`,
a computed field `chronology` holding a
time-ordered list of the union of the incident lists,
and five keyword parameters `t0`, `duration`, `size`, `α`, and `β`.
Note that `size`, `α`, and `β` are initialized at unrealistic negative values
while `t0` and `duration` are initialized at unrealistic infinite values.
If they are used (for example for random generation) then there is a need to test that they
have been assigned realistic values.
"""
struct Innovation <: AbstractInnovation
    "Number of target population."
    population ::Int
    "Maximum possible number of infectives/removals."
    size       ::Int
    "Starting time of epidemic."
    t0         ::Real
    "Duration of epidemic."
    duration   ::Real
    "List of potential AbstractInfections."
    infections ::Vector{<:AbstractInfection}
    "List of potential removal incidents."
    removals   ::Vector{<:AbstractRemoval}
    "List of conditional removal incidents."
    cremovals  ::Vector{CRemoval}
    "Time-ordered list of potential incidences."
    chronology ::Vector{<:AbstractIncident}
    "Specific infectivity."
    α          ::Real
    "Pairwise specific infectivity."
    β          ::Real


# For some reason the following breaks compilation when inserted in next docstring!
# ### Keyword arguments
# $(keyword_table("t0::Real=-Inf, duration::Real=Inf, size::Int=0, α::Real=0.0, β::Real=0.0"))
#
# """
    
    
@doc """
This is the usual basic creation of an `Innovation`, specifying
all of `infections`, `removals`, and `cremovals`.

Keywords are
`t0::Real=-Inf`, `duration::Real=Inf`, `size::Int=0`, `α::Real=0.0`, `β::Real=0.0`

### Example
```jldoctest innovation; setup = :(using EpidemicsCFTP, EpidemicsCFTP.abbreviations)
population = 3
infections = [I(0.7,1,2), P(0.5,1,2)]
removals   = [R(0.2, 3), R(0.1, 2)]
cremovals  = [C(0.0, 1), C(0.05, 2)]
Innovation(population, infections, removals, cremovals)

# output
Innovation(3,
infections: OperativeInfection[𝒫₀.₅₀¹ᑉ²,ℐ₀.₇₀¹ᑉ²]
removals:   Removal[ℛ₀.₁₀²,ℛ₀.₂₀³]
cremovals:  CRemoval[𝒞₀.₀₀¹,𝒞₀.₀₅²])  
```
"""
function Innovation(population::Int, infections::Vector{<:AbstractInfection},
                    removals::Vector{<:AbstractRemoval},
                    cremovals::Vector{CRemoval};
                    t0::Real=-Inf, 
                    duration::Real=Inf, size::Int=0, α::Real=0.0, β::Real=0.0) 
    noun = "Innovation($population, $infections, $removals, $cremovals)"
    if population ≤ 0
        throw(DomainError(noun, "non-positive population size $population"))
    elseif length(cremovals) > population
        throw(ArgumentError("too many conditional removals in \n$noun"))
    elseif any(cr.target > population for cr ∈ cremovals)
        throw(ArgumentError("some conditional removal timelines too high in \n$noun"))
    elseif any(r.target > population for r ∈ removals)
        throw(ArgumentError("some removal timelines too high in \n$noun"))
    elseif any(i.target > population for i ∈ infections)
        throw(ArgumentError("some infection targets too high in \n$noun"))
    else
        return new(population, size, t0, duration,
                    sort(infections), sort(removals), sort(cremovals),
                    convert(Vector{AI}, sort(infections ∪ removals ∪ cremovals)),
                    α, β)
    end
end

@doc """
$(TYPEDEF)
    
Variant which omits `cremovals` list, which will be assumed to be empty.

### Example
```jldoctest innovation; setup = :(using EpidemicsCFTP, EpidemicsCFTP.abbreviations)
population = 3
infections = [I(0.7,1,2), P(0.5,1,2)]
removals   = [R(0.2, 3), R(0.1, 2)]

Innovation(population, infections, removals)

# output
Innovation(3,
infections: OperativeInfection[𝒫₀.₅₀¹ᑉ²,ℐ₀.₇₀¹ᑉ²]
removals:   Removal[ℛ₀.₁₀²,ℛ₀.₂₀³]) 
```
"""
function Innovation(population::Int, 
                    infections::Vector{<:AbstractInfection}, removals::Vector{<:AbstractRemoval};
                    t0::Real=-Inf, duration::Real=Inf, size::Int=-1, α::Real=-1.0, β::Real=-1.0)
    return Innovation(population, infections, removals, CRemoval[];
                      t0=t0, duration=duration, size=size, α=α, β=β)
end

@doc """
    
Variant of `Innovation` based on a time-ordered `chronology` of `AbstractIncident`s.

### Example
```jldoctest innovation; setup = :(using EpidemicsCFTP, EpidemicsCFTP.abbreviations)
population = 3
chron      = [R(0.1, 2), R(0.2, 3), I(0.7,1,2), P(0.5,1,2), C(1,2)]

Innovation(population, chron)

# output
Innovation(3,
infections: AbstractInfection[𝒫₀.₅₀¹ᑉ²,ℐ₀.₇₀¹ᑉ²]
removals:   AbstractRemoval[ℛ₀.₁₀²,ℛ₀.₂₀³]
cremovals:  CRemoval[𝒞₁.₀₀²])
```
"""
function Innovation(population::Int, chronology::Vector{AbstractIncident};
                    t0::Real=-Inf, duration::Real=Inf, size::Int=-1, α::Real=-1.0, β::Real=-1.0)
    infections = convert(Vector{AIF}, filter(z -> z isa AIF, chronology))
    removals   = convert(Vector{AIR}, filter(z -> (z isa AIR) && !(z isa C), chronology))
    cremovals  = C.(filter(z -> (z isa C), chronology))
    return Innovation(population, infections, removals, cremovals;
                       t0=t0, duration=duration, size=size, α=α, β=β)
end

end
    
# ### Abstract evolution for an $\SIR$ epidemic
"""
This represents variants of evolution of an `S-I-R` epidemic.
It is a generic sub-type of [`AbstractEnvironment`](@ref)
"""
abstract type AbstractEvolution <: AbstractEnvironment end

# ### (Unconditioned) evolution for an $\SIR$ epidemic
"""
This represents an _unconditional_ evolution of an SIR epidemic 
based on a given [`AbstractInnovation`](@ref) 
for innovations,
and starting from a given [`SIR`](@ref) for initial state.

It represents an entire simulation corresponding to a single step of _algorithmic_ time,
stored as a sequence of three **time-ordered** lists 
(realized and unrealized infections, unrealized removals, conditional removals),
initial state `initial`,
and also **computed** fields `chronology`, `trajectory` and `history`.

Note that [`evolution`](@ref) (with the `conditioned` flag at default of `false`)
is used in the course of the constructions to compute the `trajectory` and `history` fields,
while [`create_start`](@ref) and [`create_finis`](@ref) are used in the course of the constructions 
to compute lists of start and finish incidents
for infectious intervals.

The field `size` currently plays no role.

The field `t0` (initial time) is either assigned as a keyword parameter or computed using 
`initial`.

The field `duration` (length of time period of evolution) is either assigned as a keyword parameter or computed using 
`initial` and `chronology`.


The fundamental constructor of `Evolution` uses `deepcopy` for the fields `infections`, 
`removals`, and `cremovals` to avoid embarrassing bugs if the source lists are later modified!

See [`Evolution(::SIR,::AbstractInnovation)`](@ref Evolution(::SIR, ::AbstractInnovation)) 
and [`Evolution(::SIR,::Vector{AbstractIncident})`](@ref Evolution(::SIR, ::Vector{AbstractIncident})) 
below for examples of construction.

### Fields
$(TYPEDFIELDS)

### Example
We illustrate here the behaviour of the `start` and `finis` fields
```jldoctest evolution_doctest
julia> using EpidemicsCFTP, EpidemicsCFTP.abbreviations ;

julia> initial = SIR(0,2,1,0) ;

julia> iv = Innovation(initial.n, [NF(14,1,2),P(10,1,2)],[R(4,3),R(2, 2)],[C(0,1), C(1, 2)]) ;

julia> ev = Evolution(initial, iv) ;

julia> ev.start
AbstractInfection[ℳᑉ₀.₀₀⁰ᑉ¹,ℳᑉ[∞]¹ᑉ²,ℳᑉ[∞]²ᑉ³]
julia> ev.finis
AbstractRemoval[𝒞₀.₀₀¹,ℳ⁺[∞]²,ℳ⁺[∞]³]
```
"""
struct Evolution <: AbstractEvolution
    "Number of target population."
    population  ::Int
    "Maximum possible number of infectives/removals."
    size        ::Int
    "List of potential AbstractInfections."
    infections  ::Vector{<:AbstractInfection}
    "List of potential removal incidents."
    removals    ::Vector{<:AbstractRemoval}
    "List of conditional removal incidents."
    cremovals   ::Vector{CRemoval}
    "Time-ordered list of potential incidences."
    chronology  ::Vector{<:AbstractIncident}
    "Time-ordered list of states forming trajectory."
    trajectory  ::Vector{SIR}
    "Time-ordered list of incidents on trajectory."
    history     ::Vector{AbstractIncident}
    "Initial state."
    initial     ::SIR
    "Starts of infectious intervals."
    start       ::Vector{AbstractInfection}
    "Finishes of infectious intervals."
    finis       ::Vector{AbstractRemoval}
    "Starting time of epidemic."
    t0          ::Real
    "Duration of epidemic."
    duration    ::Real

@doc """
An `Evolution` can be constructed using only an `initial` state 
and an `AbstractInnovation`.

### Example
```jldoctest
initial    = SIR(0, 2, 1, 0)
population = initial.n
infections = [NF(0.7,1,2), P(0.5,1,2)]
removals   = [R(0.2, 3), R(0.1, 2)] 
cremovals  = [C(0.0, 1), C(0.05, 2)]
innov      = Innovation(population, infections, removals, cremovals)
Evolution(initial, innov)

# output
Evolution(SIR₀.₀₀(2:1:0),
infections: OperativeInfection[𝒫₀.₅₀¹ᑉ²,𝒩₀.₇₀¹ᑉ²]
removals:   Removal[ℛ₀.₁₀²,ℛ₀.₂₀³]
cremovals:  CRemoval[𝒞₀.₀₀¹,𝒞₀.₀₅²]
chronology: AbstractIncident[𝒞₀.₀₀¹,𝒞₀.₀₅²,ℛ₀.₁₀²,ℛ₀.₂₀³,𝒫₀.₅₀¹ᑉ²,𝒩₀.₇₀¹ᑉ²]
trajectory: SIR[SIR₀.₀₀(2:1:0),SIR₀.₀₀(2:0:1)]
history:    AbstractIncident[𝒞₀.₀₀¹])
```
"""
function Evolution(initial_state::SIR, innovation::AbstractInnovation;
                   size::Int=0, t0::Real=-Inf, duration::Real=Inf)::Evolution
        # Need to check population == sum of initial.state entries
        population = innovation.population
        infections = innovation.infections
        removals   = innovation.removals
        cremovals  = innovation.cremovals   
        chronology = innovation.chronology
        trajectory, history = evolution(initial_state, innovation)
        start      = create_start(trajectory[1], history)
        finis      = create_finis(trajectory[1], history)
        if t0 == -Inf
            t0 = minimum(z.t for z in chronology)
        end
        if duration == Inf
            duration = maximum(z.t for z in chronology) - t0
        end
        return new(population, size, deepcopy(infections), deepcopy(removals), deepcopy(cremovals), 
                   chronology, trajectory, history, initial_state, start, finis, 
                   t0, duration)
    end
    
@doc """
An `Evolution` can be constructed using only an `initial` state 
and a `chronology` (a `Vector{AbstractIncident}` of `AbstractIncident`s
in increasing order).
### Example 
```jldoctest
initial    = SIR(0, 2, 1, 0)
population = initial.n
infections = [NF(0.7,1,2), P(0.5,1,2)]
removals   = [R(0.2, 3), R(0.1, 2)] 
cremovals  = [C(0.0, 1), C(0.05, 2)]
Evolution(initial, infections ∪ removals ∪ cremovals)

# output
Evolution(SIR₀.₀₀(2:1:0),
infections: AbstractInfection[𝒫₀.₅₀¹ᑉ²,𝒩₀.₇₀¹ᑉ²]
removals:   AbstractRemoval[ℛ₀.₁₀²,ℛ₀.₂₀³]
cremovals:  CRemoval[𝒞₀.₀₀¹,𝒞₀.₀₅²]
chronology: AbstractIncident[𝒞₀.₀₀¹,𝒞₀.₀₅²,ℛ₀.₁₀²,ℛ₀.₂₀³,𝒫₀.₅₀¹ᑉ²,𝒩₀.₇₀¹ᑉ²]
trajectory: SIR[SIR₀.₀₀(2:1:0),SIR₀.₀₀(2:0:1)]
history:    AbstractIncident[𝒞₀.₀₀¹])
```
"""
function Evolution(initial_state::SIR, chronology::Vector{<:AbstractIncident};
                   size::Int=0, t0::Real=-Inf, duration::Real=Inf)::Evolution
    innovation = Innovation(initial_state.n,
                        AIF[z for z ∈ chronology if z isa AIF],
                        AIR[z for z ∈ chronology if z isa AIR && !(z isa C)],
                        C[z for z ∈ chronology if z isa C],
                        )
    return Evolution(initial_state, innovation; size=size, t0=t0, duration=duration)
end

end

                        
# # ### (Conditioned) evolution for an $\SIR$ epidemic
"""

$(TYPEDFIELDS)

This implements _conditional_ evolution of an SIR epidemic 
based on a given [`Innovation`](@ref) 
for innovations,
and starting from a given [`SIR`](@ref) for initial state.
An error is raised if the resulting [`evolution`](@ref) activates
an [`AbstractRemoval`](@ref) incident which is not a [`CRemoval`](@ref).

It represents an entire simulation corresponding to a single step of _algorithmic_ time,
stored as a sequence of three **time-ordered** lists 
(realized and unrealized infections, unrealized removals, conditional removals),
initial state `initial`,
and also **computed** fields `chronology`, `trajectory` and `history`.
Note the implicit use of [`evolution`](@ref) (with the `conditioned` flag set to `true`)
to compute the `trajectory` and `history` fields,
and the implicit use of [`create_start`](@ref)
and [`create_finis`](@ref) 
to compute start and finish incidents
for infectious intervals.

It possesses extra fields `LFE`, `NFZ1`,  `NFZ2`, and `NFZ` which are respectively
the incidents involved in the laziest feasible evolution, the maxima _per_ time line
of times of `Removal`s occurring _before_ the epidemic trajectory as measured
by `start`, the monotonically increasing envelope of `NFZ1`, and the region which must
not be infected if we are not to violate conditioning on removals.

If field `size` is positive (in fact, no smaller than the total number of `CRemoval`s)
then this serves as a further constraint on the `initial` field.

The field `t0` (initial time) is either assigned as a keyword parameter or computed using 
`initial`.

The field `duration` (length of time period of evolution) is either assigned as a keyword parameter or computed using 
`initial` and `chronology`.

The fundamental constructor of `CEvolution` uses `deepcopy` for the fields `infections`, 
`removals`, and `cremovals` to avoid embarrassing bugs if the source lists are later modified!

There are three different derived constructors discussed below:

* updating an [`AbstractEvolution`](@ref) using a candidate `Innovation` (preferred),
* using an [`Innovation`](@ref), 
* using a `chronology` of incidents,

### Example
We begin with illustration of a chronology (we will repeat this construction below!).
```jldoctest CEvolution_setup
initial    = SIR(0.0, 2, 1, 0)
population = initial.n
infections = [NF(0,2,3), XI(0.2, 2, 3), I(0.7,1,2), P(0.5,1,2)]
removals   = [R(0.1, 1), KR(0.2, 3), R(0.1, 2)]
cremovals  = [C(0.0, 1)]
chronology = infections ∪ removals ∪ cremovals

# output
AbstractIncident[𝒩₀.₀₀²ᑉ³,𝒳₀.₂₀²ᑉ³,ℐ₀.₇₀¹ᑉ²,𝒫₀.₅₀¹ᑉ²,ℛ₀.₁₀¹,𝒦₀.₂₀³,ℛ₀.₁₀²,𝒞₀.₀₀¹]
```
"""
struct CEvolution <: AbstractEvolution
    "Number of target population."
    population ::Int
    "Maximum possible number of infectives/removals."
    size       ::Int
    "List of potential AbstractInfections."
    infections ::Vector{<:AbstractInfection}
    "List of potential removal incidents."
    removals   ::Vector{<:AbstractRemoval}
    "List of conditional removal incidents."
    cremovals  ::Vector{CRemoval}
    "Time-ordered list of potential incidences."
    chronology ::Vector{<:AbstractIncident}
    "Time-ordered list of states forming trajectory."
    trajectory ::Vector{SIR}
    "Time-ordered list of incidents on trajectory."
    history    ::Vector{AbstractIncident}
    "Initial state."
    initial    ::SIR
    "Starts of infectious intervals."
    start      ::Vector{AbstractInfection}
    "Finishes of infectious intervals."
    finis      ::Vector{AbstractRemoval}
    # Next four fields are special to `CEvolution`
    "Incidents forming least feasible evolution."
    LFE        ::Vector{AbstractIncident}
    "No-fly zone (I)."
    NFZ1       ::Vector{Real}
    "No-fly zone (II)."
    NFZ2       ::Vector{Real}
    "No-fly zone (III) -- final version."
    NFZ        ::Vector{Real}
    # Previous four fields are special to `CEvolution`
    "Starting time of epidemic."
    t0         ::Real
    "Duration of epidemic."
    duration   ::Real

@doc """
This is the first way to construct a [`CEvolution`](@ref): 
updating an [`AbstractEvolution`](@ref) using a candidate `Innovation`.
The procedure is as follows:

1. Test for compatibility between `ev` and `iv`:  
    * Check the `cremoval` lists have the same length;
    * Check the `cremoval` lists generate the same times ('t' field).
2. Use [`inactive_removals`](@ref) to form the new `removals` list by selecting only those `AbstractRemoval`s from `iv.removals` which will not be activated. Type is changed to [`KilledRemoval`](@ref)
for an `AbstractRemoval` occurring after removal time for the corresponding time line. Note that the function discards `Removal`s (as opposed to `CRemoval`s) which _would_ be activated. 
3. Form the new `cremovals` list using [`resulting_cremovals`](@ref), by choosing from `iv.cremovals` if activated, otherwise staying with `ev.cremovals`.
4. Compute `LFE`. Note `cremovals` has already been computed in step 3. Compute `perpetuated_infections` as perpetuations of infections from `LFE` which are original infections.
5. Compute time of last removal per time line (`NFZ1`) and monotonically non-decreasing envelope (`NFZ2`):  
    * select out those `AbstractRemoval`s occurring before actual removal time on each time line;
    * compute `NFZ1`;
    * and generate `NFZ2`.
6. Now use `compute_nofly` to compute the "no fly zone".
7. Then generate the next `CEvolution` using the new `removals` and `cremovals` lists, the new `processed_infections` list, and associated lists `LFE`, `NFZ1`, `NFZ2` and `NFZ`.


### Example
```jldoctest CEvolution_setup
initial    = SIR(0.0, 2, 1, 0)
population = initial.n
infections = [NF(0,2,3), XI(0.2, 2, 3), I(0.7,1,2), P(0.5,1,2)]
removals   = [R(0.1, 1), KR(0.2, 3), R(0.1, 2)]
cremovals  = [C(0.0, 1)]
chronology = infections ∪ removals ∪ cremovals
ev = CEvolution(initial, chronology) ;
candidate = Innovation(population, I[], R[], cremovals) ;
CEvolution(ev, candidate)

# output
CEvolution(SIR₀.₀₀(2:1:0),
infections: AbstractInfection[]
removals:   AbstractRemoval[]
cremovals:  CRemoval[𝒞₀.₀₀¹]
chronology: AbstractIncident[𝒞₀.₀₀¹]
trajectory: SIR[SIR₀.₀₀(2:1:0),SIR₀.₀₀(2:0:1)]
history:    AbstractIncident[𝒞₀.₀₀¹])
```

Note also the abbreviation of `CEvolution(ev, candidate)`
as `ev ⋄ candidate`.

We also cover here two ways in which exceptions can be raised.
(We omit a third: **it is an error** not to specify any conditioned removals!)

#### What happens on missing a conditioned removal:
```jldoctest CEvolution_setup
cremovals1 = sort(cremovals ∪ [C(0.0, 2)]) ;
innov = Innovation(population, Infection[], Removal[], cremovals1) ;
CEvolution(initial, innov)

# output
ERROR: [MissedCRemoval] The (conditioned) evolution failed to employ CRemoval(0.0, 2)
```

#### What happens on employing an (unconditioned) removal:
```jldoctest CEvolution_setup
removals   = [R(0.1, 1), R(0.1, 2)] ;
cremovals  = [C(0.2, 1)] ;
innov      = Innovation(population, infections, removals, cremovals) ;
CEvolution(initial, innov)

# output
ERROR: [EmployedRemoval] The (conditioned) evolution wrongly employed Removal(0.1, 1)
```
"""
function CEvolution(ev::AbstractEvolution, iv::AbstractInnovation; 
                    t0::Real=-Inf, duration::Real=Inf)::CEvolution
    # import EpidemicsCFTP: inactive_removals,
    #                       resulting_cremovals,
    #                       laziest_feasible_evolution,
    #                       compute_nofly
    
    # Sanity checks: `CRemoval`s of `ev` and `iv` must agree up to marks.
    @assert length(ev.cremovals) == length(iv.cremovals)
    @assert all(x.t == y.t for (x,y) ∈ zip(ev.cremovals, iv.cremovals))
    
    size = (ev isa CEvolution ? ev.size : 0)
    
    # Extract only those `Removal`s that avoid activation: classify as
    # `KilledRemoval`s if in removed zone.
    removals = inactive_removals(ev, iv)
    
    # Use `iv` to propose re-marks for `CRemoval`s of `ev`.
    recomputed_cremovals  = resulting_cremovals(ev, iv.cremovals)
    
    t0 = ((t0 == -Inf) ? ev.initial.t : t0)                                 # <1>
    if duration==Inf                                                        # <2>
        duration = (isempty(recomputed_cremovals) ? 0.0 
                    : maximum(z.t for z in recomputed_cremovals)) - t0
    end
    # Compute `LFE`.
    LFE = laziest_feasible_evolution(duration, ev, iv, recomputed_cremovals)
    perpetuated_infections = P[z for z ∈ LFE if z isa P] 
    
    # Compute `NFZ` part (I).
    NFZ1 = repeat([t0], ev.initial.n)                                       # <3>
    for z ∈ [z for z ∈ removals if z < ev.finis[z.target]]
        NFZ1[z.target] = max(NFZ1[z.target], z.t)
    end
    NFZ2 = accumulate(max, NFZ1)

    # Compute `NFZ` part (II).
    processed_infections, nofly_bound =                                     # <4>
        compute_nofly(ev, iv.infections ∪ perpetuated_infections, NFZ2)
    
    # Return the new `CEvolution`: NOTE it is built using a new `Innovation` `iv_mod`!
    iv_mod = Innovation(ev.initial.n, processed_infections, removals, recomputed_cremovals)
    return CEvolution(ev.initial, iv_mod; LFE=LFE, NFZ1=NFZ1, NFZ2=NFZ2,
                      NFZ=nofly_bound, size=size, t0=t0, duration=duration)
end
# 1. If not otherwise specified, 
# the initial time `t0` is reset to the time of the `initial` state.
# 2. If not otherwise specified, 
# the `duration` is set to the time of the last `CRemoval`, or to `0.0`
# if there are no `CRemovals`.
# 3. Initial computation of `NFZ2`, a **list of times** 
# indexed by time line ("level"), where each time is initially defined as
# the supremum of times of **inactivated** `Removal`s at given level or 
# below. So the envelope increases monotonically with level.
# 4. The logic of the calculations in `compute_nofly` requires
# very careful attention!

@doc """
This is the second way to construct a [`CEvolution`](@ref): 
using a `chronology` (a vector of [`AbstractIncident`](@ref)s).
**Note** that `LFE`, `NFZ1`, `NFZ2`, `NFZ` are not computed here
and their default values are empty lists.
### Example
```jldoctest CEvolution_setup
initial    = SIR(0.0, 2, 1, 0)
population = initial.n
infections = [NF(0,2,3), XI(0.2, 2, 3), I(0.7,1,2), P(0.5,1,2)]
removals   = [R(0.1, 1), KR(0.2, 3), R(0.1, 2)]
cremovals  = [C(0.0, 1)]
chronology = infections ∪ removals ∪ cremovals

ev = CEvolution(initial, chronology, NFZ1=[0.5])
ev.NFZ1 == Real[0.5]

# output
true
```
"""
function CEvolution(initial_state::SIR, chronology::Vector{AbstractIncident}; 
                    LFE=AbstractIncident[], NFZ1=Real[], NFZ2=Real[], NFZ=Real[], 
                    size::Int=0, t0::Real=-Inf, duration::Real=Inf)
        innovation = Innovation(initial_state.n,
                    AbstractInfection[z for z ∈ chronology if z isa AbstractInfection],
                    AbstractRemoval[z for z ∈ chronology if z isa AbstractRemoval && !(z isa CRemoval)],
                    CRemoval[z for z ∈ chronology if z isa CRemoval]
                    )
    return CEvolution(initial_state, innovation, LFE=LFE, NFZ1=NFZ1, NFZ2=NFZ2, NFZ=NFZ, 
                      size=size, t0=t0, duration=duration)
end

@doc """
This is the third way:
employing an [`Innovation`](@ref).
**Note** that `LFE`, `NFZ1`, `NFZ2`, `NFZ` are not computed here
and their default values are empty lists.
### Example
```jldoctest CEvolution_setup
initial    = SIR(0.0, 2, 1, 0)
population = initial.n
infections = [NF(0,2,3), XI(0.2, 2, 3), I(0.7,1,2), P(0.5,1,2)]
removals   = [R(0.1, 1), KR(0.2, 3), R(0.1, 2)]
cremovals  = [C(0.0, 1)]
chronology = infections ∪ removals ∪ cremovals

innov      = Innovation(population, infections, removals, cremovals) 
CEvolution(initial, innov)

# output
CEvolution(SIR₀.₀₀(2:1:0),
infections: AbstractInfection[𝒩₀.₀₀²ᑉ³,𝒳₀.₂₀²ᑉ³,𝒫₀.₅₀¹ᑉ²,ℐ₀.₇₀¹ᑉ²]
removals:   AbstractRemoval[ℛ₀.₁₀¹,ℛ₀.₁₀²,𝒦₀.₂₀³]
cremovals:  CRemoval[𝒞₀.₀₀¹]
chronology: AbstractIncident[𝒩₀.₀₀²ᑉ³,𝒞₀.₀₀¹,ℛ₀.₁₀¹,ℛ₀.₁₀²,𝒳₀.₂₀²ᑉ³,𝒦₀.₂₀³,𝒫₀.₅₀¹ᑉ²,ℐ₀.₇₀¹ᑉ²]
trajectory: SIR[SIR₀.₀₀(2:1:0),SIR₀.₀₀(2:0:1)]
history:    AbstractIncident[𝒞₀.₀₀¹])
```
"""
function CEvolution(initial_state::SIR, innovation::AbstractInnovation;
                    LFE=AbstractIncident[], NFZ1=Real[], NFZ2=Real[], NFZ=Real[], 
                    size::Int=0, t0::Real=-Inf, duration::Real=Inf)
    # Need to check population == sum of `initial_state` entries
    population          = innovation.population
    infections          = innovation.infections
    removals            = innovation.removals
    cremovals           = innovation.cremovals   
    chronology          = innovation.chronology
    trajectory, history = evolution(initial_state, innovation, conditioned=true)
    start               = create_start(trajectory[1], history)
    finis               = create_finis(trajectory[1], history)
    if t0 == -Inf
        t0 = minimum(z.t for z in chronology)
    end
    if duration == Inf
        duration = maximum(z.t for z in chronology) - t0
    end
        
    return new(population, size, deepcopy(infections), deepcopy(removals), deepcopy(cremovals),
               chronology, trajectory, history, initial_state, start, finis,
               LFE, NFZ1, NFZ2, NFZ,
               t0, duration)
end

end

# ### Innovation starts
"""


This abstract type holds information which can be generated by `rand`, and
then in turn can be combined with a `CEvolution` using `⋄` to generate
a proposal of a new `initial` state whose acceptance depends on whether
the `CEvolution` meets required conditions when started with the proposal.
"""
abstract type AbstractInnovationStart end

"""

$(TYPEDFIELDS)
    
The `InnovationStart_IS` information is a proposal of a positive integer to be used for the infection field
for the `SIR` for the new initial state, accompanied by a specific `Categorical` distribution
to be used as prior to evaluate the proposal. Combined with a test
that the result leads to a valid `CEvolution`,
this carries out the equivalent of an independence sampler move (the acronym `_IS`
refers to "Independence Sampler").
### Example
```jldoctest
prior = Categorical(Real[0.8, 0.2])
InnovationStart_IS(prior, 1)

# output

InnovationStart_IS(Categorical(Real[0.8, 0.2]), 1)
```
"""
struct InnovationStart_IS <: AbstractInnovationStart
    prior    ::Categorical
    proposal ::Int

function InnovationStart_IS(prior::Categorical, proposal::Int)::InnovationStart_IS
   return new(prior, proposal)
end    

@doc """
Shortcut: supply the vector of probabilities
defining the required `Categorical` distribution.
### Example
```jldoctest; setup = :(using EpidemicsCFTP)
prob=Real[0.7, 0.3]
InnovationStart_IS(prob, 1)

# output

InnovationStart_IS(Categorical(Real[0.7, 0.3]), 1)
```
"""
function InnovationStart_IS(prob::Vector{<: Real}, proposal::Int)::InnovationStart_IS
   return new(Categorical(prob), proposal)
end
end

"""
The `InnovationStart_sRWM` information is again
simply a specific `Categorical` distribution `prior`
to be used in constructing a new proposal for the initial state,
on range of integer values `1:nmax`.
However using `rand` on this generates a `shift` `±1` equiprobably (hence `s` for "symmetric")
and uses a `Uniform(0,1)` `mark` to test whether to accept this `shift`,
according to a (simple) Random Walk Metropolis test.

Combined with a test
that the result leads to a valid `CEvolution`,
this carries out the equivalent of a
Random Walk Metropolis sampler move (the suffix `_RWM`
refers to Random Walk Metropolis Sampler!).
### Example
```jldoctest
prior = Categorical(Real[0.8, 0.2])
InnovationStart_sRWM(prior, 0.5, 1)

# output

InnovationStart_sRWM(Categorical(Real[0.8, 0.2]), 0.5, 1, 2)
```
"""
struct InnovationStart_sRWM <: AbstractInnovationStart
    prior ::Categorical
    mark  ::Real
    shift ::Int
    nmax  ::Int

function InnovationStart_sRWM(prior::Categorical, mark::Real, shift::Int)::InnovationStart_sRWM
    return new(prior, mark, shift, ncategories(prior))
end    

@doc """
Shortcut: supply the vector of probabilities
defining the required `Categorical` distribution
and (by default) .
### Example
```jldoctest; setup = :(using EpidemicsCFTP)
prob=Real[0.7, 0.3]
InnovationStart_sRWM(prob, 0.5, 1)

# output

InnovationStart_sRWM(Categorical(Real[0.7, 0.3]), 0.5, 1, 2)
```
"""
function InnovationStart_sRWM(prob::Vector{<: Real}, mark::Real, shift::Int)::InnovationStart_sRWM
   return new(Categorical(prob), mark, shift, length(prob))
end
end


"""The `InnovationStart_aRWM` information is again
simply a specific `Categorical` distribution `prior`
to be used in constructing a new proposal for the initial state,
on range of integer values `1:nmax`.
Using `rand` on this generates a `shift` `±1` _not_ equiprobably (hence `a` for "asymmetric":
`ρ` is the probability of `-`)
and uses a `Uniform(0,1)` `mark` to test whether to accept this `shift`,
according to a (simple) Random Walk Metropolis test.

Combined with a test
that the result leads to a valid `CEvolution`,
this carries out the equivalent of a
Random Walk Metropolis sampler move (the suffix `_RWM`
refers to Random Walk Metropolis Sampler!).
### Example
```jldoctest
prior = Categorical(Real[0.8, 0.2])
InnovationStart_aRWM(prior, 0.9, 0.5, 1)

# output

InnovationStart_aRWM(Categorical(Real[0.8, 0.2]), 0.9, 0.5, 1, 2)
```
"""
struct InnovationStart_aRWM <: AbstractInnovationStart
    prior ::Categorical
    ρ     ::Real
    mark  ::Real
    shift ::Int
    nmax  ::Int

function InnovationStart_aRWM(prior::Categorical, ρ::Real, mark::Real, shift::Int)::InnovationStart_aRWM
    return new(prior, ρ, mark, shift, ncategories(prior))
end    

@doc """
Shortcut: supply the vector of probabilities
defining the required `Categorical` distribution
and (by default) .
### Example
```jldoctest; setup = :(using EpidemicsCFTP)
prob=Real[0.7, 0.3]
InnovationStart_aRWM(prob, 0.9, 0.5, 1)

# output

InnovationStart_aRWM(Categorical(Real[0.7, 0.3]), 0.9, 0.5, 1, 2)
```
"""
function InnovationStart_aRWM(prob::Vector{<: Real}, ρ::Real, mark::Real, shift::Int)::InnovationStart_aRWM
   return new(Categorical(prob), ρ, mark, shift, length(prob))
end
end

"""
Internal dictionary holding strings to supply textual 
representations _via_ the `kind` field of various 
concrete incidents.
"""
TextualRepresentation = Dict(
    Removal           => "ℛ",
    CRemoval          => "𝒞",
    KilledRemoval     => "𝒦",
    RemovalMarker     => "ℳ⁺",
    Infection         => "ℐ",
    PInfection        => "𝒫",
    NoFlyInfection    => "𝒩",
    KilledInfection   => "𝒦",
    ExpungedInfection => "𝒳", 
    InfectionMarker   => "ℳᑉ",
        )
