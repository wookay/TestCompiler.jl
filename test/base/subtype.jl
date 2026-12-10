module test_base_subtype

using Test

# from julia/test/subtype.jl

@test Union{Int, String} === Union{String, Int}

const issub = (<:)

@test issub(Tuple{Tuple{String}, Int},
            Tuple{Tup,           I}
                where Tup <: Tuple{S}
                where {S <: AbstractString, I <: Integer}
)

#=
macro UnionAll(var, expr)
    Expr(:where, esc(expr), esc(var))
end

@UnionAll T Array{T, 1}
=#

ex = Expr(:where, :(Array{T, 1}), :T)
@test Meta.eval(ex) ===
      (Array{T, 1} where T) ===
      Vector

end # module test_base_subtype
