-- OCaml implementations of the externals declared in `linalg.mc`.
--
-- A compiler that wants to support these externals should add
-- `miLinalgExtMap` to the external implementations it passes to
-- `compileMCore`, e.g.:
--
--   { mkEmptyHooks compileOcaml with
--     externalImpls = foldl1 mapUnion
--       [globalExternalImplsMap, miStatsExtMap, miLinalgExtMap] }
--
-- The generated OCaml code depends on the `mi_stats` OCaml library,
-- which must thus be findable by `ocamlfind` (e.g., via `OCAMLPATH`).
--
-- Sequences are passed to and from OCaml unconverted (`tyunknown_`),
-- as `Boot.Intrinsics.Mseq.t`: `Mseq.Helpers.to_array` flattens a
-- sequence without copying when it already is (or can be collapsed
-- into) a single array, and matrices and sequences then share that
-- array. Neither is ever mutated, so the sharing is not observable.

include "map.mc"
include "string.mc"
include "ocaml/ast.mc"
include "mexpr/ast-builder.mc"

let miLinalgExtMap =
  use OCamlTypeAst in
  mapFromSeq cmpString
  [
    ("externalMatrixCreatef", [
      { expr = "(fun r c s -> Mi_stats.Mi_linalg.create_f r c (Boot.Intrinsics.Mseq.Helpers.to_array s))",
        ty = tyarrows_ [tyint_, tyint_, tyunknown_, otyopaque_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixIdentityf", [
      { expr = "Mi_stats.Mi_linalg.identity_f",
        ty = tyarrows_ [tyint_, otyopaque_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixRowVectorf", [
      { expr = "(fun s -> Mi_stats.Mi_linalg.row_vector_f (Boot.Intrinsics.Mseq.Helpers.to_array s))",
        ty = tyarrows_ [tyunknown_, otyopaque_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixColVectorf", [
      { expr = "(fun s -> Mi_stats.Mi_linalg.col_vector_f (Boot.Intrinsics.Mseq.Helpers.to_array s))",
        ty = tyarrows_ [tyunknown_, otyopaque_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixNumRows", [
      { expr = "Mi_stats.Mi_linalg.num_rows",
        ty = tyarrows_ [otyopaque_, tyint_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixNumCols", [
      { expr = "Mi_stats.Mi_linalg.num_cols",
        ty = tyarrows_ [otyopaque_, tyint_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixGet", [
      { expr = "Mi_stats.Mi_linalg.get",
        ty = tyarrows_ [otyopaque_, tyint_, tyint_, tyunknown_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixRow", [
      { expr = "Mi_stats.Mi_linalg.row",
        ty = tyarrows_ [otyopaque_, tyint_, otyopaque_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixRowCols", [
      { expr = "(fun m r s -> Mi_stats.Mi_linalg.row_cols m r (Boot.Intrinsics.Mseq.Helpers.to_array s))",
        ty = tyarrows_ [otyopaque_, tyint_, tyunknown_, otyopaque_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixTranspose", [
      { expr = "Mi_stats.Mi_linalg.transpose",
        ty = tyarrows_ [otyopaque_, otyopaque_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixToSeq", [
      { expr = "(fun m -> Boot.Intrinsics.Mseq.Helpers.of_array (Mi_stats.Mi_linalg.to_array m))",
        ty = tyarrows_ [otyopaque_, tyunknown_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixEq", [
      { expr = "Mi_stats.Mi_linalg.eq",
        ty = tyarrows_ [tyunknown_, otyopaque_, otyopaque_, tybool_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixScalef", [
      { expr = "Mi_stats.Mi_linalg.scale_f",
        ty = tyarrows_ [tyfloat_, otyopaque_, otyopaque_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixAddf", [
      { expr = "Mi_stats.Mi_linalg.add_f",
        ty = tyarrows_ [otyopaque_, otyopaque_, otyopaque_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixMulf", [
      { expr = "Mi_stats.Mi_linalg.mul_f",
        ty = tyarrows_ [otyopaque_, otyopaque_, otyopaque_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixElemMulf", [
      { expr = "Mi_stats.Mi_linalg.elem_mul_f",
        ty = tyarrows_ [otyopaque_, otyopaque_, otyopaque_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixElemPowf", [
      { expr = "Mi_stats.Mi_linalg.elem_pow_f",
        ty = tyarrows_ [otyopaque_, tyfloat_, otyopaque_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixPowf", [
      { expr = "Mi_stats.Mi_linalg.pow_f",
        ty = tyarrows_ [otyopaque_, tyint_, otyopaque_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixExpf", [
      { expr = "Mi_stats.Mi_linalg.exp_f",
        ty = tyarrows_ [otyopaque_, otyopaque_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixNormalizef", [
      { expr = "Mi_stats.Mi_linalg.normalize_f",
        ty = tyarrows_ [otyopaque_, otyopaque_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixMeanf", [
      { expr = "Mi_stats.Mi_linalg.mean_f",
        ty = tyarrows_ [otyopaque_, tyfloat_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixRowSumsf", [
      { expr = "Mi_stats.Mi_linalg.row_sums_f",
        ty = tyarrows_ [otyopaque_, otyopaque_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixNormalizeRowsf", [
      { expr = "Mi_stats.Mi_linalg.normalize_rows_f",
        ty = tyarrows_ [otyopaque_, otytuple_ [otyopaque_, tyfloat_]],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixEqf", [
      { expr = "Mi_stats.Mi_linalg.eq_f",
        ty = tyarrows_ [otyopaque_, otyopaque_, tybool_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalMatrixEqApproxf", [
      { expr = "Mi_stats.Mi_linalg.eq_approx_f",
        ty = tyarrows_ [tyfloat_, otyopaque_, otyopaque_, tybool_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalReversibleRateMatrixf", [
      { expr = "(fun q s -> Mi_stats.Mi_linalg.reversible_rate_matrix_f q (Boot.Intrinsics.Mseq.Helpers.to_array s))",
        ty = tyarrows_ [otyopaque_, tyunknown_, otyopaque_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalRateMatrixSize", [
      { expr = "Mi_stats.Mi_linalg.rate_matrix_size",
        ty = tyarrows_ [otyopaque_, tyint_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ]),
    ("externalRateMatrixTransitionf", [
      { expr = "Mi_stats.Mi_linalg.rate_matrix_transition_f",
        ty = tyarrows_ [otyopaque_, tyfloat_, otyopaque_],
        libraries = ["mi_stats"],
        cLibraries = []
      }
    ])
  ]
