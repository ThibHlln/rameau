components = {
  'pumping_reservoir':'pumping_reservoir.pyx',
  'pumping':'pumping.pyx',
}

foreach name, source : components
  py.extension_module(
    name,
    [source],
    include_directories : [inc_np],
    dependencies : [dep_py, libwrapper_dep],
    install : true,
    subdir : 'pygardenia/wrappers/parameters/pumping',
    link_args : link_args
  )
endforeach

python_sources = [
  '__init__.py',
  'pumping_reservoir.pyi',
  'pumping.pyi',
]

py.install_sources(
  python_sources,
  subdir: 'pygardenia/wrappers/parameters/pumping'
)