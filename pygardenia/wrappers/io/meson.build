components = {
  'input':'input.pyx',
  'input_control':'input_control.pyx',
  'output':'output.pyx',
  'output_control':'output_control.pyx',
}

foreach name, source : components
  py.extension_module(
    name,
    [source],
    include_directories : [inc_np],
    dependencies : [dep_py, libwrapper_dep],
    install : true,
    subdir : 'pygardenia/wrappers/io',
    link_args : link_args
  )
endforeach

python_sources = [
  '__init__.py',
  'input.pyi',
  'input_control.pyi',
  'output.pyi',
  'output_control.pyi',
]

py.install_sources(
  python_sources,
  subdir: 'pygardenia/wrappers/io'
)