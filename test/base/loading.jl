module test_base_loading

# from julia/base/loading.jl
#
# see also TestStdlibs/test/pkg/loading.jl

using Test
using Pkg

if VERSION >= v"1.11"
Base.track_nested_precomp # function
    Base.precompilation_stack # ::Vector{Base.PkgId}
Base.loading_extension # ::Bool
Base.loadable_extensions # ::Union{Nothing,Vector{PkgId}}
Base.precompiling_extension # ::Bool
Base.include_package_for_output # function
    Base.__toplevel__ # baremodule
  # Base.newly_inferred # ::Vector{Core.CodeInstance}

# Extensions #
Base.EXT_PRIMED # ::Dict{PkgId,Vector{PkgId}}
Base.EXT_DORMITORY # ::Dict{PkgId,Vector{ExtensionId}}
Base.EXT_DORMITORY_FAILED # ::Vector{ExtensionId}
Base.insert_extension_triggers # function
Base.run_package_callbacks # function
Base.retry_load_extensions # function

Base.isprecompiled # function
Base.isrelocatable # function

Base.pkgorigins # ::Dict{PkgId,PkgOrigin}
Base.loaded_modules # ::Dict{PkgId,Module}
Base.loaded_precompiles # ::Dict{PkgId,Vector{Module}}
Base.loaded_modules_order # ::Vector{Module}()

### Cache
Base.find_all_in_cache_path


pkgid = Base.identify_package(Test, "Test")
if isempty(Base.precompilation_stack)
    pkgs = [pkgid]
    Base.track_nested_precomp(pkgs)
    @test Base.precompilation_stack == pkgs
end
@test endswith(Base.compilecache_dir(pkgid), string(VERSION.major, ".", VERSION.minor, "/Test"))
@test Base.isprecompiled(pkgid; ignore_loaded = true)

### Base.isrelocatable
@test Base.isrelocatable(pkgid) # Return whether a given PkgId within the active project is precompiled
                                # and the associated cache is relocatable.

if VERSION >= v"1.14.0-DEV.3193" # julia commit 415c71d448
freshest_path = Base.compilecache_freshest_path(pkgid; ignore_loaded=true)
elseif VERSION >= v"1.13.0-DEV.1253"
freshest_path = Base.compilecache_freshest_path(pkgid)
else
freshest_path = Base.compilecache_path(pkgid)
end
open(freshest_path, "r") do io
    @test !iszero(Base.isvalid_cache_header(io))
    # mutable struct Base.CacheHeaderIncludes
    # id       :: Base.PkgId
    # filename :: String
    # fsize    :: UInt64
    # hash     :: UInt32
    # mtime    :: Float64
    # modpath  :: Vector{String}
    _, (includes, includes_srcfiles, _), _... = Base._parse_cache_header(io, freshest_path)
    @test Set(map(x -> x.filename, includes)) == includes_srcfiles
end

@test Base.loading_extension === false
@test Base.loadable_extensions === nothing
@test Base.precompiling_extension === false
if VERSION >= v"1.15-DEV"
    @test names(Base.__toplevel__, all = true) == [:__toplevel__,
                                                   :_internal_syntax_version]
end
if VERSION >= v"1.12.0-DEV.1400" # julia commit b7b79eb8f6
    @test Base.newly_inferred == Core.CodeInstance[]
end
@test Base.EXT_PRIMED isa Dict
@test Base.EXT_DORMITORY isa Dict
@test Base.EXT_DORMITORY_FAILED == Base.ExtensionId[]
@test Base.pkgorigins isa Dict{Base.PkgId, Base.PkgOrigin}
# mutable struct PkgOrigin
#     path::Union{String,Nothing}
#     cachepath::Union{String,Nothing}
#     version::Union{VersionNumber,Nothing}
# end
@test Base.loaded_modules isa Dict
@test Base.loaded_precompiles isa Dict
@test Module[Core, Base, Main] == Base.loaded_modules_order[1:3]
end # if

origin = get(Base.pkgorigins, pkgid, nothing)
@test endswith(origin.path, "Test/src/Test.jl")


Base.find_package
Base.identify_package
Base.identify_package_env
Base.locate_package
Base.is_stdlib
Base.module_build_id

pkg_path::String = Base.find_package("Pkg")
@test pathof(Pkg) == pkg_path

@lock Base.require_lock begin
    pkgid_pkg::Base.PkgId = Base.identify_package("Pkg")
    @test Base.PkgId(Pkg) == pkgid_pkg
    @test pkgid_pkg == Base.identify_package(Pkg, "Pkg")

    (pkgid, env) = Base.identify_package_env(Pkg, "Pkg")
    @test pkgid == pkgid_pkg
    @test env === nothing

    @test Base.locate_package(pkgid_pkg) == pkg_path
    @test Base.is_stdlib(pkgid_pkg)
end # @lock

modbuild_id = Base.module_build_id(Pkg)
@test modbuild_id isa UInt128

function load_syms_action(m::Module)
    @test isempty(keys(m.syms))
end

function load_syms()
    code = """
    const syms = Dict()
    """
    m = Module()
    include_string(m, code, "syms.jl")
    invokelatest(load_syms_action, m)
end
load_syms()

if VERSION >= v"1.15.0-DEV.1256" # julia commit e584da7e85
Base.JIImageSection
Base.JIHeader
end

# from julia/base/loading.jl
#=
struct JIImageSection
    offset::UInt64
    size::UInt64
end

struct JIHeader
    magic::NTuple{8, UInt8}
    format_version::UInt16
    bom::UInt16
    pointer_size::UInt8
    reserved::UInt8
    header_size::UInt16
    flags::UInt32
    checksum::UInt32
    compat::NTuple{128, UInt8}
    preferred_base::UInt64
    payload_start::UInt64
    payload_size::UInt64
    heap_size::UInt64
    pointer_free_offset::UInt64
    gvar_objects::UInt64
    world::UInt64
    typeinf_world::UInt64
    gensym_counter::UInt64
    imports::JIImageSection
    auxdata::JIImageSection
    strtab::JIImageSection
    binds::JIImageSection
    slides::JIImageSection
    specials::JIImageSection
    gvars::JIImageSection
    fixup_types::JIImageSection
    fixup_objs::JIImageSection
    fptrs::JIImageSection
end
=#

# from julia/src/staticdata_utils.c
#=
typedef struct {
    uint64_t offset, size;
} jl_image_section_t;

#define JI_COMPAT_SIZE 128

// NOTE: This struct must be kept in sync with JIHeader in base/loading.jl
typedef struct _jl_ji_header_t {
    char magic[8];
    uint16_t format_version;
    uint16_t bom;
    uint8_t pointer_size;
    uint8_t reserved;
    uint16_t header_size;
    uint32_t flags;
    uint32_t checksum;
    char compat[JI_COMPAT_SIZE];
    uint64_t preferred_base;
    uint64_t payload_start;
    uint64_t payload_size;
    uint64_t heap_size;
    uint64_t pointer_free_offset;
    uint64_t gvar_objects;
    uint64_t world, typeinf_world, gensym_counter;
    jl_image_section_t imports, auxdata, strtab, binds, slides, specials, gvars, fixup_types, fixup_objs, fptrs;
} jl_ji_header_t;
=#

end # module test_base_loading
