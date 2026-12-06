#!/usr/bin/env julia
import Combinatorics: permutations


function parsenotes(text)
    nums = parse.(Int, split(text, r"\D+", keepempty=false)) |> sort∘unique
    ids = Dict(x=>i for (i,x) in enumerate(nums))
    n = length(ids)
    g = falses(n, n)
    for s in split(text)
        x,ps... = parse.(Int, split(s,['-',',']))
        i = ids[x]
        for y=ps
            j = ids[y]
            g[i,j] = true
            g[j,i] = true
        end
    end
    return (g, nums)
end


function dist(g, s)
    m = zeros(Int, size(g,1))
    fringe = [(0, s)]
    seen = Set{Int}()
    for (w,p) in fringe
        p∈seen && continue
        push!(seen, p)
        m[p] = w
        for i in findall(g[p,:])
            push!(fringe, (w+1, i))
        end
    end
    return m
end


function part1(data)
    g, = parsenotes(data)
    cs = findall(==(2), count.(eachrow(g)))
    d = stack(dist.(Ref(g),cs))
    findall(allequal.(eachrow(d))) |> only
end


function part2(data, orient, query)
    g,labels = parsenotes(data)
    w = isqrt(size(g,1))
    D = zeros(Int, w, w, 4)
    for x=1:w, y=1:w
        D[y,x,:] .= [y+x-2, y-1+w-x, x-1+w-y, 2w-x-y]
    end
    cs = findall(==(2), count.(eachrow(g)))
    d = stack(dist.(Ref(g),cs))
    m = nothing
    for ix in permutations(1:4)
        m = [findfirst(==(D[:,:,ix][y,x,:]), eachrow(d)) for x=1:w, y=1:w]
        all(!isnothing, m) && break
    end
    o = stack([findfirst(==(i), m).I for i=1:3], dims=1)
    t = stack([(y,x) for (x,y) in orient], dims=1)
    M = [o ones(3)]\t
    k = findfirst(==(query), labels)
    u = findfirst(==(k), m)
    y,x = round.(Int, [u[1] u[2] 1] * M)
    "$x,$y"
end


function @main(args)
    data = raw"""
    7-8
    6-9,8
    1-4,6
    5-7,6,2
    9-2,4
    3-1
    8-3
    """
    @assert part1(data) == 6
    @assert part2(data, [(11,20),(10,22),(12,20)], 7) == "12,22"

    fn = isempty(args) ? "day6.in" :
        args[1] == "-" ? stdin : args[1]
    data = readchomp(fn)
    println("part1: ", part1(data))
    println("part2: ", part2(data, [(47,30),(29,59),(56,35)], 2026))
    return 0
end
