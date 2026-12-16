#!/usr/bin/env julia

const Pos = CartesianIndex{2}
const (U,D,L,R) = [(-1,0),(1,0),(0,-1),(0,1)] .|> Pos
const neibs = [U,D,L,R]


function resolve(v, q)
    u,d,l,r = q
    u∈"|F7" && (v=intersect(v,"|LJ"))
    d∈"|LJ" && (v=intersect(v,"|F7"))
    l∈"-FL" && (v=intersect(v,"-7J"))
    r∈"-7J" && (v=intersect(v,"-FL"))
    u∈"#-LJ" && (v=intersect(v,"-F7"))
    d∈"#-F7" && (v=intersect(v,"-LJ"))
    l∈"#|7J" && (v=intersect(v,"|FL"))
    r∈"#|FL" && (v=intersect(v,"|7J"))
    return v
end


function repare!(grid)
    h,w = size(grid)
    g = Dict(p=>c for (p,c) in pairs(grid))
    o = [['-','|','F','7','L','J'] for i=1:h, j=1:w]
    ix = findall(!=('.'), g)
    for i=ix
        o[i] = [g[i]]
    end
    fringe = [i+d for i=ix for d=neibs if get(g,i+d,'#')=='.']
    fringe = [fringe; [Pos(y,x) for y=(1,h) for x=(1,w)]]
    for p in fringe
        g[p]!='.' && continue
        k = resolve(o[p], [get(g,p+d,'#') for d=neibs])
        o[p] = k
        length(k)!=1 && continue
        g[p] = only(k)
        for d=neibs
            if get(g, p+d, '#') == '.'
                push!(fringe, p+d)
            end
        end
    end
    for (p,c) in g
        grid[p] = c
    end
end


const _vizmap = Dict(
    '|'=>'┃', '-'=>'━', 'F'=>'┏', '7'=>'┓', 'L'=>'┗', 'J'=>'┛',
    '.'=>'∘', '#'=>'☒')

function viz(g)
    io = IOBuffer()
    for r in eachrow(g)
        for c in r
            k = get(_vizmap, c, c)
            print(io, k)
        end
        println(io)
    end
    takestring!(io)
end


const _usage = """
    usage: viz.jl [-h] [-p PART] <data.txt>
    """

function argerror(s)
    print(stderr, _usage)
    error(s)
end


function parseargs(args)
    if isempty(args)
        print(_usage); exit()
    end

    fn = nothing
    part = 1
    state = :args

    for s in args
        if state == :args
            if startswith(s, "-")
                if s == "-"
                    fn = stdin
                elseif s == "-h" || s == "-help" || s == "--help"
                    print(_usage); exit()
                elseif s == "-p" || s == "--part"
                    state = :part
                else
                    argerror("unknown option $s")
                end
            else
                fn = s
            end
        elseif state == :part
            part = parse(Int, s)
            @assert part ∈ 1:2
            state = :args
        end
    end

    state == :part && argerror("-p/--part: needs a value")

    isnothing(fn) && (fn = stdin)
    (; fn, part)
end


function @main(args)
    opt = parseargs(args)
    text = readchomp(opt.fn)
    grid = stack(split(text), dims=1)
    if opt.part == 2
        repare!(grid)
    end
    println()
    viz(grid) |> println
    return 0
end

