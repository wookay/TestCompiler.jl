using Jive
@If VERSION >= v"1.13" module test_corecompiler_reinfer

# from julia/Compiler/src/reinfer.jl

using Test
using Core: Compiler as CC

# function verify_method(codeinst::CodeInstance, validation_world::UInt, workspace::VerifyMethodWorkspace)
CC.ReinferUtils.verify_method

#=
# Container for all the work arrays
struct VerifyMethodWorkspace
    # Arrays of different state categories
    initial_states::Vector{VerifyMethodInitialState}
    work_states::Vector{VerifyMethodWorkState}
    result_states::Vector{VerifyMethodResultState}

    # Tarjan's algorithm working data
    stack::Vector{CodeInstance}
    visiting::IdDict{CodeInstance,Int}

    # Scratch for `verify_call`, reused across calls to avoid allocating per edge
    matches::Vector{Any}
    expected::Vector{Method}
    minworld::RefValue{UInt}
    maxworld::RefValue{UInt}
    has_ambig::RefValue{Int32}
    lookups::IdDict{Any,VerifyMethodLookup}
    backedge_scratch::IdSet{Any}
end
=#

end # module test_corecompiler_reinfer
