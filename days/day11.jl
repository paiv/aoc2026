#!/usr/bin/env julia


function parseinstr(text)
    s = split(text)
    f = if s[3] == "acc" && s[4] == "+"
        a = parse(Int, s[5])
        (x::Int) -> x + a
    else
        a = parse(Int, s[3])
        (x::Int) -> a - x
    end
    if length(s) > 5
        b = parse(Int, s[9])
        g = f
        f = if s[8] == "<"
            (x::Int) -> x < b ? g(x) : x
        else
            (x::Int) -> x > b ? g(x) : x
        end
    end
    return f
end


const U = UnitRange{Int}

function Base.:-(r::U, x::Int)
    first(r)-x:last(r)-x
end


function Base.:-(x::Int, r::U)
    x-last(r):x-first(r)
end


lpf(r,x) = first(r):min(x-1,last(r))
lpfe(r,x) = first(r):min(x,last(r))
hpf(r,x) = max(x+1,first(r)):last(r)
hpfe(r,x) = max(x,first(r)):last(r)


function parseinstrr(text)
    s = split(text)
    f = if s[3] == "acc" && s[4] == "+"
        x = parse(Int, s[5])
        (v::Vector{U}) -> [r-x for r=v]
    else
        x = parse(Int, s[3])
        (v::Vector{U}) -> [x-r for r=v]
    end
    if length(s) > 5
        y = parse(Int, s[9])
        g = f
        f = if s[8] == "<"
            (v::Vector{U}) -> mergeranges([hpfe.(v,y); [lpf(r,y) for r=g(v)]])
        else
            (v::Vector{U}) -> mergeranges([lpfe.(v,y); [hpf(r,y) for r=g(v)]])
        end
    end
    return f
end


function mergeranges(v)
    sort!(v)
    t = eltype(v)[]
    a = v[1]
    for b=v
        isempty(b) && continue
        if first(b)∈a || first(b)==last(a)+1
            a = first(a):last(b)
        else
            push!(t, a)
            a = b
        end
    end
    push!(t, a)
    return t
end


function run(prog; init)
    reduce(prog, init=init) do x, f
        f(x)
    end
end


function part1(data; X=2026)
    p = parseinstr.(split(data, '\n', keepempty=false))
    run(p, init=X)
end


function part2(data; X=2026)
    p = parseinstrr.(split(data, '\n', keepempty=false)) |> reverse
    v = run(p, init=[X:X])
    sum(length, v)
end


function @main(args)
    data = raw"""
    acc = acc + 48 if acc < 460
    acc = 1538 - acc
    acc = 2109 - acc if acc > 1055
    acc = acc + 513
    acc = acc + -8 if acc > 1554
    acc = 3937 - acc
    acc = 4773 - acc if acc > 2385
    acc = acc + 1 if acc > 2380
    acc = 4765 - acc if acc < 2382
    acc = acc + -1 if acc < 2384
    acc = 4769 - acc if acc < 2385
    acc = acc + -359
    """
    @assert part1(data) == 3545
    @assert part2(data) == 40

    fn = isempty(args) ? "day11.in" :
        args[1] == "-" ? stdin : args[1]
    data = readchomp(fn)
    println("part1: ", part1(data))
    println("part2: ", part2(data))
    return 0
end
