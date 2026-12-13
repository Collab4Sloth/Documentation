# Microstructure generator

`SLOTH` provides a generator of initial microstructures: polycrystals described by a Voronoi or Laguerre tessellation, with bubbles (or pores, precipitates...) placed on the grain boundaries or anywhere in the domain. The generator gives the initial conditions of the order parameters, as a partition of unity, and of the other variables (chemical potentials, concentrations).

The fields are analytical functions of the position, defined everywhere and periodic in the periodic directions. They are therefore independent of the mesh, of the number of MPI processes and of the adaptive mesh refinement, and can be given directly to the [`Variables`](../Variables/index.md) as initial conditions.

The generator is built in four steps:

1. a box ([`Box`](#box)),
2. a tessellation of the box into grains ([`Tessellation`](#tessellation)),
3. a set of bubbles ([`Bubbles`](#bubbles)), optionally placed on the grain boundaries computed by [`compute_topology`](#topology),
4. the initial fields ([`Microstructure`](#fields)).

All the random draws use a portable random number generator: the same microstructure is obtained on every platform, every MPI process and every run with the same seed.

!!! note "Voro++"
    The tessellation, the bubbles and the fields do not need any external library. Only the explicit geometry of the grain boundaries (`compute_topology`), used to place bubbles on the boundaries of an arbitrary tessellation, requires [Voro++](https://math.lbl.gov/voro++/)[@rycroft2009voro]. It is available if `SLOTH` is built with Voro++ (`--voro` option of `envSloth.sh`, see the [installation guide](../../../Started/Installation/sources.md)).

## __Box__ {#box}

The box is defined by its origin, its lengths and its periodicity in each direction. It must be the same as the domain of the mesh.

!!! example "Periodic square box"
    In this example, the box is a square of $`20\times 20\,\mu\mathrm{m}^2`$ (lengths in nm), periodic in both directions.

    ```c++
    Box<2> box;
    box.origin = {0., 0.};
    box.length = {20000., 20000.};
    box.periodic = {true, true};
    ```

## __Tessellation__ {#tessellation}

The grains are the cells of a Voronoi tessellation or, if the seeds have weights, of a Laguerre tessellation: the cell of the seed $`i`$ is the set of the points $`\mathbf{x}`$ of smallest power $`\pi_i(\mathbf{x}) = \lVert\mathbf{x} - \mathbf{s}_i\rVert^2 - w_i`$, where $`\mathbf{s}_i`$ is the position of the seed and $`w_i = r_i^2`$ its weight ($`w_i = 0`$ for all the seeds: Voronoi tessellation). Several seeds can belong to the same grain.

The seeds can be:

=== "Drawn at random"
    Seeds drawn uniformly in the box, at a minimal distance from each other (periodic images included). In this example, 8 seeds are drawn in the box with the seed 2026 of the random numbers, at least 300 nm apart:

    ```c++
    const int nb_grains = 8;
    const std::uint32_t seed = 2026;
    const double min_distance = 300.;
    auto tessellation = Tessellation<3>::random(box, nb_grains, seed, min_distance);
    ```

=== "Given"
    A vector of `Seed` (position, weight, grain). In this example, two grains of a Voronoi tessellation are defined by one seed each:

    ```c++
    std::vector<Seed<2>> seeds = {{{5000., 5000.}, 0., 0}, {{15000., 8000.}, 0., 1}};
    auto tessellation = Tessellation<2>(box, seeds);
    ```

=== "Read from a file"
    One seed per line: the coordinates, then the radius of the generating sphere if the second argument is `true` (Laguerre weight $`r^2`$). Other columns are ignored, as well as empty lines and lines starting with `#`. The grain of each seed is its index in the file.

    ```c++
    auto tessellation = Tessellation<2>::from_file("seeds.txt", box);
    ```

=== "Read from an external CSV file"
    File written by another tool: the box lengths on the first line (checked against the box), then one sphere per line, `x , y , z , r , phase`, with coordinates relative to the origin of the box ($`z = 0`$ in 2D). Each sphere gives a seed of weight $`r^2`$ ($`r = 0`$: Voronoi). The grain of each seed is its index in the file.

    ```text
    1200 , 1200 , 1200
    263.21 , 495.61 , 1171.96 , 0 , 0
    237.77 , 1094.06 , 669.90 , 0 , 0
    ...
    ```

    ```c++
    auto tessellation = Tessellation<3>::from_external_csv("seeds.csv", box);
    ```

!!! warning "Size of the box"
    In a periodic direction, the box must hold at least two cells across. The cost of the evaluation of the fields grows with the number of seeds: the generator is intended for a few tens of grains.

## __Bubbles__ {#bubbles}

Bubbles are spheres (disks in 2D) of given center, radius and phase. Several phases can be used, for instance gas bubbles and pores: each phase gives its own field. The bubbles can be given (`Bubbles<DIM>(box, bubbles)`), read from a file (`Bubbles<DIM>::from_file`, one bubble per line, `x y [z] radius [phase]`) or from an external CSV file (`Bubbles<DIM>::from_external_csv`, same format as above), or placed with `Bubbles<DIM>::place`.

`place` puts the bubbles one by one, the largest first, without overlap (periodic images included), on sites:

- discrete points (`BubbleSites::points`), for instance the centers of the grain faces or the corners of the grains, drawn without replacement;
- simplices (`BubbleSites::simplices`): segments in 2D, triangles in 3D, for instance the grain boundaries, on which the centers are drawn uniformly.

Each `BubblePlacement` gives the sites, the number of bubbles, the law of the radii and the phase. The placements are processed in order: the bubbles of the first placement are placed first.

| Law of the radii | Definition |
| --- | --- |
| `RadiusLaw::constant(r)` | radius $`r`$ |
| `RadiusLaw::uniform(r_min, r_max)` | uniform in $`[r_\mathrm{min}, r_\mathrm{max})`$ |
| `RadiusLaw::lognormal(mean, sd)` | lognormal of given mean and standard deviation of the radius |

: Table 1 - laws of the radii of the bubbles

| Option (`PlacementOptions`) | Default | Description |
| --- | --- | --- |
| `gap` | `0` | minimal gap between two bubbles |
| `wall_distance` | `0` | minimal distance of the centers to the non-periodic walls of the box |
| `mirror_planes` | none | symmetry planes: every bubble is completed by its mirror images |
| `rng_seed` | `0` | seed of the random numbers |

: Table 2 - options of the placement of the bubbles

Figure 1 shows the use of a mirror plane: the bubbles of the hexagonal cell are placed with the mirror plane $`x = 0`$, which is also the plane $`x = L_x/2`$ by periodicity. Each bubble comes with its mirror image, so that the half cell $`x \in [0, L_x/2]`$ can be computed alone with symmetry conditions.

<figure markdown="span">
    ![mirror_plane](img/test3sym_micro.png){  width=1000px}
    <figcaption>Figure 1: bubbles placed with a mirror plane in a cell of four hexagonal grains, slices at z = 70, 140 and 210 nm (test3sym of the fission gas examples)
    </figcaption>
</figure>

!!! warning "Number of bubbles"
    If a site cannot receive the requested number of bubbles, the placement stops with an error. Random placement without overlap becomes difficult before a high coverage is reached: on short segments (for instance short triple lines in 3D), the free space left between the bubbles quickly becomes too small. Check that the requested density can be placed, and the resulting volume fraction, before choosing it.

### __Grain boundaries__ {#topology}

With Voro++, `compute_topology` gives the grain boundaries of a tessellation:

- the faces, between two grains (segments in 2D, polygons in 3D),
- the triple lines (3D), where at least three grains meet,
- the corners, where at least three (2D) or four (3D) grains meet.

The functions `face_center_sites`, `face_sites`, `triple_line_center_sites`, `triple_line_sites` and `corner_sites` give the corresponding sites of `place`. Figure 2 shows 14 bubbles placed with `face_sites` on the grain boundaries of a periodic 2D tessellation of 5 grains. `face_measure` gives the length (2D) or area (3D) of a face, which can be used to set the number of bubbles from a density per unit area.

<figure markdown="span">
    ![voronoi_2d](img/test2_micro.png){  width=600px}
    <figcaption>Figure 2: periodic Voronoi tessellation of 5 grains in a square box of side 20000 nm, with 14 bubbles placed on the grain boundaries; the black dots are the seeds and the bubbles cut by the box are drawn with their periodic images (test2 of the fission gas examples)
    </figcaption>
</figure>

!!! example "Bubbles on the grain boundaries of a 3D polycrystal"
    In this example, the bubbles are placed on the grain boundaries of the 3D tessellation drawn above, in three steps: 4 bubbles on the corners, then 111 bubbles on the triple lines, then 166 bubbles on the faces. All the bubbles have a radius of 44 nm. Each step only uses the space left free by the previous ones: the bubbles of the triple lines do not overlap the bubbles of the corners, and so on.

    ```c++
    const auto topology = compute_topology(tessellation);

    BubblePlacement<3> on_corners;
    on_corners.sites = topology.corner_sites();
    on_corners.count = 4;
    on_corners.radius = RadiusLaw::constant(44.);

    BubblePlacement<3> on_triple_lines;
    on_triple_lines.sites = topology.triple_line_sites();
    on_triple_lines.count = 111;
    on_triple_lines.radius = RadiusLaw::constant(44.);

    BubblePlacement<3> on_faces;
    on_faces.sites = topology.face_sites();
    on_faces.count = 166;
    on_faces.radius = RadiusLaw::constant(44.);

    PlacementOptions<3> options;
    options.rng_seed = 2019;
    const auto bubbles = Bubbles<3>::place(box, {on_corners, on_triple_lines, on_faces}, options);
    ```

Figures 3 and 4 show the bubbles placed by this example.

<figure markdown="span">
    ![voronoi_3d_slices](img/test4_micro.png){  width=1000px}
    <figcaption>Figure 3: bubbles on the corners, the triple lines and the faces of a periodic 3D tessellation of 8 grains, slices at z = 300, 600 and 900 nm (test4 of the fission gas examples)
    </figcaption>
</figure>

<figure markdown="span">
    ![voronoi_3d_view](img/test4_view.png){  width=600px}
    <figcaption>Figure 4: 3D view of the same microstructure, with transparent grain boundaries
    </figcaption>
</figure>

Without Voro++, the topology can be filled by hand, for instance for a regular lattice of grains. Figures 5 and 6 show a cell of four hexagonal grains whose faces and triple lines are given by hand: the bubbles are placed on the triple lines, then on the faces.

<figure markdown="span">
    ![honeycomb_slices](img/test3_micro.png){  width=1000px}
    <figcaption>Figure 5: bubbles on the triple lines and on the faces of a cell of four hexagonal grains, slices at z = 70, 140 and 210 nm (test3 of the fission gas examples)
    </figcaption>
</figure>

<figure markdown="span">
    ![honeycomb_view](img/test3_view.png){  width=600px}
    <figcaption>Figure 6: 3D view of the same cell, with transparent grain boundaries (option --render of plot_microstructure.py)
    </figcaption>
</figure>

## __Initial fields__ {#fields}

`Microstructure` gathers the tessellation, the bubbles and the width $`\ell`$ of the diffuse interfaces. With the profile $`p(d) = \frac{1}{2}\left(1 + \tanh(2d/\ell)\right)`$, $`d_g`$ the signed distance to the boundary of the grain $`g`$ (positive inside) and $`d_k`$ the signed distance to the nearest bubble of the phase $`k`$ (negative inside), the fields are:

```math

\begin{align}
\eta_{b,k} &= \frac{p(-d_k)}{\max\left(1, \sum_l p(-d_l)\right)}
\\[6pt]
\eta_g &= \left(1 - \sum_k \eta_{b,k}\right)\frac{p(d_g)}{\sum_h p(d_h)}
\end{align}

```

They form a partition of unity, $`\sum_g \eta_g + \sum_k \eta_{b,k} = 1`$ everywhere. On a boundary between two grains, the profile is the usual $`\tanh`$ profile; the normalization only acts near the triple junctions, where the profiles alone would sum to more than one. With $`\ell = 0`$, the fields are step functions.

| Method | Initial condition |
| --- | --- |
| `grain_function(g)` | field $`\eta_g`$ of the grain $`g`$ |
| `bubble_function(k)` | field $`\eta_{b,k}`$ of the bubble phase $`k`$ (default: 0) |
| `mixture_function(v_m, {v_1, ...})` | $`\left(1 - \sum_k \eta_{b,k}\right) v_m + \sum_k \eta_{b,k}\, v_k`$: value $`v_m`$ in the grains and $`v_k`$ in the bubbles of the phase $`k`$, with the same interfaces (chemical potential, concentration...) |

: Table 3 - initial conditions given by `Microstructure`

!!! example "Initial conditions of the order parameters"
    In this example, the microstructure is built with an interface width of 30 nm. Each grain gives the initial condition of one order parameter, `eta_g1` to `eta_gN`, and the bubbles give the initial condition of `eta_b`.

    ```c++
    const double width = 30.;
    const Microstructure<3> microstructure(tessellation, bubbles, width);

    VARS vars;
    for (int g = 0; g < tessellation.nb_grains(); g++) {
      const std::string name = "eta_g" + std::to_string(g + 1);
      vars.add(VAR(&spatial, bcs, name, Glossary::PhaseField, 2, microstructure.grain_function(g)));
    }
    vars.add(VAR(&spatial, bcs, "eta_b", Glossary::PhaseField, 2, microstructure.bubble_function()));
    ```

!!! example "Initial condition of a chemical potential"
    In this example, the chemical potential of the gas is initialized with the value `mu_matrix` in the grains and `mu_bubble` in the bubbles, with the same diffuse interfaces as the order parameters. The microstructure has one phase of bubbles: the vector of the values in the bubbles has one element. With several phases of bubbles, it has one value per phase.

    ```c++
    const double mu_matrix = 0.;
    const double mu_bubble = 0.1;
    auto mu_g = VAR(&spatial, bcs, "mu_g", Glossary::ChemicalPotential, 2,
                    microstructure.mixture_function(mu_matrix, {mu_bubble}));
    ```

The functions share the data of the microstructure: the `Microstructure` object may be destroyed before them.

## __Visualization__ {#visualization}

The seeds, the bubbles and the grain boundaries can be written for a check before the simulation:

```c++
if (mfem::Mpi::WorldRank() == 0) {
  tessellation.write("microstructure_seeds.txt");        // x y [z] radius grain
  bubbles.write("microstructure_bubbles.txt");           // x y [z] radius phase
  topology.write_vtk("microstructure_boundaries.vtk");   // faces, triple lines and corners (ParaView)
}
```

The script [plot_microstructure.py](https://github.com/Collab4Sloth/SLOTH/tree/master/scripts/plot_microstructure.py) draws the grains and the bubbles from these files: the whole box in 2D, one or several slices in 3D.

```bash
python3 plot_microstructure.py microstructure_seeds.txt --box 1200 1200 1200 \
  --bubbles microstructure_bubbles.txt --slice 300 600 900 -o micro.png
```

| Option | Description |
| --- | --- |
| `--box Lx Ly [Lz]` | box lengths (required) |
| `--origin x0 y0 [z0]` | box origin (default: 0) |
| `--non-periodic 0 1 2` | non-periodic directions (default: all periodic) |
| `--bubbles file` | bubble file |
| `--slice z [z ...]` | 3D: slices at the given values of $`z`$, one panel per slice (default: middle of the box) |
| `--resolution N` | pixels along $`x`$ (default: 600) |
| `-o file` | output image |
| `--vti file` | 3D: VTK image of the grains and of the bubbles, for ParaView |
| `--render file` | 3D: view with transparent grain boundaries and bubbles (requires PyVista) |
| `--voxels N` | 3D: voxels along $`x`$ for `--vti` and `--render` (default: 128) |

: Table 4 - options of `plot_microstructure.py`

!!! warning "Python packages"
    The script needs `numpy` and `matplotlib`. `PyVista` is only needed for `--render`: without it, the slices and the `--vti` output remain available.
