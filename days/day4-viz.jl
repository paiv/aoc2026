#!/usr/bin/env julia


function parsenotes(text)
    split(text)
end


function viz(data)
    buf = IOBuffer()
    io = IOContext(buf, :color=>true)
    plt = Dict('?'=>245, 'r'=>:light_red, 'g'=>:light_green, 'b'=>:light_blue,
        'o'=>:yellow, 'y'=>:light_yellow, 'v'=>:light_magenta)
    for s in data
        for c in s
            printstyled(io, c, color=plt[c])
        end
        println(io)
    end
    takestring!(buf) |> print
end


function parseargs(args)
    usage = """
    usage: viz.jl [-h] <data.txt>
    """
    if isempty(args)
        print(usage); exit()
    end

    fn = nothing
    state = :args

    for s in args
        if state == :args
            if startswith(s, "-")
                if s == "-"
                    fn = stdin
                elseif s == "-h" || s == "-help" || s == "--help"
                    print(usage); exit()
                else
                    print(stderr, usage)
                    error("unknown option $s")
                end
            else
                fn = s
            end
        end
    end

    isnothing(fn) && (fn = stdin)
    (; fn)
end


function @main(args)
    opt = parseargs(args)
    text = readchomp(opt.fn)
    data = parsenotes(text)
    viz(data)
    return 0
end

