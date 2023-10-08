components = {
  'groundwater':'groundwater.pyx',
  'groundwater_reservoir':'groundwater_reservoir.pyx',
  'storage':'storage.pyx',
}

foreach name, source : components
  py.extension_module(
    name,
    [source],
    include_directories : [inc_np],
    dependencies : [dep_py, libwrapper_dep],
    install : true,
    subdir : 'pygardenia/wrappers/parameters/groundwater',
    link_args : link_args
  )
endforeach

python_sources = [
  '__init__.py',
  'groundwater.pyi',
  'groundwater_reservoir.pyi',
  'storage.pyi',
]

py.install_sources(
  python_sources,
  subdir: 'pygardenia/wrappers/parameters/groundwater'
)