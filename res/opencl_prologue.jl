# outlined functionality to avoid GC frame allocation
@noinline function throw_api_error(res)
    throw(CLError(res))
end

macro CL_MAKE_VERSION(major, minor, patch)
    quote
        VersionNumber($major, $minor, $patch)
    end
end

const intptr_t = Cssize_t
