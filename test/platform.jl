@testset "Info" begin
    @test length(cl.platforms()) == cl.num_platforms()

    @test cl.platform() != nothing
    @test pointer(cl.platform()) != C_NULL
    @test cl.platform().opencl_version isa VersionNumber
end

@testset "Equality" begin
    platform       = cl.platforms()[1]
    platform_copy  = cl.platforms()[1]

    @test pointer(platform) == pointer(platform_copy)
    @test hash(platform) == hash(platform_copy)
    @test isequal(platform, platform)

    if length(cl.platforms()) > 1
        p1 = cl.platforms()[1]
        for p2 in cl.platforms()[2:end]
            @test pointer(p2) != pointer(p1)
            @test hash(p2) != hash(p1)
            @test !isequal(p2, p1)
        end
    end
end

@testset "device ordering keys" begin
    pci_zero = (domain=UInt32(0), bus=UInt32(0), device=UInt32(0), func=UInt32(0))
    pci_one = (domain=UInt32(0), bus=UInt32(1), device=UInt32(0), func=UInt32(0))
    keys = [(pci, id, name, vendor)
            for pci in (missing, pci_zero, pci_one)
            for id in (missing, Base.UUID(0), Base.UUID(1))
            for name in ("a", "b") for vendor in (UInt32(0), UInt32(1))]
    @test sortperm(keys) == sortperm(keys; by=key -> cl.device_sort_key(key...))
end
