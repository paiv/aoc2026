#!/usr/bin/env julia


parsenotes(s) = parserow.(split(s))
parserow(s) = parse.(Int, split(s,['-',',']))


function viz(data)
    text = join("$k -- $v\n"
        for (k,vs...) in data for v in vs)
 
    """
    graph {
    bgcolor = "#202124"
    node [color = "#5F626B", fontcolor = "#f1f3f4"]
    edge [color = "#5F626B"]
    $text
    }
    """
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
    viz(data) |> print
    return 0
end

