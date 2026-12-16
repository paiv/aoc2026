#!/usr/bin/env julia

const Pos = CartesianIndex{2}
const (U,D,L,R) = [(-1,0),(1,0),(0,-1),(0,1)] .|> Pos
const neibs = [U,D,L,R]


function parseroom(s, a, b)
    strip(s)[7],
    stack(split(a), dims=1),
    stack(split(b), dims=1) .!= '#'
end


function parsenotes(text)
    v = split(text, "\n\n", keepempty=false)
    r = splat(parseroom).(v[i:i+2] for i=1:3:length(v))
    Dict(k=>a for (k,a,b) in r),
    Dict(k=>b for (k,a,b) in r)
end


function findpaths(g)
    h,w = size(g)
    h2,w2 = (h+1)÷2, (w+1)÷2
    ps = [(1,w2), (h,w2), (h2,1), (h2,w)] .|> Pos
    kv = Dict(zip(neibs, ps))
    Dict(a=>Dict(b=>findpath(g,s,t) for (b,t)=kv) for (a,s)=kv)
end


function findpaths(g, m)
    h,w = size(g)
    h2,w2 = (h+1)÷2, (w+1)÷2
    ps = [(1,w2), (h,w2), (h2,1), (h2,w)] .|> Pos
    kv = Dict(zip(neibs, ps))
    Dict(a=>Dict(b=>findpath(g,m,s,a,t+b) for (b,t)=kv) for (a,s)=kv)
end


function findpath(g, start, goal)
    fringe = [(0,start)]
    seen = Set{Pos}()
    for (w,p) in fringe
        p==goal && return w+1
        p∈seen && continue
        push!(seen, p)
        for d=neibs
            if checkbounds(Bool,g,p+d) && g[p+d]
                push!(fringe, (w+1, p+d))
            end
        end
    end
    typemax(Int)
end


function findpath(g, m, start, sside, goal)
    fringe = [(0,start,sside)]
    seen = Set{Pos}()
    for (w,p,s) in fringe
        p==goal && return w
        p∈seen && continue
        push!(seen, p)
        !checkbounds(Bool,g,p) && continue
        for d=neibs
            s==d && continue
            k = g[p]
            n = m[k][s][d]
            n == typemax(Int) && continue
            push!(fringe, (w+n, p+d, -d))
        end
    end
    typemax(Int)
end


function part1(data; S='T', N=8)
    gr, gm = parsenotes(data)
    g = Dict(k=>findpaths(m) for (k,m) in gm)
    for _=1:N+1
        g = Dict(k=>findpaths(gr[k], g) for k in keys(g))
    end
    g[S][L][R]-1
end


function @main(args)
    data = raw"""
    Room "T":

    92tt9
    2929t
    TTt2T
    ttt29
    99t9t

    ##.##
    ##..#
    ..#..
    #...#
    ##.##


    Room "t":

    t9tt9
    9t2tt
    t9t9t
    tt22t
    9tt29

    ##.##
    ##..#
    ..#..
    #..##
    ##.##


    Room "9":

    92229
    ttt9t
    t2ttt
    t9t29
    9tt9t

    ##.##
    ###.#
    ..#..
    #.###
    ##.##


    Room "2":

    92299
    222t2
    222t2
    9t222
    29229

    ##.##
    #..##
    ..#..
    ##..#
    ##.##
    """
    @assert part1(data) == 19472200

    fn = isempty(args) ? "day12.in" :
        args[1] == "-" ? stdin : args[1]
    data = readchomp(fn)
    println("part1: ", part1(data))
    return 0
end
