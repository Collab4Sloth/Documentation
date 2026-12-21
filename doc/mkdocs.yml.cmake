site_name: SLOTH 
repo_url: https://github.com/Collab4Sloth/
use_directory_urls: false
copyright: Copyright &copy; 2024 C. Introïni, R. Prat [(CEA.IRESNE.DEC)
markdown_extensions:  
  - toc:
      toc_depth: 6
      permalink: true
  - attr_list
  - pymdownx.emoji:
      emoji_index: !!python/name:material.extensions.emoji.twemoji
      emoji_generator: !!python/name:material.extensions.emoji.to_svg
  - md_in_html
  - pymdownx.superfences
  - pymdownx.tabbed:
      alternate_style: true
  - admonition
  - pymdownx.details
  - pymdownx.highlight:
      anchor_linenums: true
      line_spans: __span
      pygments_lang_class: true
  - pymdownx.inlinehilite
  - pymdownx.snippets:
      base_path: $relative
  - def_list
  - pymdownx.tasklist:
      custom_checkbox: true
  - pymdownx.arithmatex:
      generic: true
  - footnotes
  - markdown_katex:
      no_inline_svg: False
      insert_fonts_css: False


edit_uri: edit/main/docs/
plugins:
  - search
  - bibtex:
      bib_file: "docs/References/biblio.bib"

extra_css:
  - styles/extra.css
  - https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/katex.min.css

extra_javascript:
  - javascripts/katex.js
  - https://cdn.jsdelivr.net/npm/katex@0.16.11/dist/katex.min.js
  - https://cdn.jsdelivr.net/npm/katex@0.17.11/dist/contrib/auto-render.min.js

theme: 
# name: readthedocs
  name: material
  logo: img/sloth_bl.png
  icon:
    repo: fontawesome/brands/github
    previous: fontawesome/solid/angle-left
    next: fontawesome/solid/angle-right
    edit: material/pencil 
    view: material/eye

  features:
    - navigation.indexes 
    - navigation.tabs
    - navigation.top
    - navigation.instant
    # - navigation.instant.progress
    - navigation.tracking
    - content.tabs.link
    - content.code.copy
    - content.code.select
  palette:
    primary: black
    accent: black
########################################
########################################
docs_dir: '@DOCS_DIR@'
########################################
########################################
nav:
  - Home: index.md
  - Getting Started:
    - Started/index.md
    - Installation guide:
      - Started/Installation/index.md
      - Started/Installation/linux.md
      - Started/Installation/sources.md
      - Started/Installation/mac.md
      - Started/Installation/cluster.md
      - Started/Installation/cluster_source.md
      - Started/Installation/libtorch.md
      - Started/Installation/sympy.md
      - Started/Installation/use_installed.md
    - HowTo: 
      - Started/HowTo/index.md
      - Basic features:
        - Started/HowTo/Simple/index.md
      - Tutorials:
        - Started/HowTo/Tutorials/index.md
        - Started/HowTo/Tutorials/InputFile/index.md
        - Started/HowTo/Tutorials/Coefficients/index.md
        - Started/HowTo/Tutorials/SaveRestart/index.md
        - Started/HowTo/Tutorials/AMR/index.md
        - Started/HowTo/Tutorials/Parallel/index.md
        - Benchmark cases, step by step:
          - Started/HowTo/Tutorials/Benchmarks/index.md
          - Spinodal decomposition: Started/HowTo/Tutorials/Benchmarks/Spinodal/index.md
          - Sintering of two crystallites: Started/HowTo/Tutorials/Benchmarks/Sintering/index.md
    - Examples:
      - Started/Examples/index.md
      - Cahn-Hilliard: 
        - Started/Examples/CahnHilliard/index.md
        - Example 1:
          - Started/Examples/CahnHilliard/example1/index.md
        - Example 2:
          - Started/Examples/CahnHilliard/example2/index.md
        - Example 3:
          - Started/Examples/CahnHilliard/example3/index.md
        - Example 4:
          - Started/Examples/CahnHilliard/example4/index.md
        - Example 5:
          - Started/Examples/CahnHilliard/example5/index.md
        - Example 6:
          - Started/Examples/CahnHilliard/example6/index.md
        - Example 7:
          - Started/Examples/CahnHilliard/example7/index.md
      - Allen-Cahn:
        - Started/Examples/AllenCahn/index.md
        - Example 1:
          - Started/Examples/AllenCahn/example1/index.md
        - Example 2:
          - Started/Examples/AllenCahn/example2/index.md
        - Example 3:
          - Started/Examples/AllenCahn/example3/index.md
        - Example 4:
          - Started/Examples/AllenCahn/example4/index.md
      - Allen-Cahn + Cahn Hilliard:
        - Started/Examples/Multiphasefield/index.md
        - Example 1:
          - Started/Examples/Multiphasefield/example1/index.md
        - Example 2:
          - Started/Examples/Multiphasefield/example2/index.md
        - Example 3:
          - Started/Examples/Multiphasefield/example3/index.md
      - Mass Diffusion:
        - Started/Examples/MassDiffusion/index.md
        - Example 1:
          - Started/Examples/MassDiffusion/example1/index.md
      - Heat Transfer:
        - Started/Examples/HeatTransfer/index.md
        - Example 1:
          - Started/Examples/HeatTransfer/example1/index.md
        - Example 2:
          - Started/Examples/HeatTransfer/example2/index.md
        - Example 3:
          - Started/Examples/HeatTransfer/example3/index.md
        - Example 4:
          - Started/Examples/HeatTransfer/example4/index.md
      - Time integration:
        - Started/Examples/TimeIntegration/index.md
        - Example 1:
          - Started/Examples/TimeIntegration/example1/index.md
        - Example 2:
          - Started/Examples/TimeIntegration/example2/index.md
      - Fission gas:
        - Started/Examples/FissionGas/index.md
        - Example 1:
          - Started/Examples/FissionGas/example1/index.md
        - Example 2:
          - Started/Examples/FissionGas/example2/index.md
        - Example 3:
          - Started/Examples/FissionGas/example3/index.md
        - Example 4:
          - Started/Examples/FissionGas/example4/index.md
        - Example 5:
          - Started/Examples/FissionGas/example5/index.md
        - Example 6:
          - Started/Examples/FissionGas/example6/index.md
        - Example 7:
          - Started/Examples/FissionGas/example7/index.md
      - Mechanics:
        - Started/Examples/Mechanics/index.md
        - Example 1:
          - Started/Examples/Mechanics/example1/index.md
        - Example 2:
          - Started/Examples/Mechanics/example2/index.md
        - Example 3:
          - Started/Examples/Mechanics/example3/index.md
        - Example 4:
          - Started/Examples/Mechanics/example4/index.md
        - Example 5:
          - Started/Examples/Mechanics/example5/index.md
        - Example 6:
          - Started/Examples/Mechanics/example6/index.md
      - CALPHAD:
        - Started/Examples/Calphad/index.md
    - Code quality: Started/Quality/quality.md
  - User Manual: 
    - Documentation/User/index.md
    - Documentation/User/Aliases/index.md
    - Documentation/User/Glossary/index.md
    - Documentation/User/Parameters/index.md
    - Documentation/User/Variables/index.md
    - Documentation/User/AnalyticalFunctions/index.md
    - Documentation/User/Coefficients/index.md
    - Documentation/User/Microstructure/index.md
    - Spatial discretization:
      - Documentation/User/SpatialDiscretization/index.md
      - Documentation/User/SpatialDiscretization/Meshing/index.md
      - Documentation/User/SpatialDiscretization/BoundaryConditions/index.md
    - Multiphysics Coupling Scheme:
      - Documentation/User/MultiPhysicsCouplingScheme/index.md
      - Documentation/User/MultiPhysicsCouplingScheme/Time/index.md
      - Documentation/User/MultiPhysicsCouplingScheme/Couplings/index.md
      - Problems:
        - Documentation/User/MultiPhysicsCouplingScheme/Problems/index.md
        - Partial Differential Equations:
          - Documentation/User/MultiPhysicsCouplingScheme/Problems/PDEs/index.md
        - Documentation/User/MultiPhysicsCouplingScheme/Problems/0D/index.md
        - Documentation/User/MultiPhysicsCouplingScheme/Problems/Remainder/index.md
      - Documentation/User/MultiPhysicsCouplingScheme/Convergence/index.md
    - Documentation/User/Solvers/index.md
    - Documentation/User/PostProcessing/index.md
    - Documentation/User/AMR/index.md
    - Documentation/User/Extensions/index.md
    - Documentation/User/Profiling/index.md
  - Modelling Description: 
    - Documentation/Physical/index.md
  - Code Documentation: 
    - Documentation/Code/index.md
  - Applications:
    - Applications/index.md
  - References: 
    - References/index.md
  - About: 
    - About/index.md
