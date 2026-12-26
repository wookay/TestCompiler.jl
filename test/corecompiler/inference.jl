module test_corecompiler_inference

using Test
using Core: Compiler as CC

# julia/Compiler/test/inference.jl
CC.argtypes_to_type
@test CC.argtypes_to_type(Any[])           === Tuple{}
@test CC.argtypes_to_type(Any[Int])        === Tuple{Int}
@test CC.argtypes_to_type(Any[Union{Int}]) === Tuple{Union{Int}}

f() = 42
Base.return_types
@test Base.return_types(f) == DataType[Int] == Any[Int]

Base.infer_return_type
Base.infer_return_type(f) === Int

end # module test_corecompiler_inference


module test_corecompiler_concrete_evaluate

using Test
using Core: Compiler as CC

CC.concrete_eval_eligible

# from julia/Compiler/test/inference.jl

@noinline function concrete_eval_eligible_if_false(x::Float64, n::Int, y::Bool)
    if y # this prevents initial concrete-evaluation
        println("x = ", x)
    end
    s = 0.0
    Base.@assume_effects :terminates_locally for i = 1:n
        s += sin(x)
    end
    return s
end

@test concrete_eval_eligible_if_false(2.,  1, false) == 1sin(2.)  == 0.9092974268256817
@test Base.infer_return_type() do
    Val(concrete_eval_eligible_if_false(2., 1, false) == 1sin(2.))
end == Val{true}

@test concrete_eval_eligible_if_false(42., 5, false) == 5sin(42.) == -4.582607739578169

if VERSION >= v"1.14.0-DEV.2108" || # julia commit df12394092
   VERSION >= v"1.13"
    @test Base.infer_return_type() do
        Val(concrete_eval_eligible_if_false(42., 5, false) == 5sin(42.))
    end == Val{true}
else
    @test Base.infer_return_type() do
        Val(concrete_eval_eligible_if_false(42., 5, false) == 5sin(42.))
    end == Val
end # if


# from julia/Compiler/test/inference.jl
# issue #11480
@noinline f11480(x,y) = x
let A = Ref
function h11480(x::A{A{A{A{A{A{A{A{A{Int}}}}}}}}}) # enough for type_too_complex
    y :: Tuple{Vararg{typeof(x)}} = (x,) # apply_type(Vararg, too_complex) => TypeVar(_,Vararg)
    f11480(y[1], # fool getfield logic : Tuple{_<:Vararg}[1] => Vararg
      1) # make it crash by construction of the signature Tuple{Vararg,Int}
end # function h11480
@test !Base.isvarargtype(Base.return_types(h11480, (Any,))[1])
@test Base.return_types(h11480, (Any,))[1] === Any
x = A{A{A{A{A{A{A{A{A{Int}}}}}}}}}(11480)
@test h11480(x) === x
end # let

end # module test_corecompiler_concrete_evaluate


module test_corecompiler_opaque_closure

using Test
using Core: Compiler as CC

# from julia/Compiler/test/inference.jl

oc = Base.Experimental.@opaque x::Int -> 2x
@test oc isa Core.OpaqueClosure{Tuple{Int}, Int}
@test Base.infer_return_type(oc, Tuple{Int}) === Int

if VERSION >= v"1.14.0-DEV.2430" # julia commit 2e0a778b56
@test CC.return_type(oc, Tuple{Int}) === Int
else
@test CC.return_type(oc, Tuple{Int}) === Any
end

end # module test_corecompiler_opaque_closure


module test_corecompiler_inference_AliasableField

using Test

# from julia/Compiler/test/inference.jl
struct AliasableField{T}
    f::T
end

check_aliased_field(a, v) = (x = a.f; x === v || throw("unexpected"); x)
@test Base.infer_return_type(check_aliased_field, (AliasableField{Bool}, Bool)) === Bool
af = AliasableField{Bool}(false)
@test check_aliased_field(af, false) === false

# julia commit af869d68b6
# internal error for `isdefined` of a never-defined field
struct P
    x
    y
    P(x) = new(x)  # leaves `y` undefined
end
const p1 = P(1)
@test isdefined(p1, :y) === false
@test_throws UndefRefError p1.y
function f(c)
    p = c ? p1 : P(2)
    return isdefined(p, :y)
end
if VERSION >= v"1.15.0-DEV.1476" # julia commit af869d68b6
    @test Base.infer_return_type(f, (Bool,)) === Bool
    @test f(true) === false
end

end # module test_corecompiler_inference_AliasableField
