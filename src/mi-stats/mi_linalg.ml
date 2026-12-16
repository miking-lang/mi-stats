(* Dense matrices and linear algebra; the MCore interface is
   `src/lib/linalg.mc`, which documents each function.

   A matrix is an immutable record of its dimensions and its elements
   in row-major order. The elements are an ordinary OCaml array, so a
   `float mat` holds a flat float array that the C++ code (Eigen) can
   read and write in place, without copying, and conversions to and
   from MCore sequences can share the array with the sequence.

   Operations specific to float matrices (suffixed `_f`) check their
   arguments, allocate the result here, and then call a `[@@noalloc]`
   C++ stub that fills it in (see `ocaml/linalg/`). Operations that
   work for any element type are plain OCaml.

   Invalid arguments are errors that terminate the program, like the
   errors raised by the C++ code (see `ocaml/utils/mi_error.cpp`). *)

(* NOTE: the C++ stubs read the fields of this record by position. *)
type 'a mat = { rows : int; cols : int; data : 'a array }

let error fmt =
  Printf.ksprintf
    (fun msg ->
      prerr_string ("ERROR(mi-stats): " ^ msg ^ "\n") ;
      exit 1 )
    fmt

let dims m = Printf.sprintf "%d x %d" m.rows m.cols

(* A float array that the C++ code can use is flat. Arrays of floats
   made by OCaml always are, unless OCaml is configured with
   `-no-flat-float-array`, which `mi_vector_conv.cpp` refuses to build
   with; this check guards against arrays of boxed floats made with
   `Obj`. *)
let check_flat name (a : float array) =
  if Array.length a > 0 && Obj.tag (Obj.repr a) <> Obj.double_array_tag then
    error "%s: internal error: not a flat float array" name

(* === Generic operations, for any element type === *)

let num_rows m = m.rows

let num_cols m = m.cols

let check_row name m r =
  if r < 0 || r >= m.rows then
    error "%s: row %d out of bounds for a %s matrix" name r (dims m)

let check_col name m c =
  if c < 0 || c >= m.cols then
    error "%s: column %d out of bounds for a %s matrix" name c (dims m)

let get m r c =
  check_row "matrixGet" m r ;
  check_col "matrixGet" m c ;
  Array.unsafe_get m.data ((r * m.cols) + c)

let row m r =
  check_row "matrixRow" m r ;
  {rows= 1; cols= m.cols; data= Array.sub m.data (r * m.cols) m.cols}

let row_cols m r (cols : int array) =
  check_row "matrixRowCols" m r ;
  let data =
    Array.map
      (fun c ->
        check_col "matrixRowCols" m c ;
        Array.unsafe_get m.data ((r * m.cols) + c) )
      cols
  in
  {rows= 1; cols= Array.length cols; data}

external transpose_floats : float mat -> float mat -> unit
  = "mi_linalg_transpose"
[@@noalloc]

let transpose (m : 'a mat) : 'a mat =
  let len = m.rows * m.cols in
  if len = 0 then {rows= m.cols; cols= m.rows; data= [||]}
  else if Obj.tag (Obj.repr m.data) = Obj.double_array_tag then (
    (* Fast path for float matrices: 'a = float here. *)
    let fm : float mat = Obj.magic m in
    let out = {rows= m.cols; cols= m.rows; data= Array.create_float len} in
    transpose_floats fm out ; Obj.magic out )
  else
    let data = Array.make len (Array.unsafe_get m.data 0) in
    for r = 0 to m.rows - 1 do
      for c = 0 to m.cols - 1 do
        Array.unsafe_set data
          ((c * m.rows) + r)
          (Array.unsafe_get m.data ((r * m.cols) + c))
      done
    done ;
    {rows= m.cols; cols= m.rows; data}

(* The result shares its array with the matrix; neither is ever
   mutated. *)
let to_array m = m.data

let eq (f : 'a -> 'b -> bool) (a : 'a mat) (b : 'b mat) =
  a.rows = b.rows && a.cols = b.cols
  &&
  let rec work i =
    i < 0 || (f (Array.unsafe_get a.data i) (Array.unsafe_get b.data i) && work (i - 1))
  in
  work ((a.rows * a.cols) - 1)

(* === Float matrices === *)

let alloc_f rows cols = {rows; cols; data= Array.create_float (rows * cols)}

(* The matrix shares `data` with the caller (e.g., a flattened MCore
   sequence), which must thus never mutate it. *)
let create_f rows cols (data : float array) =
  if rows < 0 || cols < 0 then
    error "matrixCreatef: negative dimensions %d x %d" rows cols ;
  if Array.length data <> rows * cols then
    error "matrixCreatef: a %d x %d matrix needs %d elements, got %d" rows
      cols (rows * cols) (Array.length data) ;
  check_flat "matrixCreatef" data ;
  {rows; cols; data}

let identity_f n =
  if n < 0 then error "matrixIdentityf: negative size %d" n ;
  let data = Array.make (n * n) 0.0 in
  for i = 0 to n - 1 do
    Array.unsafe_set data ((i * n) + i) 1.0
  done ;
  {rows= n; cols= n; data}

let row_vector_f (data : float array) =
  check_flat "matrixRowVectorf" data ;
  {rows= 1; cols= Array.length data; data}

let col_vector_f (data : float array) =
  check_flat "matrixColVectorf" data ;
  {rows= Array.length data; cols= 1; data}

let check_same_dims name a b =
  if a.rows <> b.rows || a.cols <> b.cols then
    error "%s: dimension mismatch, %s and %s" name (dims a) (dims b)

let check_square name m =
  if m.rows <> m.cols then
    error "%s: expected a square matrix, got %s" name (dims m)

external mul_stub : float mat -> float mat -> float mat -> unit
  = "mi_linalg_mul"
[@@noalloc]

let mul_f a b =
  if a.cols <> b.rows then
    error "matrixMulf: dimension mismatch, %s times %s" (dims a) (dims b) ;
  let out = alloc_f a.rows b.cols in
  mul_stub a b out ; out

external pow_stub : float mat -> int -> float mat -> unit = "mi_linalg_pow"
[@@noalloc]

let pow_f a p =
  check_square "matrixPowf" a ;
  if p < 0 then error "matrixPowf: negative exponent %d" p ;
  let out = alloc_f a.rows a.cols in
  pow_stub a p out ; out

external add_stub : float mat -> float mat -> float mat -> unit
  = "mi_linalg_add"
[@@noalloc]

let add_f a b =
  check_same_dims "matrixAddf" a b ;
  let out = alloc_f a.rows a.cols in
  add_stub a b out ; out

external scale_stub : (float[@unboxed]) -> float mat -> float mat -> unit
  = "mi_linalg_scale_wrapped" "mi_linalg_scale_unwrapped"
[@@noalloc]

let scale_f s a =
  let out = alloc_f a.rows a.cols in
  scale_stub s a out ; out

external elem_mul_stub : float mat -> float mat -> float mat -> unit
  = "mi_linalg_elem_mul"
[@@noalloc]

let elem_mul_f a b =
  check_same_dims "matrixElemMulf" a b ;
  let out = alloc_f a.rows a.cols in
  elem_mul_stub a b out ; out

external elem_pow_stub : float mat -> (float[@unboxed]) -> float mat -> unit
  = "mi_linalg_elem_pow_wrapped" "mi_linalg_elem_pow_unwrapped"
[@@noalloc]

let elem_pow_f a p =
  let out = alloc_f a.rows a.cols in
  elem_pow_stub a p out ; out

external expm_stub : float mat -> float mat -> unit = "mi_linalg_expm"
[@@noalloc]

let exp_f a =
  check_square "matrixExpf" a ;
  let out = alloc_f a.rows a.cols in
  expm_stub a out ; out

external sum_stub : float mat -> (float[@unboxed])
  = "mi_linalg_sum_wrapped" "mi_linalg_sum_unwrapped"
[@@noalloc]

let mean_f a = sum_stub a /. float_of_int (a.rows * a.cols)

external normalize_stub : float mat -> float mat -> unit
  = "mi_linalg_normalize"
[@@noalloc]

let normalize_f a =
  let out = alloc_f a.rows a.cols in
  normalize_stub a out ; out

external row_sums_stub : float mat -> float mat -> unit = "mi_linalg_row_sums"
[@@noalloc]

let row_sums_f a =
  let out = alloc_f a.rows 1 in
  row_sums_stub a out ; out

external normalize_rows_stub : float mat -> float mat -> (float[@unboxed])
  = "mi_linalg_normalize_rows_wrapped" "mi_linalg_normalize_rows_unwrapped"
[@@noalloc]

let normalize_rows_f a =
  let out = alloc_f a.rows a.cols in
  let log_factor = normalize_rows_stub a out in
  (out, log_factor)

(* Exact elementwise equality, as `=` on floats (so -0.0 equals 0.0
   and nan equals nothing). *)
let eq_f (a : float mat) (b : float mat) =
  a.rows = b.rows && a.cols = b.cols
  &&
  let rec work i =
    i < 0 || (Array.unsafe_get a.data i = Array.unsafe_get b.data i && work (i - 1))
  in
  work ((a.rows * a.cols) - 1)

let eq_approx_f eps (a : float mat) (b : float mat) =
  a.rows = b.rows && a.cols = b.cols
  &&
  let rec work i =
    i < 0
    || Float.abs (Array.unsafe_get a.data i -. Array.unsafe_get b.data i) <= eps
       && work (i - 1)
  in
  work ((a.rows * a.cols) - 1)

(* === Reversible rate matrices === *)

(* `dec` is the decomposition described in `cpp/linalg/mi_linalg_rate.hpp`. *)
type rate_matrix = { n : int; dec : float array }

(* The relative tolerance of the checks in `reversible_rate_matrix_f`.
   The checks and this value are documented on `reversibleRateMatrixf`
   in `src/lib/linalg.mc`; keep the two in sync. *)
let rate_matrix_tolerance = 1e-8

external rate_decompose_stub : float mat -> float array -> float array -> bool
  = "mi_linalg_rate_decompose"
[@@noalloc]

let reversible_rate_matrix_f (q : float mat) (pi : float array) =
  let name = "reversibleRateMatrixf" in
  let tol = rate_matrix_tolerance in
  check_square name q ;
  check_flat name pi ;
  let n = q.rows in
  if Array.length pi <> n then
    error "%s: a %s rate matrix needs a stationary distribution of length %d, got %d"
      name (dims q) n (Array.length pi) ;
  let q_ i j = Array.unsafe_get q.data ((i * n) + j) in
  (* Written as `not (... <= ...)` etc. so that nan fails the checks. *)
  Array.iteri
    (fun i p ->
      if not (p > 0.0 && p < Float.infinity) then
        error "%s: stationary probability %d is %g, not positive and finite" name i p )
    pi ;
  let sum_pi = Array.fold_left ( +. ) 0.0 pi in
  if not (Float.abs (sum_pi -. 1.0) <= tol) then
    error "%s: the stationary distribution sums to %.17g, not 1" name sum_pi ;
  let max_diag = ref 0.0 in
  for i = 0 to n - 1 do
    max_diag := Float.max !max_diag (Float.abs (q_ i i))
  done ;
  for i = 0 to n - 1 do
    let s = ref 0.0 in
    for j = 0 to n - 1 do
      s := !s +. q_ i j
    done ;
    if not (Float.abs !s <= tol *. !max_diag) then
      error "%s: row %d of the rate matrix sums to %g, not 0" name i !s
  done ;
  let max_flow = ref 0.0 in
  for i = 0 to n - 1 do
    for j = 0 to n - 1 do
      if i <> j then max_flow := Float.max !max_flow (Float.abs (pi.(i) *. q_ i j))
    done
  done ;
  for i = 0 to n - 1 do
    for j = i + 1 to n - 1 do
      let fwd = pi.(i) *. q_ i j and bwd = pi.(j) *. q_ j i in
      if not (Float.abs (fwd -. bwd) <= tol *. !max_flow) then
        error
          "%s: the rate matrix is not reversible with respect to the stationary \
           distribution: pi_%d q_%d%d = %g but pi_%d q_%d%d = %g"
          name i i j fwd j j i bwd
    done
  done ;
  let dec = Array.create_float (n + (2 * n * n)) in
  if not (rate_decompose_stub q pi dec) then
    error "%s: the eigendecomposition did not converge" name ;
  {n; dec}

let rate_matrix_size rm = rm.n

external rate_transition_stub :
  int -> (float[@unboxed]) -> float array -> float mat -> unit
  = "mi_linalg_rate_transition_wrapped" "mi_linalg_rate_transition_unwrapped"
[@@noalloc]

let rate_matrix_transition_f rm t =
  if not (t >= 0.0 && t < Float.infinity) then
    error "rateMatrixTransitionf: time %g is not non-negative and finite" t ;
  let out = alloc_f rm.n rm.n in
  rate_transition_stub rm.n t rm.dec out ;
  out
