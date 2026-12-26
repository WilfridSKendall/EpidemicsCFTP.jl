
```@setup typehierarchy
include("../src/tree-setup.jl")
```

# Representing different kinds of environments
[`AbstractEnvironment`](@ref) is a generic type representing specific collections of lists of `infections`,
`removals` and `cremovals` (conditioned removals).
Here is its sub-type hierarchy:
```@example typehierarchy
typehierarchy_recursion(AbstractEnvironment)  # hide
```

Two abstract sub-types
[`AbstractInnovation`](@ref)
and
[`AbstractEvolution`](@ref) distinguish between collections determining 
on the one hand
innovations in algorithmic time,
and on the other hand actual evolutions of the S-I-R epidemic.

Instances should always possess fields as given in the table. 

| _Field name_ | _Type_                      |              | _Further remarks_                 |
|:-------------|:----------------------------|:-------------|:----------------------------------|
| `infections` | `Vector{AbstractInfection}` |              | ordered list                      |
| `removals`   | `Vector{AbstractRemoval}`   |              | ordered list                      |
| `cremovals`  | `Vector{CRemoval}`          |              | ordered list if nonempty          |
| `chronology` | `Vector{AbstractIncident}`  | **computed** | ordered union of previous 3 lists |

```@docs
AbstractEnvironment
```

```@docs
AbstractInnovation
```
```@docs

AbstractEvolution
```

# Two kinds of `AbstractInnovation`
[`AbstractInnovation`](@ref) has one sub-type:
`Innovation` fills the lists of an abstract environment with (typically simulated) contents
of lists of the requisite infections or removals. 
Instances should always possess fields as given in the table. 

| _Field name_ | _Type_                      |              | _Further remarks_                 |
|:-------------|:----------------------------|:-------------|:----------------------------------|
| `infections` | `Vector{AbstractInfection}` |              | ordered list                      |
| `removals`   | `Vector{AbstractRemoval}`   |              | ordered list                      |
| `cremovals`  | `Vector{CRemoval}`          |              | ordered list if nonempty          |
| `chronology` | `Vector{AbstractIncident}`  | **computed** | ordered union of previous 3 lists |

```@docs
Innovation
Innovation(::Int, ::Vector{<:AbstractInfection}, ::Vector{<:AbstractRemoval}, ::Vector{CRemoval})
Innovation(::Int, ::Vector{<:AbstractInfection}, ::Vector{<:AbstractRemoval})
Innovation(::Int, ::Vector{AbstractIncident})
```

!!! note
    `size`, `α`, and `β` are initialized at unrealistic negative values
    while `t0` and `duration` are initialized at unrealistic infinite values.
    If they are used (for example for random generation)
    then there is a need to test that they have been assigned realistic values.

!!! warning
    Consider testing whether `duration`, `α` and `β` (here and elsewhere) are positive!

# Two kinds of `AbstractEvolution`
[`AbstractEvolution`](@ref) has two sub-types:
`Evolution` carries out the simulation of an epidemic from a given initial `SIR` value,
based on an [`Innovation`](@ref). 
`CEvolution` does the same, but returns an error if it violates conditioning 
in the way it treats [`AbstractRemoval`](@ref)s.
(This distinctive behaviour is implemented in the [`evolution`](@ref) function
when keyword `conditioned` is `true`.)

!!! warning
    Consider testing whether `duration` (here and elsewhere) is positive!

Instances should always possess fields as given in the table.

| _Field name_  | _Type_                       |              | _Specific to_     | _Further remarks_ |
|:--------------|:-----------------------------|:-------------|:------------------|:------------------|
| `initial`     | `SIR`                        |              |                   |                   |
| `infections`  | `Vector{AbstractInfection}`  |              |                   | ordered list      |
| `removals`    | `Vector{AbstractRemoval}`    |              |                   | ordered list      |
| `cremovals`   | `Vector{CRemoval}`           |              |                   | ordered list      |
| `chronology`  | `Vector{AbstractIncident}`   | **computed** |                   | ordered list      |
| `trajectory`  | `Vector{SIR}`                | **computed** |                   | ordered list      |
| `history`     | `Vector{AbstractIncident}`   | **computed** |                   | ordered list      |
| `start`       | `Vector{AbstractInfection}`  | **computed** |                   | list              |
| `finis`       | `Vector{AbstractRemoval}`    | **computed** |                   | list              |
| `LFE `        | `Vector{SIR}`                | **computed** | `CEvolution`      | ordered list      |
| `NFZ1`        | `Vector{Real}`               | **computed** | `CEvolution`      | ordered list      |
| `NFZ2`        | `Vector{Real}`               | **computed** | `CEvolution`      | ordered list      |
| `NFZ`         | `Vector{Real}`               | **computed** | `CEvolution`      | ordered list      |
| `size`        | `Int`                        | **keyword**  | `                 | ignored if `0`    |
| `t0`          | `Real`                       | **keyword**  | `                 | computed if `-∞`  |
| `duration`    | `Real`                       | **keyword**  | `                 | computed if `∞`   |
!!! note
    these field names correspond to the terminology of [ConnorKendall-2026](@citet) with one exception.
    In this `julia` implementation, `history` represents only the 
    (chronologically ordered) list of activated incidents: 
    however in [Connor and Kendall](@cite ConnorKendall-2026)
    the activated incident list
    invariably occurs in combination with the initial process state, 
    making it expositionally convenient there
    the history as a _tuple_ formed by (a) the initial process state
    and (b) the list of activated incidents.

# Unconditioned `Evolution`
```@docs
Evolution
Evolution(::SIR, ::Innovation)
Evolution(::SIR, ::Vector{AbstractIncident})
```

!!! note
    The fundamental constructor of `Evolution` uses `deepcopy` 
    for the fields `infections`, `removals`, and `cremovals` 
    to avoid embarrassing bugs if the source lists are later modified!


# Conditioned `CEvolution`
```@docs
CEvolution
CEvolution(::AbstractEvolution, ::Innovation)
CEvolution(::SIR, ::Vector{AbstractIncident})
CEvolution(::SIR, ::Innovation)
```

# Representing Innovations for initial states
[`AbstractInnovationStart`](@ref) is a generic type representing specific
innovations for proposals to change the starting value of the S-I=R epidemic.
Here is its sub-type hierarchy:
```@example typehierarchy
typehierarchy_recursion(AbstractInnovationStart)  # hide
```

```@docs
AbstractInnovationStart
InnovationStart_IS
InnovationStart_IS(::Vector{<: Real}, ::Int)
InnovationStart_sRWM
InnovationStart_sRWM(::Vector{<: Real}, ::Real, ::Int)
InnovationStart_aRWM
InnovationStart_aRWM(::Vector{<: Real}, ::Real, ::Real, ::Int)
```

