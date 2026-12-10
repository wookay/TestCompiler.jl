module test_base_macro_var

using Test

var"#self#" = 42

@test (@__MODULE__).var"#self#" == var"#self#" == 42

end # module test_base_macro_var


module test_base_macro_hygiene

using Test

macro m_gen(expr)
    expr
end

x = 0
@m_gen x = 7
@test x == 0

macro m_esc(expr)
    esc(expr)
end

x = 0
@m_esc x = 7
@test x == 7

expr = macroexpand(@__MODULE__, :(@m_gen x = 7)) # :(var"#10#x" = 7)
@test match(r"#\d*#x$", String(expr.args[1])) isa RegexMatch

@test macroexpand(@__MODULE__, :(@m_esc x = 7)) == :(x = 7)

end # module test_base_macro_hygiene
