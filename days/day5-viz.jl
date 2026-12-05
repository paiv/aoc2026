#!/usr/bin/env julia


btnapp(x) = d->d*10+x
btnmul(x) = d->d*x
btndiv(x) = d->d÷x
btnrep(x) = d->evalpoly(10,replace(digits(d),x))
btnoct(_) = d->parse(Int,string(d,base=8))
btnbsp(_) = d->d÷10
const _ops = [btnapp, btnmul, btndiv, btnrep, btnoct, btnbsp, error]


function parseaction(k, s)
    if k==1
        parse(Int, s)
    elseif k==2
        s[1]!='*' && error(s)
        parse(Int, s[2:end])
    elseif k==3
        s[1]!='/' && error(s)
        parse(Int, s[2:end])
    elseif k==4
        parse.(Int, split(s,"->")) |> splat(Pair)
    elseif k==5 || k==6
        s
    else
        error(s)
    end
end


function parsebutton(m)
    for (i,f) in enumerate(_ops)
        !isnothing(m[i]) && return f(parseaction(i,m[i]))
    end
end


function parsenotes(text)
    v = split(text)
    sort!(v, by=length)
    rx = r"\[(?:(\d)|(\*\d)|(/\d)|(\d->\d)|(oct)|(bksp))\]"
    b = parsebutton.(eachmatch(rx, join(v,' ')))
    return (b, v)
end


function calc(prg; init=0)
    reduce((x,f)->f(x), prg, init=init)
end


function rendercalc(btns, x, hi=Int[], width=20; title="")
    buf = IOBuffer()
    io = IOContext(buf, :color=>true)
    println(io, '\n', lpad(' '*title,20,'-'), ' ', '-')
    print(io, "| ")
    printstyled(io, x, color=:green)
    print(io, ' '^(19-length(string(x))), '|')
    println(io, '\n', '-'^22)
    run = 0
    for (i,s) in enumerate(btns)
        if (run+1+length(s)) > width
            println(io)
            run = 0
        end
        print(io, ' ')
        printstyled(io, s, color=:yellow, reverse=i∈hi)
        run += 1 + length(s)
    end
    println(io, '\n', '-'^22)
    takestring!(buf)
end


function play(btns, p; labels, title="", init=0, fps=1.0)
    x, v = init, Int[]
    rendercalc(labels, x, title=title) |> println
    fps>0 && sleep(1/fps)
    for i=p
        v = [v; i]
        x = calc(btns[v])
        rendercalc(labels, x, [i], title=title) |> println
        fps>0 && sleep(1/fps)
        rendercalc(labels, x, title=title) |> println
        fps>0 && sleep(1/fps)
    end
end


function viz(btns; labels, N=typemax(Int), L=10000, fps=1.0)
    n = length(btns)
    fringe = [(0, Int[])]
    seen = Set{Int}()
    res = 0
    for (x,p) in fringe
        x∈seen && continue
        push!(seen, x)
        play(btns, p, labels=labels, title=string(res), fps=fps)
        res += x
        length(p)==N && continue
        for i=1:n
            v = [p; i]
            q = calc(btns[v])
            q<L && push!(fringe, (q,v))
        end
    end
    rendercalc(labels, 0, title=string(res)) |> println
end


function parseargs(args)
    usage = """
    usage: viz.jl [-h] [--fps FPS] <data.txt>
    """
    if isempty(args)
        print(usage); exit()
    end

    fn = nothing
    fps = 1.0
    state = :args

    for s in args
        if state == :args
            if startswith(s, "-")
                if s == "-"
                    fn = stdin
                elseif s == "-h" || s == "-help" || s == "--help"
                    print(usage); exit()
                elseif s == "--fps"
                    state = :fps
                else
                    print(stderr, usage)
                    error("unknown option $s")
                end
            else
                fn = s
            end
        elseif state == :fps
            fps = parse(Float64, s)
            if !isfinite(fps) || isnegative(fps)
                print(stderr, usage)
                error("invalid FPS value: $s")
            end
            state = :args
        end
    end

    isnothing(fn) && (fn = stdin)
    (; fn, fps)
end


function @main(args)
    opt = parseargs(args)
    text = readchomp(opt.fn)
    data,l = parsenotes(text)
    viz(data, labels=l, fps=opt.fps)
    return 0
end

