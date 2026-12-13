using Jive
@If VERSION >= v"1.14.0-DEV.2597" module test_base_runtime_internals_typeutils
# julia commit e7fe47b022

# see also corecompiler/typeutils.jl

using Test

# from julia/base/runtime_internals.jl
#      julia/test/core.jl

Base.isType
# Base.isType(t)
#
# Determine whether `t` is a kind whose values are Julia type objects. This is
# true for both equality-keyed `Type{T}`/`TypeEq{T}` kinds and egality-keyed
# `Core.TypeEgal{T}` kinds.
#
# Use [`Base.isTypeEq`](@ref) or [`Base.isTypeEgal`](@ref) when the distinction
# between equality and egality matters.
#
# isType(@nospecialize t) = isTypeEq(t) || isTypeEgal(t)

@test Base.isType(Type{Vector})
@test Base.isType(Type{Broadcast.Broadcasted})


Base.isTypeEq
# Base.isTypeEq(t)
#
# Determine whether `t` is an equality-keyed `Type{T}`/`TypeEq{T}` kind.
#
# isTypeEq(@nospecialize t) = isa(t, TypeEq)

@test Base.isTypeEq(Type{Int})
@test Base.isTypeEq(TypeEq{Int})
@test !Base.isTypeEq(Core.TypeEgal{Int})


Base.isTypeEgal
# Base.isTypeEgal(t)
#
# Determine whether `t` is an egality-keyed `Core.TypeEgal{T}` kind.
#
# isTypeEgal(@nospecialize t) = isa(t, Core.TypeEgal)

@test !Base.isTypeEgal(Type{Int})
@test !Base.isTypeEgal(TypeEq{Int})
@test Base.isTypeEgal(Core.TypeEgal{Int})


Base.type_parameter
# type_parameter(t::TypeEq) = getfield(t, :T)
# type_parameter(t::Core.TypeEgal) = getfield(t, :T)

@test Base.type_parameter(Type{Int})          ===
      Base.type_parameter(TypeEq{Int})        ===
      Base.type_parameter(Core.TypeEgal{Int}) ===
      Int
@test_throws MethodError Base.type_parameter(Type)
@test_throws MethodError Base.type_parameter(TypeEq)
@test_throws MethodError Base.type_parameter(Core.TypeEgal)
@test hasmethod(Base.type_parameter, (Core.TypeEq,))
@test hasmethod(Base.type_parameter, (Core.TypeEgal,))


# from julia/stdlib/Test/test/runtests.jl
let T = Core.TypeVar(:T)
    f_free_typevar_result() = Rational{T}
    @test f_free_typevar_result() === Rational{T}
    err = @test_throws ErrorException @inferred(f_free_typevar_result())
    @test err.value.msg == "return type Core.TypeEgal{Rational{T}} does not match inferred return type Type"
end

end # module test_base_runtime_internals_typeutils


module test_base_runtime_internals

# see also base/partition_kind.jl
#          corecompiler/tfuncs.jl

using Test

@test Base.datatype_fieldcount(Tuple)            == nothing
@test Base.datatype_fieldcount(Int)              == 0
@test Base.datatype_fieldcount(typeof(+))        == 0
@test Base.datatype_fieldcount(Tuple{Int})       == 1
@test Base.datatype_fieldcount(Vector{Int})      == 2
@test Base.datatype_fieldcount(NTuple{100, Int}) == 100

# from julia/base/runtime_internals.jl
isconcretetype
# isconcretetype(@nospecialize(t)) = (@_total_meta; isa(t, DataType) && (t.flags & 0x0002) == 0x0002)
@test isconcretetype(Int) &&
      isa(Int, DataType) &&
      (Int.flags & 0x0002) == 0x0002

isabstracttype
# function isabstracttype(@nospecialize(t))
#   @_total_meta
#   t = unwrap_unionall(t)
#   # TODO: what to do for `Union`?
#   return isa(t, DataType) && (t.name.flags & 0x1) == 0x1
@test isabstracttype(Integer) &&
      isa(Integer, DataType) &&
      (Integer.name.flags & 0x1) == 0x1

# Determine whether `T` is a kind, that is, the type of a Julia type:
# a [`DataType`](@ref), [`Union`](@ref), [`UnionAll`](@ref), or [`Core.TypeofBottom`](@ref).
Base.iskindtype
# iskindtype(@nospecialize t) = (t === Core.AnyType || t === DataType || t === UnionAll || t === Union || t === TypeEq || t === Core.TypeEgal || t === typeof(Bottom))

Base.isconcretedispatch  # isconcretetype ∘ !iskindtype
# isconcretedispatch(@nospecialize t) = isconcretetype(t) && !iskindtype(t)

Base.isdispatchtuple
# isdispatchtuple(@nospecialize(t)) = (@_total_meta; isa(t, DataType) && (t.flags & 0x0004) == 0x0004)

Base.is_datatype_layoutopaque
# function is_datatype_layoutopaque(dt::DataType)
#   datatype_nfields(dt) == 0 && !datatype_pointerfree(dt)

Base.issingletontype
# issingletontype(@nospecialize(t)) = (@_total_meta; isa(t, DataType) && isdefined(t, :instance) && datatype_layoutsize(t) == 0 && datatype_pointerfree(t))

@test isconcretetype(DataType)
@test isabstracttype(Number)
@test Base.iskindtype(Union)
@test Base.isconcretedispatch(Int)
@test Base.isdispatchtuple(Tuple{Int})
@test Base.issingletontype(Nothing)

struct S1
end
@test Base.isconcretetype(S1)
@test Base.issingletontype(S1)

struct S2
    field
end
@test Base.isconcretetype(S2)
@test !(Base.issingletontype(S2))

UnionIntString = Union{Int, String}
@test typeintersect(Int, UnionIntString) === Int

@test Base.uniontypes(UnionIntString) == Any[Int, String]
@test Base.unionlen(UnionIntString) == 2
@test Union{Base.uniontypes(UnionIntString)...} === UnionIntString

U2 = Union{P, Q} where {P, Q}
@test U2{} === U2
@test U2{Int} === Union{Int, Q} where Q
@test U2{Int} !== Union{Int, R} where R
@test U2{Int, Bool} === Union{Bool, Int}
@test_throws ErrorException U2{Int, Bool, String}

@enum E a b
@test instances(E) === (a, b)

@test Base.to_tuple_type((Int,)) === Tuple{Int}

@test Base.signature_type(+, (Int,)) === Tuple{typeof(+), Int}

@test Base.Bottom === Union{}
@test Base.Bottom isa Core.TypeofBottom
@test Base.Bottom::Core.TypeofBottom === Union{}
@test Base.Bottom <: Int
@test Base.Bottom <: UnionAll
@test Vector::UnionAll === (Vector{T} where T) === (Array{T, 1} where T)
@test Any === (T where T)
@test Vector{Any} === Vector{T where T}
@test Vector{Any} !== Vector{T} where T
@test Vector{Any} isa DataType
@test_throws MethodError supertype(Base.Bottom)
@test typeof(Base.Bottom) === Core.TypeofBottom
@test Base.issingletontype(Core.TypeofBottom)

if VERSION >= v"1.12.0-DEV.1405" # julia commit 222cde9c09
Base.isfieldatomic
end
if VERSION >= v"1.14.0-DEV.2852" # julia commit 8a642642f1
@test Base.ispublic(Base, Symbol(Base.isfieldatomic))
end

@test @isdefined var"@eval"

eval_macro_meths = methods(var"@eval")
@test any(x -> x.file === Symbol("essentials.jl"), eval_macro_meths)

end # module test_base_runtime_internals


using Jive
# @__FUNCTION__  julia commit bea90a2f503018115b30559b9d6838c05a86b9b4
@If VERSION >= v"1.13.0-DEV.878" module test_base_runtime_internals_function_macro

using Test

function g()
    f = @__FUNCTION__
    nameof(f)
end

@test g() === :g

λ() = eval(Expr(:thisfunction))
@test λ isa Function

end # module test_base_runtime_internals_function_macro


# julia commit f1477a9009
@If VERSION >= v"1.14.0-DEV.2173" module test_base_runtime_internals_DataTypeLayout

using Test

# from julia/base/runtime_internals.jl
# struct DataTypeLayout
#     size::UInt32
#     nfields::UInt32
#     npointers::UInt32
#     firstptr::Int32
#     alignment::UInt16
#     flags::UInt16
# end

dtl = Base.DataTypeLayout(Int64::DataType)
@test dtl.size      == 0x00000008
@test dtl.nfields   == 0x00000000
@test dtl.npointers == 0x00000000
@test dtl.firstptr  == -1
@test dtl.alignment == 0x008
@test dtl.flags     == 0x0080
@test dtl == Base.DataTypeLayout(dtl.size, dtl.nfields, dtl.npointers, dtl.firstptr, dtl.alignment, dtl.flags)
@test Base.datatype_layoutsize(dtl) == dtl.size % Int
@test Base.datatype_nfields(dtl) == dtl.nfields
@test Base.datatype_npointers(dtl) == dtl.npointers
@test Base.datatype_alignment(dtl) == Int(dtl.alignment)

@test Base.datatype_haspadding(dtl) === false
@test Base.datatype_isbitsegal(dtl) === true
@test Base.datatype_fielddesc_type(dtl) == (dtl.flags >> 1) & 3
@test Base.datatype_arrayelem(dtl) == (dtl.flags >> 3) & 3

dtl_str = Base.DataTypeLayout(String::DataType)
@test dtl_str.size == 0x00000000

@test isbits(pi)
@test isbitstype(Float64)
@test Base.isbitsunion(Union{Float64}) === false
@test Base.isbitsunion(Union{Float64, UInt8})

end # module test_base_runtime_internals_DataTypeLayout


using Jive
@If VERSION >= v"1.12" module test_base_runtime_internals_binding

using Test

module K
f_kind_const() = nothing
f_kind_global = +
end

using .K: f_kind_const

@test Base.binding_module(@__MODULE__, :f_kind_const) === K
@test Base.binding_kind(K, :f_kind_const)           == Base.PARTITION_KIND_CONST
@test Base.binding_kind(@__MODULE__, :f_kind_const) == Base.PARTITION_KIND_EXPLICIT
@test Base.binding_kind(K, :f_kind_global) == Base.PARTITION_KIND_GLOBAL

gr::Core.GlobalRef = Core.GlobalRef(K, :f_kind_const)
world::UInt = Base.get_world_counter()
bpart::Core.BindingPartition = Base.lookup_binding_partition(world, gr)
@test Base.binding_kind(bpart) == Base.PARTITION_KIND_CONST

b::Core.Binding = convert(Core.Binding, gr)
(; restriction, min_world, max_world) = b.partitions
@test restriction === f_kind_const
@test world in min_world:max_world

end # module test_base_runtime_internals_binding


@If VERSION >= v"1.14-DEV" module test_base_runtime_internals_get_ci_mi

using Test
using FemtoCompiler: code_typed1

# from julia/test/jit.jl

f = +
argtypes = (Int, Int)
mi = Base.method_instance(f, argtypes)
source::Core.CodeInfo = code_typed1(f, argtypes)
struct TestOwner end
const owner = TestOwner()
ci = Core.CodeInstance(
    mi, owner, source.rettype, #=exctype=#Any, #=inferred_const=#nothing,
    #=inferred=#nothing, #=const_flags=#Int32(0), source.min_world,
    #=max_world=#typemax(UInt), #=effects=#UInt32(0),
    #=analysis_results=#nothing, source.debuginfo, source.edges
)
@test ci.def isa Core.MethodInstance # MethodInstance for +(::Int64, ::Int64)

mi = Base.get_ci_mi(ci)::Core.MethodInstance
@test mi.def isa Method              # +(x::Int64, y::Int64) @ Base essentials.jl:1257
@test mi.def.interferences == Any[]

end # module test_base_runtime_internals_get_ci_mi


@If VERSION >= v"1.12" module test_base_runtime_internals_specialize_method

using Test

# from julia/base/runtime_internals.jl
#      julia/Compiler/test/invalidation.jl

f = +
atype = Tuple{Int, Int}
meths = methods(f, atype)
meth::Method = first(meths)
smeth::Core.MethodInstance = Base.specialize_method(meth, atype, Core.svec())
@test smeth.def === meth
@test smeth.specTypes === atype

mi::Core.MethodInstance = Base.method_instance(f, atype)
@test mi.def === meth
@test mi.specTypes === Tuple{typeof(f), Int, Int}

end # module test_base_runtime_internals_specialize_method
