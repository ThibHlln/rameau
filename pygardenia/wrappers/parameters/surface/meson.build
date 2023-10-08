components = {
  'progressive_reservoir':'progressive_reservoir.pyx',
  'thornthwaite_reservoir':'thornthwaite_reservoir.pyx',
}

foreach name, source : components
  py.extension_module(
    name,
    [source],
    include_directories : [inc_np],
    dependencies : [dep_py, libwrapper_dep],
    install : true,
    subdir : 'pygardenia/wrappers/parameters/surface',
    link_args : link_args
  )
endforeach

python_sources = [
  '__init__.py',
  'progressive_reservoir.pyi',
  'thornthwaite_reservoir.pyi',
]

py.install_sources(
  python_sources,
  subdir: 'pygardenia/wrappers/parameters/surface'
)