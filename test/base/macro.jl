module test_base_macro_var

using Test

var"#self#" = 42

@test (@__MODULE__).var"#self#" == var"#self#" == 42

end # module test_base_macro_var


module test_base_macro_hygiene

using Test

macro m1(expr)
    expr
end

x = 2
@m1 x = 3
@test x == 2

macro m2(expr)
    esc(expr)
end

x = 2
@m2 x = 3
@test x == 3

expr = macroexpand(@__MODULE__, :(@m1 x = 3)) # :(var"#13#x" = 3)
@test match(r"#\d*#x$", String(expr.args[1])) isa RegexMatch

@test macroexpand(@__MODULE__, :(@m2 x = 3)) == :(x = 3)

end # module test_base_macro_hygiene
