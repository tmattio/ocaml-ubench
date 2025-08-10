(lang dune 3.19)

(name ubench)

(generate_opam_files true)

(source
 (github tmattio/ubench))

(authors "Thibaut Mattio <thibaut.mattio@gmail.com>")

(maintainers "Thibaut Mattio <thibaut.mattio@gmail.com>")

(license ISC)

(implicit_transitive_deps false)

(package
 (name ubench)
 (synopsis "A zero-dependency, single-file benchmarking library for OCaml")
 (description
  "Simple, fast, and accurate benchmarking with a clean API. No external dependencies - just copy the file and start benchmarking. Features include statistical analysis with confidence intervals, hierarchical benchmark organization, smart sampling with variance-based convergence, and multiple output formats (tables, JSON, CSV).")
 (depends ocaml dune)
 (tags
  (benchmarking performance testing microbenchmark statistics)))
