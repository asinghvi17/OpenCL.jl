module CheckedWrapperTests
    using OpenCL: cl
    using OpenCL.cl: CL_SUCCESS, CL_OUT_OF_RESOURCES, CL_MEM_OBJECT_ALLOCATION_FAILURE,
                     CL_OUT_OF_HOST_MEMORY, CL_INVALID_VALUE, throw_api_error

    const initialized = Ref(true)

    # Argument names deliberately overlap with the retry loop's local names.
    cl.@checked function status_call(res, phase)
        phase[] += 1
        return res[min(phase[], length(res))]
    end
end

@testset "checked API retries" begin
    for sig in (:(f(x::Int...)), :(f(x=1)), :(f(::Int)), :(f(; x=1)))
        ex = Expr(:function, sig, quote cl.CL_SUCCESS end)
        @test_throws AssertionError macroexpand(@__MODULE__, :(cl.@checked $ex))
    end
    W = CheckedWrapperTests
    for failure in (cl.CL_OUT_OF_RESOURCES, cl.CL_MEM_OBJECT_ALLOCATION_FAILURE,
                    cl.CL_OUT_OF_HOST_MEMORY)
        for retries in 0:2
            phase = Ref(0)
            statuses = vcat(fill(failure, retries), cl.CL_SUCCESS)
            @test W.status_call(statuses, phase) === nothing
            @test phase[] == retries + 1
        end
        phase = Ref(0)
        @test_throws cl.CLError W.status_call([failure], phase)
        @test phase[] == 3
    end
    phase = Ref(0)
    @test_throws cl.CLError W.status_call([cl.CL_INVALID_VALUE], phase)
    @test phase[] == 1
    phase = Ref(0)
    @test W.unchecked_status_call([cl.CL_OUT_OF_RESOURCES], phase) == cl.CL_OUT_OF_RESOURCES
    @test phase[] == 1
end
