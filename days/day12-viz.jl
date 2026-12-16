#!/usr/bin/env julia


function parseroom(s, a, b)
    c = strip(s)[7]
    r = stack(split(a), dims=1)
    m = stack(split(b), dims=1) .!= '#'
    (c, r, m)
end


function parsenotes(text)
    v = split(text, "\n\n", keepempty=false)
    r = splat(parseroom).(v[i:i+2] for i=1:3:length(v))
    a = Dict(k=>a for (k,a,b) in r)
    b = Dict(k=>b for (k,a,b) in r)
    (a, b)
end


function expand(s, d::Dict{Char,<:AbstractMatrix{T}}) where T
    h,w = size(s)
    v,u = size(first(d).second)
    m = Matrix{T}(undef, h*v, w*u)
    i = 1
    for x=1:w
        j = 1
        for y=1:h
            c = s[y,x]
            k = d[c]
            m[j:j+v-1, i:i+u-1] .= k
            j += v
        end
        i += u
    end
    return m
end


function expand(s, gr, gm, level=0)
    for _=1:level
        s = expand(s, gr)
    end
    s = expand(s, gm)
    return s
end


function viz(data)
    buf = IOBuffer()
    io = IOContext(buf, :color=>true)
    plt = Dict('?'=>1)
    for s in eachrow(data)
        for x in s
            c = x ? '.' : '#'
            print(io, c)
        end
        println(io)
    end
    takestring!(buf)
end


packbits(v) = UInt8(evalpoly(2, reverse([v; zeros(eltype(v), 8-length(v))])))


function writepbm(io, v)
    h,w = size(v)
    write(io, "P4\n$w $h\n")
    for r in eachrow(v)
        s = packbits.(Iterators.partition(r,8))
        write(io, s)
    end
end


function writepgm(io, data)
    h, w = size(data)
    write(io, "P5\n$w $h 1\n")
    v = [Int8(x) for s in eachrow(data) for x=s]
    write(io, v)
end


const _usage = """
    usage: viz.jl [-h] [-r ROOM] [-l LEVEL] [-o img.pbm] <data.txt>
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
    room = 'T'
    level = 0
    outputfn = nothing
    state = :args

    for s in args
        if state == :args
            if startswith(s, "-")
                if s == "-"
                    fn = stdin
                elseif s == "-h" || s == "-help" || s == "--help"
                    print(_usage); exit()
                elseif s == "-r" || s == "--room"
                    state = :room
                elseif s == "-l" || s == "--level"
                    state = :level
                elseif s == "-o" || s == "--output"
                    state = :ofn
                else
                    argerror("unknown option $s")
                end
            else
                fn = s
            end
        elseif state == :room
            room = only(s)
            state = :args
        elseif state == :level
            level = parse(Int, s)
            state = :args
        elseif state == :ofn
            outputfn = s
            state = :args
        end
    end

    state == :room && argerror("-r/--room: needs a value")
    state == :level && argerror("-l/--level: needs a value")
    state == :ofn && argerror("-o/--output: needs a value")

    isnothing(fn) && (fn = stdin)
    (; fn, room, level, outputfn)
end


function @main(args)
    opt = parseargs(args)
    text = readchomp(opt.fn)
    gr,gm = parsenotes(text)
    g = expand(gr[opt.room], gr, gm, opt.level)
    if !isnothing(opt.outputfn)
        if opt.outputfn == "-"
            writepbm(stdout, (!).(g))
        else
            open(opt.outputfn, "w") do fp
                writepbm(fp, (!).(g))
            end
        end
    else
        viz(g) |> println
    end
    return 0
end

