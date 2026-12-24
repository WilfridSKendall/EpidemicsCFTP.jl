"""
Implements a CFTP algorithm for epidemic `S-I-R` trajectories conditional on all removal times.
"""
module EpidemicsCFTP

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

loc     = dirname(dirname(pathof(EpidemicsCFTP)))
version = "$(read(Cmd(`git describe --tags`, dir=loc), String)[1:end-1])-a"
branch  = "$(read(Cmd(`git branch --show-current`, dir=loc), String)[1:end-1])"
date    = replace(split(read(Cmd(`git log -1`, dir=loc), String), "\n")[3], 
                  "Date:   " => "", " +0000" => "")
summary = "EpidemicsCFTP version $version, checked in on $date"

# # Imports
# # -------

# # The functions `isless` and `rand` are overloaded in  `03-Methods.jl`!
import Base: isless, rand
# # The `Format` module is required in order to define `show` methods for the various types.
using Format
# # Functions from the `Distributions` module are required in order to simulate new `Innovation`s _etc_.
import Distributions: Bernoulli, Categorical, DiscreteUniform, Uniform, Poisson, DiscreteNonParametric, ncategories
# # The `DataFrames` module is required in order to provide placeholders for trajectory flows.
import DataFrames
# # We need `AbstractRNG` and `SamplerTrivial` from the  `Random` module 
# in order to produce implementations of `rand` for sampling various random objects.
import Random
import Random: SamplerTrivial, rand, AbstractRNG

import PrettyTables: pretty_table

# # Exports
# # =======
# # These entities can be invoked without qualification by parent module `EpidemicsCFTP`.

# # Defined in `01-types.jl`
export AbstractTimedOccurrence
export AbstractIncident, AbstractRemoval, AbstractInfection

export OperativeRemoval, NonOperativeRemoval
export Removal, CRemoval
export KilledRemoval, RemovalMarker

export OperativeInfection, NonOperativeInfection
export Infection, PInfection
export KilledInfection, NoFlyInfection, ExpungedInfection, InfectionMarker

export SIR

export AbstractEnvironment
export AbstractInnovation, AbstractEvolution
export Innovation, Evolution, CEvolution

export AbstractInnovationStart, InnovationStart_IS, InnovationStart_sRWM, InnovationStart_aRWM

# # Defined in `02-methods.jl`
export evolution, evolution_history
export extremal_evolution

export alter

export ⪯, ≃, ⋄, ▷, ≅
    
# # Used in `02-Methods.jl`
export Categorical
    
# # Defined in `04-exceptions.jl`
export BadIncident, MissedCRemoval, EmployedRemoval
export BadLFE, EmptyLFE, NonMinimalLFE
export BadNFZ, ExpungedInfectionGivesValidTrajectory

# # Sub-module defined in `05-Abbreviations.jl`
# This is _not_ explicitly exported: import or use it 
# as `EpidemicsCFTP.abbreviations`.

# # Useful helper function
# This generates a Markdown table from a line of keyword arguments
# separated by commas
function keyword_table(x::String) 
    y = [split(replace(strip(line),"::"=>"="),"=") for line in split(x,",")]
    z = stack(y,dims=2)
    pretty_table(String, z[2:end,:]; header=z[1,:], backend=Val(:markdown),
                 row_label_column_title="Keyword", 
                 row_labels=["Type", "Default"])
    end
    
# # Included files
# # ==============
# # Include types defined in this package.
include("01a-Types-incidents.jl")

include("01b-Types-evolutions.jl")
 
# # Include general methods defined in this package.
include("02-Methods.jl")

# # Include subsidiary display methods extended in this package.
include("03-Methods-show.jl")

# # Include exceptions defined in this package.
include("04-Exceptions.jl")

# # Include abbreviations defined in a sub-package.
include("05-Abbreviations.jl")

# # We use the `.abbreviations` module internally for ease of reference.
using .abbreviations

end

