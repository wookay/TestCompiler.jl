module test_base_c

using Test

# from julia/base/c.jl

exprs = :(printf("%d"::Cstring, value::Cuint)::Cvoid)
(function_name, return_type, arg_types, args) = Base.ccall_macro_parse(exprs)
if VERSION >= v"1.13"
@test function_name == :((:printf,))
else
@test function_name == :(:printf)
end
@test return_type === :Cvoid
@test arg_types == [:Cstring, :Cuint]
@test args == ["%d", :value]

end # module test_base_c


using Jive
# julia commit e8f855f67d
@If VERSION >= v"1.15.0-DEV.1659" module test_base_c_llvmcall

using Test

mysqrt(x::Float64) = @llvmcall llvm.sqrt(x::Float64)::Float64
mysqrt(x::Float32) = @llvmcall llvm.sqrt(x::Float32)::Float32
@test mysqrt(4.0) == 2.0
@test mysqrt(9f0) == 3.0f0

end # module test_base_c_llvmcall
