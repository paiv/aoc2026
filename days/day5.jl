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
    rx = r"\[(?:(\d)|(\*\d)|(/\d)|(\d->\d)|(oct)|(bksp))\]"
    parsebutton.(eachmatch(rx, text))
end


function calc(prg; init=0)
    reduce((x,f)->f(x), prg, init=init)
end


function solve(data; N=typemax(Int), L=10000)
    btns = parsenotes(data)
    n = length(btns)
    fringe = [(0, Int[])]
    seen = Set{Int}()
    for (x,p) in fringe
        x∈seen && continue
        push!(seen, x)
        length(p)==N && continue
        for i=1:n
            v = [p; i]
            q = calc(btns[v])
            q<L && push!(fringe, (q,v))
        end
    end
    sum(seen)
end


part1(data) = solve(data, N=3)
part2(data) = solve(data)


function @main(args)
    data = raw"""
    [9] [*9] [/2] [1->9] [oct] [bksp]
    """
    @assert part1(data) == 4268
    @assert part2(data) == 35332647

    fn = isempty(args) ? "day5.in" :
        args[1] == "-" ? stdin : args[1]
    data = readchomp(fn)
    println("part1: ", part1(data))
    println("part2: ", part2(data))
    return 0
end
