#!/usr/bin/env julia
using JuMP
import HiGHS


function solve(text, query...)
    labels = unique(text[r] for r in findall(r"[A-Z]+",text))
    di = Dict(k=>i for (i,k) in enumerate(labels))
    n = length(labels)

    model = Model(optimizer_with_attributes(HiGHS.Optimizer, MOI.Silent()=>true))
    @variable(model, x[1:n] >= 0)
    @variable(model, y[1:n] >= 0)
    @objective(model, Min, x)
    @objective(model, Min, y)

    for line in split(text, '\n', keepempty=false)
        k,_,s... = split(line)
        i = di[k]
        if s[1] == "at"
            a,b = parse.(Int, split(s[2],','))
            @constraint(model, x[i] == a)
            @constraint(model, y[i] == b)
        elseif s[1] == "between" && s[3] == "and"
            a,b = di[s[2]], di[s[4]]
            @constraint(model, x[i] == (x[a] + x[b])/2)
            @constraint(model, y[i] == (y[a] + y[b])/2)
        elseif s[2] == "from"
            j = di[s[3]]
            a,b = parse.(Int, split(s[1],','))
            @constraint(model, x[i] == x[j] + a)
            @constraint(model, y[i] == y[j] + b)
        end
    end

    optimize!(model)
    assert_is_solved_and_feasible(model)

    qi = [di[q] for q in query]
    rs = [[Int(value(v)[i]) for v in [x,y]] for i in qi]
    ["$x,$y" for (x,y) in rs]
end


part1(data) = solve(data, "SHOVEL") |> only


function @main(args)
    data = raw"""
    A is at 10606,13707
    B is +17,-161 from A
    C is -91,+60 from D
    E is at 10379,13888
    G is +0,-0 from H
    SHOVEL is between F and C
    F is at 9960,13817
    D is between E and B
    """
    @assert part1(data) == "10185,13797"

    fn = isempty(args) ? "day7.in" :
        args[1] == "-" ? stdin : args[1]
    data = readchomp(fn)
    a1,a2 = solve(data, "SHOVEL", "X")
    println("part1: ", a1)
    println("part2: ", a2)
    return 0
end
