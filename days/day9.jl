#!/usr/bin/env julia

const Pos = CartesianIndex{2}
const (U,D,L,R) = [(-1,0),(1,0),(0,-1),(0,1)] .|> Pos
const neibs = [U,D,L,R]


const _ports = Dict('.'=>(U,D,L,R), '#'=>(), '|'=>(U,D), '-'=>(L,R),
    'F'=>(D,R), '7'=>(D,L), 'L'=>(U,R), 'J'=>(U,L))

const _scoring = Dict('|'=>2, '-'=>3, 'F'=>5, '7'=>7, 'L'=>11, 'J'=>13)
score(g) = sum(splat(score), pairs(g))
score(p,c) = get(_scoring,c,0) * (p[1] + 1000p[2] - 1000)


function repare!(grid)
    g = Dict(p=>[p+d for d in _ports[c]] for (p,c) in pairs(grid))
    w = empty(g)
    while g!=w
        w = copy(g)
        for (p,v) in w
            length(v)==2 && continue
            g[p] = [q for q=g[p] if p ∈ get(g,q,Pos[])]
            u = [q for q=g[p] if length(g[q])==2]
            length(u)==2 && (g[p] = u)
        end
    end
    for (p,v) in g
        k = findfirst(==(Tuple(q-p for q=v)), _ports)
        grid[p] = isnothing(k) ? '.' : k
    end
end


function traceloop!(grid)
    g = Dict(p=>[p+d for d in _ports[c]] for (p,c) in pairs(grid))
    w = empty(g)
    while g!=w
        w = copy(g)
        for (p,v) in w
            length(v)==2 && continue
            g[p] = [q for q=g[p] if p ∈ get(g,q,Pos[])]
            u = [q for q=g[p] if length(g[q])==2]
            if length(u)==2
                g[p] = u
            elseif length(u)==1
                s,t = p, only(u)
                while length(g[t]) == 2
                    s,t = t, only(setdiff(g[t], [s]))
                end
                setdiff!(g[p], [t])
            end
        end
    end
    for (p,v) in g
        k = findfirst(==(Tuple(q-p for q=v)), _ports)
        grid[p] = isnothing(k) ? '.' : k
    end
end


function solve(f, data)
    grid = stack(split(data), dims=1)
    f(grid)
    score(grid)
end


part1(s) = solve(repare!,s)
part2(s) = solve(traceloop!,s)


function @main(args)
    data = raw"""
    F-7
    |#|
    L-J
    """
    @assert part1(data) == 50104

    data = raw"""
    ...#..
    ......
    F...F.
    L..7..
    ......
    ...#..
    """
    @assert part1(data) == 290521
    @assert part2(data) == 662985

    data = raw"""
    ..........
    .|.F..|...
    ..|....-..
    ...L.F-..J
    L...#...-.
    .....-...|
    ..7#L..|..
    |.........
    ..||..-.-.
    ..........
    """
    @assert part1(data) == 1853455
    @assert part2(data) == 2663193

    fn = isempty(args) ? "day9.in" :
        args[1] == "-" ? stdin : args[1]
    data = readchomp(fn)
    println("part1: ", part1(data))
    println("part2: ", part2(data))
    return 0
end
