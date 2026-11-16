using Test
using Giac, GiacSlate
using SlateExtensionsBase: slate_render

@testset "GiacSlate" begin
    @testset "a derivation: notes as paragraphs, steps as aligned displays" begin
        @giac_var k a
        d = @derivation begin
            "Square **it**, with \$k\$ real:"
            k2 := k^2
            k^2 + 1
            "Then *again*:"
            @realign
            a + 1
        end
        html = slate_render(d).html
        @test startswith(html, "<div class=\"md giac-derivation\"")
        @test occursin("<p>Square <strong>it</strong>, with \$k\$ real:</p>", html)
        @test occursin("<p>Then <em>again</em>:</p>", html)
        @test count("\\begin{aligned}", html) == 2
        @test occursin("&amp;=", html)                                  # escaped for HTML
        # each display opens with the invisible row of its segment's widest sides, in display style
        @test count("\\hphantom{\\begin{matrix}\\displaystyle", html) == 2
    end

    @testset "a matrix reaches a math field as a matrix environment" begin
        @test GiacSlate._field_tex(raw"\left(\begin{array}{cc}x&y\\1&2\end{array}\right)") ==
              raw"\begin{pmatrix}x&y\\1&2\end{pmatrix}"
        @test GiacSlate._field_tex(raw"\frac{1}{x}") == raw"\frac{1}{x}"
        tex = giac_src_to_tex("matrix([[x,y,4],[5,6,x],[4,6,1]])")
        @test occursin(raw"\begin{pmatrix}", tex) && !occursin("array", tex)
    end

    @testset "MathJSON from the Compute Engine becomes GIAC source" begin
        src = GiacSlate._giac_src
        @test src(Any["x", Any["Add", "x", 1]]) == "(x*(x+1))"          # a variable before a bracket multiplies
        @test src(Any["ω", "t"]) == "(omega*t)"
        @test src(Any["Sin", "x"]) == "sin(x)"
        @test src(Any["f", "x", "y"]) == "f(x,y)"                        # several arguments: a function call
        @test src(Dict("num" => "1500.0")) == "1500"                     # an integral decimal stays exact
        @test src(Dict("num" => "+3.25")) == "3.25"
        @test src("x_1") == "x_1" && src("omega_n") == "omega_n"
        @test src(Any["Divide", 1, "x"]) == "(1)/(x)"
    end

    @testset "a note's math is left as written" begin
        @test GiacSlate._note_html(raw"if $a < b$ and **c**") == raw"if $a &lt; b$ and <strong>c</strong>"
        @test GiacSlate._note_html(raw"$**x**$") == raw"$**x**$"
    end
end
