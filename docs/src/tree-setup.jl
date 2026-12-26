using EpidemicsCFTP
import InteractiveUtils: subtypes
# using Term
# # NB https://fedeclaudi.github.io/Term.jl/stable/
""" 
Prints hierarchy of sub-types of its argument.
Concrete type are printed in bold and coloured red.
"""
function typehierarchy_recursion(T::Type; level::Int=0)
    if level == 0
        println("Sub-types of\n", T)
    elseif isempty(subtypes(T))
        print("        "^level, " └───"); println("**$T**") # println(@bold @red "$T")
    else
        print("        "^level, " └───"); println("$T")
    end
    Tl = subtypes(T)
    if isempty(Tl)
        return
    else
        for S ∈ Tl 
            typehierarchy_recursion(S; level=level+1)
        end
    end
end
