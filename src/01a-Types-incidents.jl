# Types for various incidents
# -------------------------------

# Incidents
# ---------#
"""
Represents an abstract incident or a state as occurring
at a time specified by a `Real` number `t`.
Concrete sub-types must possess a field `t<:Real` (used by function [`isless`](@ref).
This uses [`EpidemicsCFTP.Removal_order`](@ref)
and `target` and `infectee` marks
to produce a total ordering extending the partial ordering 
(by time) of lists of `AbstractTimedOccurrence` entities.
"""
abstract type AbstractTimedOccurrence end

# Abstract incident
# -------------------------------
"""
Sub-type of [`AbstractTimedOccurrence`](@ref).

Expects a field `kind` which is a `String`,
used by function `show`
to represent the particular kind of incident
symbolically. Data for the `kind` field are held in the
internal dictionary [`TextualRepresentation`](@ref).

The submodule [`abbreviations`](@ref EpidemicsCFTP.abbreviations) abbreviates `AbstractIncident` as `AI`.
"""
abstract type AbstractIncident <: AbstractTimedOccurrence end

# AbstractIncidents representing removals
# -------------------------------
"""
Represents an abstract removal using a sub-type of [`AbstractIncident`](@ref).  
It inherits requirement for a field `t<:Real` from `AbstractTimedOccurrence`).  
It also expects field `target<:Int`.

If the potential removal is to become realized 
then `target` must index a time line which is infectious just before time `t`.

The submodule [`abbreviations`](@ref EpidemicsCFTP.abbreviations) abbreviates `AbstractRemoval` as `AIR`.
"""
abstract type AbstractRemoval <: AbstractIncident end

"""
Represents an _operative_ abstract removal using a sub-type of [`AbstractRemoval`](@ref).
It inherits the field `t<:Real` from `AbstractTimedOccurrence`. 
It also expects a field `target<:Int`.

The `target` field labels the timeline being considered as host for the removal incident:
it must be a positive integer.  

The `OperativeRemoval` is realized if the specified timeline is infectious just before time `t`.
If the potential removal is to become realized 
then `target` must index a time line which is infectious just before the removal.
"""
abstract type OperativeRemoval <: AbstractRemoval end

"""
Represents a _nonoperative_ abstract removal using a sub-type of [`AbstractRemoval`](@ref).
It inherits a field `t<:Real` from `AbstractTimedOccurrence`. 
It also expects a field `target<:Int`.

The `target` field labels the timeline being considered as host for the removal incident:
it must be a positive integer.  

Such an incident will never be realized.
"""
abstract type NonOperativeRemoval <: AbstractRemoval end

# AbstractIncidents representing infections
# -------------------------------
"""
Represents an abstract infection using a sub-type of [`AbstractIncident`](@ref),
inheriting a field `t<:Real` from `AbstractTimedOccurrence`).  
It also expects fields `target<:Int` and `infectee<:Int`,
such that `target < infectee`.

Under conditioning on removals,
we distinguish between `AbstractInfection` instances which _may_ be
activated (`OperativeInfection`) and those which should not _ever_ be
activated (`NonoOperativeInfection`), because their targets are
on "removed" portions of time lines or because they would if activated
lead to removal of inactivated `Removal` incidents.

The submodule [`abbreviations`](@ref EpidemicsCFTP.abbreviations) abbreviates `AbstractInfection` as `AIF`.
"""
abstract type AbstractInfection <: AbstractIncident end

"""
Represents an _operative_ abstract infection using a sub-type of [`AbstractInfection`](@ref).
It inherits a field `t<:Real` from [`AbstractTimedOccurrence`](@ref). 
It also expects fields `target<:Int` and `infectee<:Int`,
such that `target < infectee`.

If the potential infection is to become realized 
then `target` must index a time line which is infectious, 
and `infectee` must index the susceptible time line of smallest
index, both measured just before time `t`.

In particular, if there is no timeline which is susceptible
just before time `t` then the infection cannot be realized
whatever the value of `target`.
"""
abstract type OperativeInfection <: AbstractInfection end

"""
Represents a _non-operative_ abstract infection using a sub-type of [`AbstractInfection`](@ref).
It inherits a field `t<:Real` from [`AbstractTimedOccurrence`](@ref).  
It also expects fields `target<:Int` and `infectee<:Int`,
such that `target < infectee`.

Such an incident will never be realized.
"""
abstract type NonOperativeInfection <: AbstractInfection end


# Actual removals
# -------------------------------
"""
Implements a potential removal using a sub-type of [`OperativeRemoval`](@ref).  
The `target` field labels the timeline being considered as host for the removal incident: it must be a positive integer.  
The `Removal` is realized if the specified timeline is infectious just before time `t`.

If activated in course of evolution of a conditioned epidemic then an error will be raised.

The submodule [`abbreviations`](@ref EpidemicsCFTP.abbreviations) abbreviates `Removal` as `R`.
### Fields
$(TYPEDFIELDS)
### Example
```jldoctest; setup = :(using EpidemicsCFTP)
julia> Removal(0.1, 4)
ℛ₀.₁₀⁴
```
"""
struct Removal <: OperativeRemoval
    "String representation using `ℛ`"
    kind::String     
    "Time of occurrence of R"
    t::Float64
    "Timeline whose infection yields activation"
    target::Int

    function Removal(t::Real, target::Int)
        noun = "Removal($t, $target)"
        return (target ≤ 0 ? 
                throw(DomainError(noun, "non-positive mark")) :
                new(TextualRepresentation[Removal], float(t), target))
    end

    function Removal(z::AbstractRemoval)
        return Removal(z.t, z.target)
    end
end

"""
Represents a conditioned removal using a sub-type of [`OperativeRemoval`](@ref), similar to `Removal`.
The `target` field should always index a time line which is currently infectious 
(a partly deterministic constraint, since the epidemic is conditional on observation of the times of all removals).

The submodule [`abbreviations`](@ref EpidemicsCFTP.abbreviations) abbreviates `CRemoval` as `C`.
### Fields
$(TYPEDFIELDS)
### Example
```jldoctest
julia> CRemoval(0.1, 4)
𝒞₀.₁₀⁴
```
"""
struct CRemoval <: OperativeRemoval
    "String representation using `𝒞`"
    kind::String     
    "Time of occurrence of C"
    t::Float64
    "Timeline whose infection yields activation"
    target::Int

    function CRemoval(t::Real, target::Int) 
        noun = "CRemoval($t, $target)"
        return (target ≤ 0 ? 
                throw(DomainError(noun, "non-positive mark")) :
                new(TextualRepresentation[CRemoval], float(t), target))
    end

@doc """
Converts an [`AbstractRemoval`](@ref) to a `CRemoval`. 

### Example
```jldoctest
julia> CRemoval(R(0.1, 4))
𝒞₀.₁₀⁴
```
"""
function CRemoval(z::AbstractRemoval)::CRemoval
    return CRemoval(z.t, z.target)
end
end


"""
Implements a removal which can never be activated using a sub-type of [`AbstractRemoval`](@ref).  
The `target` field labels the timeline being considered as host for the removal incident: it must be a positive integer.  

A `KilledRemoval` is created (always by conversion) only in the methods:

* [`EpidemicsCFTP.kill_irrelevant_removals`](@ref) 
* and [`EpidemicsCFTP.inactive_removals`](@ref) 
and it should be the case that `KilledRemoval`s are precisely those
`AbstractRemoval`s which have `target` in the removal zone.


The submodule [`abbreviations`](@ref EpidemicsCFTP.abbreviations) abbreviates `KilledRemoval` as `KR`.
### Fields
$(TYPEDFIELDS)
### Example
```jldoctest
julia> KilledRemoval(0.1, 4)
𝒦₀.₁₀⁴
```
"""
struct KilledRemoval <: NonOperativeRemoval
    "String representation using `𝒦`"
    kind::String     
    "Time of occurrence of KR"
    t::Float64
    "Timeline whose infection yields activation"
    target::Int

function KilledRemoval(t::Real, target::Int)
    noun = "KilledRemoval($t, $target)"
    return (target ≤ 0 ? 
            throw(DomainError(noun, "non-positive mark")) :
            new(TextualRepresentation[KilledRemoval], float(t), target))
end

@doc """
Converts an [`AbstractRemoval`](@ref) to a `KilledRemoval`. 

### Example
```jldoctest
julia> KilledRemoval(R(0.1, 4))
𝒦₀.₁₀⁴
```
"""
function KilledRemoval(z::AbstractRemoval)::KilledRemoval
    return KilledRemoval(z.t, z.target)
end
end

"""
Marker normally placed at the end of an epidemic to signal completion of infected time lines.

The submodule [`abbreviations`](@ref EpidemicsCFTP.abbreviations) abbreviates `RemovalMarker` as `RM`.
### Fields
$(TYPEDFIELDS)
### Example
```jldoctest
julia> RemovalMarker(0.1, 4)
ℳ⁺₀.₁₀⁴
```
"""
struct RemovalMarker <: NonOperativeRemoval
    "String representation using `ℳ`"
    kind      ::String
    "Time of occurrence of RM"
    t         ::Float64
    "Time of occurrence of RM"
    target    ::Int
    
    function RemovalMarker(t::Real, target::Int)
        noun = "RemovalMarker($t, $target)"
        return (target ≤ 0 ? 
                throw(DomainError(noun, "non-positive mark")) :
                new(TextualRepresentation[RemovalMarker], float(t), target))
    end

@doc """
Converts an [`AbstractRemoval`](@ref) to a `RemovalMarker`.

### Example
```jldoctest
julia> RemovalMarker(R(0.1, 4))
ℳ⁺₀.₁₀⁴
```
"""
function RemovalMarker(z::AbstractRemoval)::RemovalMarker
    return RemovalMarker(z.t, z.target)
end
end


# Actual infections
# -------------------------------
"""
Represents a potential infection using a sub-type of [`OperativeInfection`](@ref),
using mark time `t` and another mark `target` and a further mark `infectee`.
Marks `target` and `infectee` must be positive integers with `target < infectee`.

The submodule [`abbreviations`](@ref EpidemicsCFTP.abbreviations) abbreviates `Infection` as `I`.
### Fields
$(TYPEDFIELDS)
### Example
```jldoctest
julia> Infection(0.2, 1, 2)
ℐ₀.₂₀¹ᑉ²
```
"""
struct Infection <: OperativeInfection
    "String representation using `ℐ`"
    kind::String
    "Time of occurrence of I"
    t::Float64
    "Timeline needing to be lowest susceptible"
    target::Int
    "Timeline whose infection yields activation"
    infectee::Int

    function Infection(t::Real, target::Int, infectee::Int)
        noun = "Infection($t, $target, $infectee)"
        if infectee ≤ target
            throw(DomainError(noun, "disordered marks"))
        elseif target ≤ 0
            throw(DomainError(noun, "non-positive mark(s)"))
        else
            return new(TextualRepresentation[Infection], float(t), target, infectee)
        end
    end

@doc """
Converts an [`AbstractInfection`](@ref) to an `Infection`.

### Example
```jldoctest
julia> Infection(I(0.2, 1, 2))
ℐ₀.₂₀¹ᑉ²
```
"""
function Infection(z::AbstractInfection)::Infection
    Infection(z.t, z.target, z.infectee)
end
end

"""
Represents a perpetuated infection using a sub-type of [`OperativeInfection`](@ref)
which is identical to `Infection` but with a different name.
Intended to identify an `Infection` from a previous iteration of the CFTP
algorithm which has had to be carried over to avoid failure to activate
a `CRemoval`.

The submodule [`abbreviations`](@ref EpidemicsCFTP.abbreviations) abbreviates `PInfection` as `P`.
### Fields
$(TYPEDFIELDS)
### Example
```jldoctest
julia> PInfection(0.2, 1, 2)
𝒫₀.₂₀¹ᑉ²
```
"""
struct PInfection <: OperativeInfection
    "String representation"
    kind::String
    "Time of occurrence of P"
    t::Float64
    "Timeline needing to be lowest susceptible"
    target::Int
    "Timeline whose infection yields activation"
    infectee::Int
    
    function PInfection(t::Real, target::Int, infectee::Int)
        noun = "PInfection($t, $target, $infectee)"
        if infectee ≤ target
            throw(DomainError(noun, "disordered marks"))
        elseif target ≤ 0
            throw(DomainError(noun, "non-positive mark"))
        else
            return new(TextualRepresentation[PInfection], float(t), target, infectee)
        end
    end

@doc """
Converts an [`AbstractInfection`](@ref) to a `PInfection`.
We often refer to this as "perpetuation".

### Example
```jldoctest
julia> PInfection(I(0.2, 1, 2))
𝒫₀.₂₀¹ᑉ²
```
"""    
function PInfection(z::AbstractInfection)::PInfection
    return PInfection(z.t, z.target, z.infectee)
end
end

"""
Represents an infection using a sub-type of [`OperativeInfection`](@ref)
which is structurally identical to `Infection` but with a different name.
Used to identify an [`AbstractInfection`](@ref)
for which the `target` time line is infected and
at which the `infectee` time line is in the no fly zone (`NFT`), moreover
such that the time line immediately below
is not yet in the `NFT` and is not yet infected. 
The `NFT` for the time line immediately below 
is accordingly increased to `z.t` and
the infection is converted into a 
`NoFlyInfection` to signal this change.

Were such an incident actually activated then it would in due course lead
to an error being raised when some
[`Removal`](@ref) 
(as opposed to a [`CRemoval`](@ref)) is activated.

The submodule [`abbreviations`](@ref EpidemicsCFTP.abbreviations) abbreviates `NoFlyInfection` as `NF`.
### Fields
$(TYPEDFIELDS)
### Example
```jldoctest
julia> NoFlyInfection(0.2, 1, 2)
𝒩₀.₂₀¹ᑉ²
```
"""
struct NoFlyInfection <: OperativeInfection
    "String representation"
    kind::String
    "Time of occurrence of NF"
    t::Float64
    "Timeline needing to be lowest susceptible"
    target::Int
    "Timeline whose infection yields activation"
    infectee::Int
    
    function NoFlyInfection(t::Real, target::Int, infectee::Int) 
        noun = "NoFlyInfection($t, $target, $infectee)"
        if infectee ≤ target
            throw(DomainError(noun, "disordered marks"))
        elseif target ≤ 0
            throw(DomainError(noun, "non-positive mark"))
        else
            return new(TextualRepresentation[NoFlyInfection], float(t), target, infectee)
        end
    end
    
@doc """
Converts an [`AbstractInfection`](@ref) to a `NoFlyInfection`.
### Example
```jldoctest
julia> NoFlyInfection(I(0.2, 1, 2))
𝒩₀.₂₀¹ᑉ²
```
"""
function NoFlyInfection(z::AbstractInfection)::NoFlyInfection
    return NoFlyInfection(z.t, z.target, z.infectee)
end
end

"""
Represents an infection using a sub-type of [`NonOperativeInfection`](@ref)
which is otherwise identical to `Infection` but with a different name.
Intended to identify an `Infection` which 
will never be activated because
its `target` time line is not infected.

A `KilledInfection` should be created (only by conversion) only in the functions

* [`EpidemicsCFTP.laziest_feasible_evolution`](@ref),
* [`EpidemicsCFTP.kill_irrelevant_infections`](@ref),
* one of the constructors of [`CEvolution`](@ref CEvolution(ev::AbstractEvolution, iv::AbstractInnovation));
* and [`EpidemicsCFTP.compute_nofly`](@ref)  

(This list of functions should be reduced!).

The submodule [`abbreviations`](@ref EpidemicsCFTP.abbreviations) abbreviates `KilledInfection` as `KI`.
### Fields
$(TYPEDFIELDS)
### Example
```jldoctest
julia> KilledInfection(0.2, 1, 2)
𝒦₀.₂₀¹ᑉ²
```
"""
struct KilledInfection <: NonOperativeInfection
    "String representation"
    kind::String
    "Time of occurrence of KI"
    t::Float64
    "Timeline needing to be lowest susceptible"
    target::Int
    "Timeline whose infection yields activation"
    infectee::Int
    
    function KilledInfection(t::Real, target::Int, infectee::Int)
        noun = "KilledInfection($t, $target, $infectee)"
        if infectee ≤ target
            throw(DomainError(noun, "disordered marks"))
        elseif target ≤ 0
            throw(DomainError(noun, "non-positive mark"))
        else
            return new(TextualRepresentation[KilledInfection], float(t), target, infectee)
        end
    end
    
@doc """
Converts an [`AbstractInfection`](@ref) to a `KilledInfection`.
### Example
```jldoctest
julia> KilledInfection(I(0.2, 1, 2))
𝒦₀.₂₀¹ᑉ²
```
"""
function KilledInfection(z::AbstractInfection)::KilledInfection
    return KilledInfection(z.t, z.target, z.infectee)
end
end



"""
Represents an infection using a sub-type of [`NonOperativeInfection`](@ref)
which is otherwise identical to `Infection` but with a different name.
Intended to identify an [`AbstractInfection`](@ref)
for which the `target` time line is infected and
at which the `infectee` time line is in the no fly zone (`NFT`), moreover
such that the time line immediately below is infected (and hence cannot be in
the `NFT`).  

Were such an incident to be present then it would immediately be activated, would then
infect the `NFT` and would thus lead to raising
of
an error being raised when a [`Removal`](@ref) 
(as opposed to a [`CRemoval`](@ref)) is activated.
It is therefore converted into 
an [`ExpungedInfection`](@ref),
which (being a [`NonOperativeInfection`](@ref))
will never be activated.

Ensure that it is the case that `ExpungedInfection`s arise **only** in this way!
This occurs in:

* the function [`compute_nofly`](@ref).

The submodule [`abbreviations`](@ref EpidemicsCFTP.abbreviations) abbreviates `ExpungedInfection` as `XI`.
### Fields
$(TYPEDFIELDS)
### Example
```jldoctest
julia> ExpungedInfection(0.2, 1, 2)
𝒳₀.₂₀¹ᑉ²
```
"""
struct ExpungedInfection <: NonOperativeInfection
    "String representation"
    kind::String
    "Time of occurrence of XI"
    t::Float64
    "Timeline needing to be lowest susceptible"
    target::Int
    "Timeline whose infection yields activation"
    infectee::Int
    
    function ExpungedInfection(t::Real, target::Int, infectee::Int)
        noun = "ExpungedInfection($t, $target, $infectee)"
        if infectee ≤ target
            throw(DomainError(noun, "disordered marks"))
        elseif target ≤ 0
            throw(DomainError(noun, "non-positive mark"))
        else
            return new(TextualRepresentation[ExpungedInfection], float(t), target, infectee)
        end
    end

@doc """
Converts an [`AbstractInfection`](@ref) to a `ExpungedInfection`.
### Example
```jldoctest
julia> ExpungedInfection(I(0.2, 1, 2))
𝒳₀.₂₀¹ᑉ²
```
"""
function ExpungedInfection(z::AbstractInfection)::ExpungedInfection
    return ExpungedInfection(z.t, z.target, z.infectee)
end
end

"""
Marker normally placed at the start of an epidemic to signal initial infected time lines.
Differs from (for example) `Infection` in that the `target` mark can be zero.

The submodule [`abbreviations`](@ref EpidemicsCFTP.abbreviations) abbreviates `InfectionMarker` as `IM`.
### Fields
$(TYPEDFIELDS)
### Example
```jldoctest
julia> InfectionMarker(0.2, 1, 2)
ℳᑉ₀.₂₀¹ᑉ²
```
"""
struct InfectionMarker <: NonOperativeInfection
    "String representation using `ℳ`"
    kind      ::String
    "Time of occurrence of IM"
    t         ::Float64
    "Timeline needing to be lowest susceptible"
    target    ::Int
    "Timeline whose infection would yield activation (not applicable here)"
    infectee  ::Int
    
    function InfectionMarker(t::Real, target::Int, infectee::Int) 
        noun = "InfectionMarker($t, $target, $infectee)"
        if infectee ≤ target
            throw(DomainError(noun, "disordered marks"))
        elseif target < 0
            throw(DomainError(noun, "negative mark"))
        else
            return new(TextualRepresentation[InfectionMarker], float(t), target, infectee)
        end
    end
    
@doc """
Converts an [`AbstractInfection`](@ref) to an `InfectionMarker`.
### Example
```jldoctest
julia> InfectionMarker(I(0.2, 1, 2))
ℳᑉ₀.₂₀¹ᑉ²
```
"""
function InfectionMarker(z::AbstractInfection)::InfectionMarker
    return InfectionMarker(z.t, z.target, z.infectee)
end
end

