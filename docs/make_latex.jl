using Documenter, DocumenterCitations, EpidemicsCFTP
import Random: AbstractRNG, SamplerTrivial # Is this necessary?!
import Distributions
import Distributions: Categorical


DocMeta.setdocmeta!(EpidemicsCFTP, :DocTestSetup, :(using EpidemicsCFTP, EpidemicsCFTP.abbreviations); recursive=true)



bib = CitationBibliography(
    joinpath(@__DIR__, "src", "refs.bib");
    style=:authoryear
)



makedocs(;
    modules=[EpidemicsCFTP],
    authors="Wilfrid S Kendall <W.S.Kendall@warwick.ac.uk>",
    sitename="EpidemicsCFTP",

    format=Documenter.LaTeX(platform="none"),

    pages=[
        "Introduction"             => "index.md",
        "Types"                    => "01-Types.md",
#        "Types"                    => [
#            "Types for Incidents"     => "01a-Types-incidents.md",
#            "Types for evolutions"    => "01b-Types-evolutions.md"
#            ],
        "Methods"                  => [
            "Methods for computation" => "02-Methods.md",
            "Methods for display"     => "03-Methods-show.md"
            ],
        "Exceptions"               => "04-Exceptions.md",
        "Index"                    => "05-index.md",
    ],
    plugins=[bib],
)



# deploydocs(;
# #     repo="github.com/WilfridSKendall/EpidemicsCFTP.jl",
# )
