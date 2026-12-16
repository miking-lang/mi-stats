-- Dense matrices and linear algebra, implemented by the `mi_stats`
-- OCaml library (using Eigen and Stan).
--
-- Note that the externals declared here are not part of the standard
-- Miking compiler's set of externals; a program using them must be
-- compiled by a compiler that includes `miLinalgExtMap` (see
-- `linalg.ext-ocaml.mc`).
--
-- Conventions:
-- * Matrices are immutable. Every operation returns a new matrix.
-- * Indices are 0-based.
-- * Elements are given and returned in row-major order.
-- * Functions specific to matrices of floats have an `f` suffix.
-- * Invalid arguments (mismatched dimensions, indices out of bounds,
--   etc.) are errors that terminate the program. Floating-point
--   results otherwise follow IEEE semantics, e.g., they may be nan.
-- * Converting a sequence to a matrix, or a matrix to a sequence,
--   does not copy the elements when it can avoid it: the sequence is
--   flattened, and then shares its elements with the matrix.

include "seq.mc"
include "bool.mc"
include "float.mc"
include "ext/math-ext.mc"

-- A matrix with elements of type `a`.
type Matrix a

-- A reversible rate matrix, prepared for computing transition matrices
-- (see `reversibleRateMatrixf`).
type RevRateMatrix

--------------------------------------------------------------------------------
-- Creation
--------------------------------------------------------------------------------

external externalMatrixCreatef : Int -> Int -> [Float] -> Matrix Float
-- `matrixCreatef rows cols elems` is the `rows` x `cols` matrix with the
-- elements `elems`, in row-major order.
let matrixCreatef : Int -> Int -> [Float] -> Matrix Float = lam rows. lam cols. lam elems.
  externalMatrixCreatef rows cols elems

external externalMatrixIdentityf : Int -> Matrix Float
-- The `n` x `n` identity matrix.
let matrixIdentityf : Int -> Matrix Float = lam n.
  externalMatrixIdentityf n

external externalMatrixRowVectorf : [Float] -> Matrix Float
-- The 1 x n matrix with the given elements.
let matrixRowVectorf : [Float] -> Matrix Float = lam elems.
  externalMatrixRowVectorf elems

external externalMatrixColVectorf : [Float] -> Matrix Float
-- The n x 1 matrix with the given elements.
let matrixColVectorf : [Float] -> Matrix Float = lam elems.
  externalMatrixColVectorf elems

--------------------------------------------------------------------------------
-- Access and structure, for any element type
--------------------------------------------------------------------------------

external externalMatrixNumRows : all a. Matrix a -> Int
let matrixNumRows : all a. Matrix a -> Int = lam m.
  externalMatrixNumRows m

external externalMatrixNumCols : all a. Matrix a -> Int
let matrixNumCols : all a. Matrix a -> Int = lam m.
  externalMatrixNumCols m

external externalMatrixGet : all a. Matrix a -> Int -> Int -> a
-- `matrixGet m row col` is the element at row `row` and column `col`.
let matrixGet : all a. Matrix a -> Int -> Int -> a = lam m. lam row. lam col.
  externalMatrixGet m row col

external externalMatrixRow : all a. Matrix a -> Int -> Matrix a
-- `matrixRow m row` is row `row` of `m`, as a 1 x n matrix.
let matrixRow : all a. Matrix a -> Int -> Matrix a = lam m. lam row.
  externalMatrixRow m row

external externalMatrixRowCols : all a. Matrix a -> Int -> [Int] -> Matrix a
-- `matrixRowCols m row cols` is the 1 x (length cols) matrix of the
-- elements of row `row` in the columns `cols`, in that order.
let matrixRowCols : all a. Matrix a -> Int -> [Int] -> Matrix a = lam m. lam row. lam cols.
  externalMatrixRowCols m row cols

external externalMatrixTranspose : all a. Matrix a -> Matrix a
let matrixTranspose : all a. Matrix a -> Matrix a = lam m.
  externalMatrixTranspose m

external externalMatrixToSeq : all a. Matrix a -> [a]
-- The elements of the matrix, in row-major order.
let matrixToSeq : all a. Matrix a -> [a] = lam m.
  externalMatrixToSeq m

external externalMatrixEq : all a. all b. (a -> b -> Bool) -> Matrix a -> Matrix b -> Bool
-- `matrixEq eq a b` is true if `a` and `b` have the same dimensions and
-- `eq` holds for each pair of corresponding elements.
let matrixEq : all a. all b. (a -> b -> Bool) -> Matrix a -> Matrix b -> Bool = lam eq. lam a. lam b.
  externalMatrixEq eq a b

--------------------------------------------------------------------------------
-- Float matrices
--------------------------------------------------------------------------------

external externalMatrixScalef : Float -> Matrix Float -> Matrix Float
-- `matrixScalef s m` multiplies each element of `m` by `s`.
let matrixScalef : Float -> Matrix Float -> Matrix Float = lam s. lam m.
  externalMatrixScalef s m

external externalMatrixAddf : Matrix Float -> Matrix Float -> Matrix Float
-- Elementwise sum, of matrices with the same dimensions.
let matrixAddf : Matrix Float -> Matrix Float -> Matrix Float = lam a. lam b.
  externalMatrixAddf a b

external externalMatrixMulf : Matrix Float -> Matrix Float -> Matrix Float
-- Matrix product of an m x k and a k x n matrix.
let matrixMulf : Matrix Float -> Matrix Float -> Matrix Float = lam a. lam b.
  externalMatrixMulf a b

external externalMatrixElemMulf : Matrix Float -> Matrix Float -> Matrix Float
-- Elementwise product, of matrices with the same dimensions.
let matrixElemMulf : Matrix Float -> Matrix Float -> Matrix Float = lam a. lam b.
  externalMatrixElemMulf a b

external externalMatrixElemPowf : Matrix Float -> Float -> Matrix Float
-- `matrixElemPowf m p` raises each element of `m` to the power `p`.
let matrixElemPowf : Matrix Float -> Float -> Matrix Float = lam m. lam p.
  externalMatrixElemPowf m p

external externalMatrixPowf : Matrix Float -> Int -> Matrix Float
-- `matrixPowf m p` is the matrix power m^p, of a square matrix `m` and
-- a non-negative `p` (m^0 is the identity matrix).
let matrixPowf : Matrix Float -> Int -> Matrix Float = lam m. lam p.
  externalMatrixPowf m p

external externalMatrixExpf : Matrix Float -> Matrix Float
-- The matrix exponential of a square matrix (Pade approximation, as
-- implemented by Stan). For transition matrices of reversible rate
-- matrices, `rateMatrixTransitionf` is faster and more accurate.
let matrixExpf : Matrix Float -> Matrix Float = lam m.
  externalMatrixExpf m

external externalMatrixNormalizef : Matrix Float -> Matrix Float
-- Divides each element by the sum of all elements.
let matrixNormalizef : Matrix Float -> Matrix Float = lam m.
  externalMatrixNormalizef m

external externalMatrixMeanf : Matrix Float -> Float
-- The mean of all elements.
let matrixMeanf : Matrix Float -> Float = lam m.
  externalMatrixMeanf m

external externalMatrixRowSumsf : Matrix Float -> Matrix Float
-- The sums of the rows of an m x n matrix, as an m x 1 matrix.
let matrixRowSumsf : Matrix Float -> Matrix Float = lam m.
  externalMatrixRowSumsf m

external externalMatrixNormalizeRowsf : Matrix Float -> (Matrix Float, Float)
-- `matrixNormalizeRowsf m` is `(n, l)`, where `n` is `m` with each row
-- divided by its sum, and `l` is the sum of the logarithms of the row
-- sums. For a matrix of (unnormalized) probabilities, `l` is thus the
-- log of the factor that normalization divided out.
let matrixNormalizeRowsf : Matrix Float -> (Matrix Float, Float) = lam m.
  externalMatrixNormalizeRowsf m

external externalMatrixEqf : Matrix Float -> Matrix Float -> Bool
-- Exact equality: the same dimensions and elements equal by `eqf`.
let matrixEqf : Matrix Float -> Matrix Float -> Bool = lam a. lam b.
  externalMatrixEqf a b

external externalMatrixEqApproxf : Float -> Matrix Float -> Matrix Float -> Bool
-- `matrixEqApproxf eps a b` is true if `a` and `b` have the same
-- dimensions and corresponding elements differ by at most `eps`.
let matrixEqApproxf : Float -> Matrix Float -> Matrix Float -> Bool = lam eps. lam a. lam b.
  externalMatrixEqApproxf eps a b

--------------------------------------------------------------------------------
-- Reversible rate matrices
--------------------------------------------------------------------------------

external externalReversibleRateMatrixf : Matrix Float -> [Float] -> RevRateMatrix
-- `reversibleRateMatrixf q pi` prepares the rate matrix `q` of a
-- reversible continuous-time Markov chain with stationary distribution
-- `pi` for computing transition matrices with `rateMatrixTransitionf`.
-- It computes an eigendecomposition of `q`, so it is worth reusing the
-- result for several transition matrices of the same `q`.
--
-- It is an error unless all of the following hold, with n the number
-- of rows of `q` and the relative tolerance tol = 1e-8:
-- * `q` is n x n and `pi` has length n,
-- * each pi_i is positive and finite,
-- * |sum_i pi_i - 1| <= tol,
-- * each row of `q` sums to 0: |sum_j q_ij| <= tol * max_i |q_ii|,
-- * detailed balance: |pi_i q_ij - pi_j q_ji| <= tol * max_(i != j) |pi_i q_ij|
--   for all i and j.
-- (The tolerance is `rate_matrix_tolerance` in `mi_linalg.ml`.)
let reversibleRateMatrixf : Matrix Float -> [Float] -> RevRateMatrix = lam q. lam pi.
  externalReversibleRateMatrixf q pi

external externalRateMatrixSize : RevRateMatrix -> Int
-- The number of states, i.e., n for an n x n rate matrix.
let rateMatrixSize : RevRateMatrix -> Int = lam rm.
  externalRateMatrixSize rm

external externalRateMatrixTransitionf : RevRateMatrix -> Float -> Matrix Float
-- `rateMatrixTransitionf rm t` is the transition matrix exp(t q) of the
-- rate matrix q of `rm`, for a non-negative and finite time `t`.
let rateMatrixTransitionf : RevRateMatrix -> Float -> Matrix Float = lam rm. lam t.
  externalRateMatrixTransitionf rm t

mexpr

let _eqm = matrixEqApproxf 1e-12 in
let _m = matrixCreatef in

-- Creation and access
let a = _m 2 3 [1., 2., 3., 4., 5., 6.] in
utest matrixNumRows a with 2 in
utest matrixNumCols a with 3 in
utest matrixGet a 0 0 with 1. in
utest matrixGet a 1 2 with 6. in
utest matrixGet a 1 0 with 4. in
utest matrixToSeq a with [1., 2., 3., 4., 5., 6.] in
utest matrixToSeq (_m 0 3 []) with [] in
utest matrixNumCols (_m 4 0 []) with 0 in
-- Creating from a sequence that is not a single array (it is
-- flattened first)
utest matrixToSeq (_m 2 2 (concat [1., 2.] (cons 3. [4.]))) with [1., 2., 3., 4.] in
utest matrixToSeq (_m 1 2 (subsequence [1., 2., 3., 4.] 1 2)) with [2., 3.] in
utest matrixToSeq (matrixIdentityf 3) with [1., 0., 0., 0., 1., 0., 0., 0., 1.] in
utest matrixToSeq (matrixIdentityf 0) with [] in
let rv = matrixRowVectorf [1., 2., 3.] in
utest (matrixNumRows rv, matrixNumCols rv) with (1, 3) in
let cv = matrixColVectorf [1., 2., 3.] in
utest (matrixNumRows cv, matrixNumCols cv) with (3, 1) in
utest matrixToSeq cv with [1., 2., 3.] in

-- Structure
utest matrixRow a 1 with _m 1 3 [4., 5., 6.] using matrixEqf in
utest matrixRowCols a 0 [2, 0, 2] with _m 1 3 [3., 1., 3.] using matrixEqf in
utest matrixRowCols a 1 [] with _m 1 0 [] using matrixEqf in
utest matrixTranspose a with _m 3 2 [1., 4., 2., 5., 3., 6.] using matrixEqf in
utest matrixTranspose (_m 0 2 []) with _m 2 0 [] using matrixEqf in

-- Equality
utest matrixEqf a a with true in
utest matrixEqf a (_m 3 2 [1., 2., 3., 4., 5., 6.]) with false in
utest matrixEqf a (_m 2 3 [1., 2., 3., 4., 5., 7.]) with false in
utest matrixEqf (_m 1 1 [0.]) (_m 1 1 [negf 0.]) with true in
utest matrixEqf (_m 1 1 [nan]) (_m 1 1 [nan]) with false in
utest matrixEq eqf a a with true in
utest matrixEq (lam x. lam y. eqf (mulf 2. x) y) a (matrixScalef 2. a) with true in
utest matrixEq eqf a (_m 3 2 [1., 2., 3., 4., 5., 6.]) with false in
utest matrixEqApproxf 0.1 a (_m 2 3 [1.05, 2., 3., 4., 5., 6.]) with true in
utest matrixEqApproxf 0.01 a (_m 2 3 [1.05, 2., 3., 4., 5., 6.]) with false in

-- Elementwise operations
utest matrixScalef 2. a with _m 2 3 [2., 4., 6., 8., 10., 12.] using matrixEqf in
utest matrixAddf a a with _m 2 3 [2., 4., 6., 8., 10., 12.] using matrixEqf in
utest matrixElemMulf a a with _m 2 3 [1., 4., 9., 16., 25., 36.] using matrixEqf in
utest matrixElemPowf (_m 1 3 [1., 4., 9.]) 0.5 with _m 1 3 [1., 2., 3.] using matrixEqf in
utest matrixNormalizef (_m 1 2 [1., 3.]) with _m 1 2 [0.25, 0.75] using matrixEqf in
utest matrixMeanf a with 3.5 in
utest matrixRowSumsf a with _m 2 1 [6., 15.] using matrixEqf in
let nr = matrixNormalizeRowsf (_m 2 2 [1., 3., 2., 2.]) in
utest nr.0 with _m 2 2 [0.25, 0.75, 0.5, 0.5] using matrixEqf in
utest nr.1 with addf (log 4.) (log 4.) using eqfApprox 1e-12 in

-- Products, for the fixed sizes (square and row vector times square
-- for 2-4) and the general case.
let iota = lam n. create n (lam i. int2float (addi i 1)) in
-- Product by definition, for comparison
let mulRef = lam a. lam b.
  let m = matrixNumRows a in
  let k = matrixNumCols a in
  let n = matrixNumCols b in
  _m m n (create (muli m n) (lam idx.
    let i = divi idx n in
    let j = modi idx n in
    foldl addf 0. (create k (lam l. mulf (matrixGet a i l) (matrixGet b l j))))) in
utest matrixMulf (_m 2 2 [1., 2., 3., 4.]) (_m 2 2 [5., 6., 7., 8.])
with _m 2 2 [19., 22., 43., 50.] using matrixEqf in
let checkMul = lam m. lam k. lam n.
  let a = _m m k (iota (muli m k)) in
  let b = matrixScalef 0.5 (_m k n (reverse (iota (muli k n)))) in
  matrixEqf (matrixMulf a b) (mulRef a b) in
utest checkMul 2 2 2 with true in
utest checkMul 3 3 3 with true in
utest checkMul 4 4 4 with true in
utest checkMul 5 5 5 with true in
utest checkMul 1 2 2 with true in
utest checkMul 1 3 3 with true in
utest checkMul 1 4 4 with true in
utest checkMul 1 5 5 with true in
utest checkMul 2 3 4 with true in
utest checkMul 4 3 1 with true in
utest checkMul 3 0 2 with true in
utest checkMul 0 3 2 with true in

-- Matrix powers
let fib = _m 2 2 [1., 1., 1., 0.] in
utest matrixPowf fib 0 with matrixIdentityf 2 using matrixEqf in
utest matrixPowf fib 1 with fib using matrixEqf in
utest matrixPowf fib 5 with _m 2 2 [8., 5., 5., 3.] using matrixEqf in
utest matrixPowf fib 10 with _m 2 2 [89., 55., 55., 34.] using matrixEqf in
-- Against repeated multiplication, for exponents with each pattern of
-- low bits; I + (cyclic shift) has small integer powers, so the
-- results are exact.
let shiftPlusId = lam n.
  _m n n (create (muli n n) (lam idx.
    let i = divi idx n in
    let j = modi idx n in
    if or (eqi i j) (eqi j (modi (addi i 1) n)) then 1. else 0.)) in
let powRef = lam m. lam p.
  foldl (lam acc. lam. matrixMulf acc m) (matrixIdentityf (matrixNumRows m)) (make p ()) in
let checkPow = lam n.
  let m = shiftPlusId n in
  forAll (lam p. matrixEqf (matrixPowf m p) (powRef m p)) (create 10 (lam p. p)) in
utest checkPow 3 with true in
utest checkPow 5 with true in

-- Matrix exponential
utest matrixExpf (_m 2 2 [0., 0., 0., 0.]) with matrixIdentityf 2 using _eqm in
utest matrixExpf (_m 2 2 [1., 0., 0., 2.]) with _m 2 2 [exp 1., 0., 0., exp 2.] using _eqm in
utest matrixExpf (_m 2 2 [0., 1., 0., 0.]) with _m 2 2 [1., 1., 0., 1.] using _eqm in
utest matrixExpf (_m 3 3 [0., 1., 0., 0., 0., 1., 0., 0., 0.])
with _m 3 3 [1., 1., 0.5, 0., 1., 1., 0., 0., 1.] using _eqm in
utest matrixExpf (_m 0 0 []) with _m 0 0 [] using matrixEqf in

-- Rate matrices
-- Jukes-Cantor: exp(tQ)_ii = 1/4 + 3/4 e^(-4t/3), _ij = 1/4 - 1/4 e^(-4t/3)
let third = divf 1. 3. in
let jc = _m 4 4
  [ negf 1., third, third, third
  , third, negf 1., third, third
  , third, third, negf 1., third
  , third, third, third, negf 1.] in
let jcRm = reversibleRateMatrixf jc [0.25, 0.25, 0.25, 0.25] in
utest rateMatrixSize jcRm with 4 in
let jcRef = lam t.
  let e = exp (divf (mulf (negf 4.) t) 3.) in
  let d = addf 0.25 (mulf 0.75 e) in
  let o = subf 0.25 (mulf 0.25 e) in
  _m 4 4 [d, o, o, o, o, d, o, o, o, o, d, o, o, o, o, d] in
utest rateMatrixTransitionf jcRm 0.1 with jcRef 0.1 using _eqm in
utest rateMatrixTransitionf jcRm 2.5 with jcRef 2.5 using _eqm in
utest rateMatrixTransitionf jcRm 0. with matrixIdentityf 4 using _eqm in
utest rateMatrixTransitionf jcRm 0.7 with matrixExpf (matrixScalef 0.7 jc) using _eqm in

-- A general time-reversible rate matrix, q_ij = r_ij pi_j for
-- symmetric exchangeabilities r, for each size to cover both the
-- fixed and the dynamic code paths.
let gtr = lam n.
  let pi =
    let w = create n (lam i. int2float (addi i 1)) in
    let s = foldl addf 0. w in
    map (lam x. divf x s) w in
  let r = lam i. lam j. int2float (addi 1 (addi i j)) in
  let offDiag = lam i. lam j. mulf (r i j) (get pi j) in
  let row = lam i.
    let tot = foldl addf 0. (create n (lam j. if eqi i j then 0. else offDiag i j)) in
    create n (lam j. if eqi i j then negf tot else offDiag i j) in
  (_m n n (join (create n row)), pi) in
let checkGtr = lam n. lam t.
  match gtr n with (q, pi) in
  let rm = reversibleRateMatrixf q pi in
  matrixEqApproxf 1e-10 (rateMatrixTransitionf rm t) (matrixExpf (matrixScalef t q)) in
utest checkGtr 2 0.3 with true in
utest checkGtr 3 0.3 with true in
utest checkGtr 4 0.3 with true in
utest checkGtr 4 3.0 with true in
utest checkGtr 7 0.3 with true in
-- Rows of a transition matrix sum to 1
utest
  match gtr 5 with (q, pi) in
  matrixRowSumsf (rateMatrixTransitionf (reversibleRateMatrixf q pi) 1.3)
with _m 5 1 [1., 1., 1., 1., 1.] using _eqm in

()
