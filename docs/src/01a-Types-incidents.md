```@setup CFTP
using EpidemicsCFTP, EpidemicsCFTP.abbreviations
using EpidemicsUtilities
import EpidemicsUtilities: ACTIVATED, REGIONS, BOUNDARIES, BASIC, ELEMENTS, LFE, LFET, LFER, MOST, NFZ

const duration = 2.0;
const α, β     = 0.2, 1.5;
const initial  = SIR(0.0, 5, 1, 0);

include("../src/graphics-setup.jl")
```

```@setup typehierarchy
include("../src/tree-setup.jl")
```

# Abstract timed occurrences
The generic type [`AbstractTimedOccurrence`](@ref) represents most time-based incidents in `EpidemicsCFTP`.
```@docs
AbstractTimedOccurrence
```
Here is its sub-type hierarchy:
```@example typehierarchy
typehierarchy_recursion(AbstractTimedOccurrence)  # hide
```

So the type [`AbstractTimedOccurrence`](@ref) 
has two immediate sub-types: the abstract type [`AbstractIncident`](@ref)  
(representing various kinds of _possible_ infections and removals)
and the concrete type [`SIR`](@ref)  
(representing the state of the `S-I-R` 
incident at a particular moment of time). 


# The state of an epidemic
The purpose of the concrete type `SIR` is 
to provide a structure for recording the state of a `S-I-R` epidemic at a stipulated time, based on [`AbstractTimedOccurrence`](@ref).
```@docs
SIR
```

# Abstract incidents
`AbstractIncident` is an abstract type for generic incidents taking place in time, derived from [`AbstractTimedOccurrence`](@ref).
```@docs
AbstractIncident
```
It has sub-types as follows:
```@example typehierarchy
typehierarchy_recursion(AbstractIncident) # hide
```

```@example CFTP
set_default_plot_size(theme.figwidth, 0.6theme.figheight)          # hide
key_template = plot(yintercept=1:3,                                # hide
    Geom.hline(style=:dash, size=0.1mm, color=theme.scaffold),     # hide
    Coord.cartesian(xmin=0, xmax=3, ymin=0.5, ymax=3 + 0.25),      # hide
    style(default_color=theme.background),                         # hide
    gadfly_theme) ;                                                # hide
                                                                   # hide
key_template = new_figure(key_template,                            # hide
    Scale.y_continuous(labels=(i ->                                # hide
            EpidemicsUtilities.timelinelabel_raw(i; n=initial.n))),# hide
    Guide.yticks(ticks=collect(1:3)),                              # hide
    ) ;                                                            # hide
                                                                   # hide
push!(key_template, Scale.y_continuous(                            # hide
    labels=(initial.n ≤ EpidemicsUtilities.MAXPOP ?                # hide
    i -> EpidemicsUtilities.timelinelabel_circled(i; n=initial.n) :    # hide
    i -> EpidemicsUtilities.timelinelabel_bracketed(i; n=initial.n))), # hide
    ) ;                                                            # hide
                                                                   # hide
x, dx = 0.1, 0.18                                                  # hide
x1    = x + 0.5dx                                                  # hide
                                                                   # hide
# Do the next figure programmatically!                             # hide
depict("key", new_figure(key_template,                             # hide
    Guide.annotation(compose(context(),                            # hide
        draw_elements([I(x,1,3), P(x+2dx,2,3),                     # hide
            NoFlyInfection(x+4dx,1,3),                             # hide
            ExpungedInfection(x+6dx,2,3),                          # hide
            KilledInfection(x+8dx,1,3),                            # hide
            R(x+10dx,2),                                           # hide
            KilledRemoval(x+12dx,1),                               # hide
            C(x+14dx,2)], theme=theme),                            # hide
        draw_elements([I(x+dx,1,3),                                # hide
            P(x+3dx,2,3),                                          # hide
            NoFlyInfection(x+5dx,1,3),                             # hide
            ExpungedInfection(x+7dx,2,3),                          # hide
            KilledInfection(x+9dx,1,3),                            # hide
            R(x+11dx,2),                                           # hide
            KilledRemoval(x+13dx,1),                               # hide
            C(x+15dx,2)], theme=theme),                            # hide
        draw_elements([I(x+dx,1,3),                                # hide
            P(x+3dx,2,3),                                          # hide
            NoFlyInfection(x+5dx,1,3),                             # hide
            ExpungedInfection(x+7dx,2,3),                          # hide
            KilledInfection(x+9dx,1,3),                            # hide
            R(x+11dx,1),                                           # hide
            KilledRemoval(x+13dx,2),                               # hide
            C(x+15dx,1)], activated=true, theme=theme),            # hide
        )),                                                        # hide
    Guide.annotation(compose(context(),                            # hide
        text(x1,      0.53, "Infection",          hcenter),        # hide
        text(x1+ 2dx, 0.35, "PInfection",         hcenter),        # hide
        text(x1+ 4dx, 0.53, "NoFlyInfection",     hcenter),        # hide
        text(x1+ 6dx, 0.35, "ExpungedInfection",  hcenter),        # hide
        text(x1+ 8dx, 0.53, "KilledInfection",    hcenter),        # hide
        text(x1+10dx, 0.35, "Removal",            hcenter),        # hide
        text(x1+12dx, 0.53, "Killed Removal",     hcenter),        # hide
        text(x1+14dx, 0.35, "CRemoval",           hcenter),        # hide
        fontsize(6pt))),                                           # hide
    ), imagetype="png", strict=true)                               # hide
                                                                   # hide
set_default_plot_size(theme.figwidth, theme.figheight)             # hide
```
[![Recognition chart for various varieties of abstract incidents.](image/key.png)](@id Figure-4.1) 

## `AbstractRemoval`
`AbstractRemoval` is a generic sub-type of [`AbstractIncident`](@ref).
Here is its full sub-type hierarchy:
```@example typehierarchy
typehierarchy_recursion(AbstractRemoval) # hide
```

Concrete sub-types are divided according to the intermediate  generic sub-types
[`OperativeRemoval`](@ref) and [`NonOperativeRemoval`](@ref), thus distinguishing between
potential removal incidents
according to whether or not they may form part of 
an epidemic trajectory:

| _Type of `AbstractRemoval`_ | _Immediate parent type_       | _Explanation_                              |
|:----------------------------|:------------------------------|:-------------------------------------------|
| [`Removal`](@ref)           | [`OperativeRemoval`](@ref)    | Remove an infection if `target` infected   | 
| [`CRemoval`](@ref)          | [`OperativeRemoval`](@ref)    | As above but **conditioned** to be removed | 
|                             |                               |                                            |
| [`KilledRemoval`](@ref)     | [`NonOperativeRemoval`](@ref) | Raises error if activated                  |
|                             |                               |                                            |
| [`RemovalMarker`](@ref)     | [`NonOperativeRemoval`](@ref) | Signals end of epidemic                    |

```@docs
AbstractRemoval
OperativeRemoval
NonOperativeRemoval
```

## Two different kinds of [`OperativeRemoval`](@ref)s
The sub-types of [`OperativeRemoval`](@ref)
represent specific potential removal incidents:
```@example typehierarchy
typehierarchy_recursion(OperativeRemoval) # hide
```
In the conditioned case, `Removal` is reserved for removals which are never realized:
`CRemoval` is reserved for realized removals (which in our application
are always conditioned to happen).
```@docs
Removal
CRemoval
CRemoval(::AbstractRemoval)
```
`KilledRemoval` and `RemovalMarker` are further kinds of removal which end up _never_ be realized.
`RemovalMarker` is used for the purposes of construction of the nofly zone discussed below.
```@docs
KilledRemoval
KilledRemoval(::AbstractRemoval)
RemovalMarker
RemovalMarker(::AbstractRemoval)
```

# `AbstractInfection`
`AbstractInfection` 
 is a further generic sub-type of [`AbstractIncident`](@ref).
Here is its sub-type hierarchy:
```@example typehierarchy
typehierarchy_recursion(AbstractInfection) # hide
```
Generic sub-types
[`OperativeInfection`](@ref) and [`NonOperativeInfection`](@ref),
distinguish between
potential infection incidents
according to whether or not they have any chance of forming part of 
an epidemic trajectory.

Concrete sub-types are tabulated as follows:

| _Type of `AbstractInfection`_ | _Immediate parent type_       | _Explanation_                               |
|:------------------------------|:------------------------------|:--------------------------------------------|
| [`Infection`](@ref)           |[`OperativeInfection`](@ref)   | Supplied by new [`Innovation`](@ref)        |
| [`PInfection`](@ref)          |[`OperativeInfection`](@ref)   | Held over from previous [`Innovation`](@ref)|
| [`NoFlyInfection`](@ref)      |[`OperativeInfection`](@ref)   | `infectee` leads to "no-fly" zone           |
|                               |                               |                                             |
| [`KilledInfection`](@ref)     |[`NonOperativeInfection`](@ref)| `target` is in removed region               |
| [`ExpungedInfection`](@ref)   |[`NonOperativeInfection`](@ref)| Infection would infect "no-fly" zone        |
|                               |                               |                                             |
| [`InfectionMarker`](@ref)     |[`NonOperativeInfection`](@ref)| Signals start of epidemic                   |

```@docs
AbstractInfection
OperativeInfection
NonOperativeInfection
```

## Three different kinds of `OperativeInfection`s
`Infection` and `PInfection` are specific potential infection incidents;
`PInfection` is reserved for infections which are perpetuated from an earlier stage of the CFTP run.
`NoFlyInfection` is reserved for infections which, if activated, lead in due to activation
of an unconditioned removal (and thus to an error if the evolution is conditioned on observing
all activated removals as `CRemoval`s).

```@docs
Infection
Infection(::AbstractInfection)
PInfection
PInfection(::AbstractInfection)
NoFlyInfection
NoFlyInfection(z::AbstractInfection)
```

## Three different kinds of `NonOperativeInfection`s
`KilledInfection`,
`ExpungedInfection`,
`InfectionMarker`are specific non-operative infection incidents as tabulated.
They are _never_ realized!
`InfectionMarker` occurs at the start of the epidemic for a time line which is initially infected.

```@docs
KilledInfection
KilledInfection(::AbstractInfection)
ExpungedInfection
ExpungedInfection(::ExpungedInfection)
InfectionMarker
InfectionMarker(::InfectionMarker)
```


# Abbreviations for `AbstractIncident`s
It is often helpful to import or use the submodule `.abbreviations` in `EpidemicsCFTP`.
```@docs
EpidemicsCFTP.abbreviations
```
This allows us, for example, to abbreviate `PInfection` by `P`,
and `CRemoval` by `C` when programming code.


# A convenience structure
The following structure collects single-character abbreviations of various incidents
for use in output.
```@docs
EpidemicsCFTP.TextualRepresentation
```
