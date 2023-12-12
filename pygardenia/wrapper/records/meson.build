components = {
  'serde_error':'serde_error.pyx',
  '_keywords':'_keywords.pyx',
}

foreach name, source : components
  py.extension_module(
    name,
    [source],
    include_directories : [inc_np],
    dependencies : [dep_py, libwrapper_dep],
    install : true,
    subdir : 'pygardenia/wrappers/records',
    link_args : link_args
  )
endforeach

python_sources = [
  '__init__.py',
]

py.install_sources(
  python_sources,
  subdir: 'pygardenia/wrappers/records'
)