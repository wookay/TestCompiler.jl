using Jive
@If VERSION >= v"1.12" module test_stdlibs_InteractiveUtils_macros

using Test
using InteractiveUtils

# @activate Compiler
# @activate Compiler[:reflection]
# @activate Compiler[:codegen]
# @activate JuliaLowering

# from julia/stdlib/InteractiveUtils/src/macros.jl
# macro activate(what)

using Core.Compiler: Compiler as CC
CC.activate!
# from julia/Compiler/src/bootstrap.jl
#=
function activate!(; reflection=true, codegen=false)
    if reflection
        Base.REFLECTION_COMPILER[] = Compiler
    end
    if codegen
        bootstrap!()
    end
end
=#

# function gen_call_with_extracted_types(__module__, fcn, ex0, kws = Expr[]; is_source_reflection = !is_code_macro(fcn), supports_binding_reflection = false, use_signature_tuple = false)
# function gen_call_with_extracted_types_and_kwargs(__module__, fcn, ex0; is_source_reflection = !is_code_macro(fcn), supports_binding_reflection = false, use_signature_tuple = false)
ex0 = [:(1 + 2)]
code = InteractiveUtils.gen_call_with_extracted_types_and_kwargs(@__MODULE__, :code_escapes, ex0)
@test code isa Expr
@test code.head === :call

# from julia/Compiler/test/EAUtils.jl
#   macro code_escapes(ex0...)
#   function code_escapes(@nospecialize(f), @nospecialize(types=Base.default_tt(f));
#                         world::UInt = get_world_counter(), cache_token::EscapeAnalyzerCacheToken = GLOBAL_EA_CACHE_TOKEN, debuginfo::Symbol = :none)
macro m1(ex0...)
    InteractiveUtils.gen_call_with_extracted_types_and_kwargs(__module__, :f1, ex0)
end

function f1(@nospecialize(f), @nospecialize(types=Base.default_tt(f)))
    tt = Base.signature_type(f, types)
    (f, types, tt)
end

(f, types, tt) = @m1(1+2)
@test f === +
@test types == Tuple{Int, Int}
@test tt == Tuple{typeof(+), Int, Int}

end # module test_stdlibs_InteractiveUtils_macros
