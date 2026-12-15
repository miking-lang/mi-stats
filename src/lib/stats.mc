-- Statistics functions implemented by the `mi_stats` OCaml library.
--
-- Note that the externals declared here are not part of the standard
-- Miking compiler's set of externals; a program using them must be
-- compiled by a compiler that includes `miStatsExtMap` (see
-- `stats.ext-ocaml.mc`).

include "math.mc"
include "bool.mc"
include "float.mc"
include "seq.mc"
include "ext/math-ext.mc"

-- Special functions
external externalLogGamma : Float -> Float
let logGamma : Float -> Float = lam x. externalLogGamma x
-- log (n choose k)
external externalLogCombination : Int -> Int -> Float
let logCombination : Int -> Int -> Float = lam n. lam k. externalLogCombination n k

-- Bernoulli
external externalBernoulliLogPmf : Bool -> Float -> Float
external externalBernoulliSample ! : Float -> Bool
let bernoulliPmf = lam p:Float. lam x:Bool.
  exp (externalBernoulliLogPmf x p)
let bernoulliLogPmf = lam p:Float. lam x:Bool.
  externalBernoulliLogPmf x p
let bernoulliSample = lam p:Float.
  externalBernoulliSample p

-- Beta-binomial, with N trials and shape parameters alpha and beta (as in Stan)
external externalBetaBinomialLogPmf : Int -> Int -> Float -> Float -> Float
external externalBetaBinomialSample ! : Int -> Float -> Float -> Int
let betaBinomialLogPmf : Int -> Float -> Float -> Int -> Float = lam n. lam alpha. lam beta. lam x.
  externalBetaBinomialLogPmf x n alpha beta
let betaBinomialPmf : Int -> Float -> Float -> Int -> Float = lam n. lam alpha. lam beta. lam x.
  exp (betaBinomialLogPmf n alpha beta x)
let betaBinomialSample : Int -> Float -> Float -> Int = lam n. lam alpha. lam beta.
  externalBetaBinomialSample n alpha beta

-- Beta, with shape parameters alpha and beta (as in Stan)
external externalBetaLogPdf : Float -> Float -> Float -> Float
external externalBetaSample ! : Float -> Float -> Float
let betaLogPdf : Float -> Float -> Float -> Float = lam alpha. lam beta. lam x.
  -- for continuity purposes
  if or
    (and (eqf x 0.) (eqf alpha 1.))
    (and (eqf x 1.) (eqf beta 1.)) then
      if and (eqf x 0.) (eqf alpha 1.) then
        log beta
      else
        log alpha
  else
    externalBetaLogPdf x alpha beta
let betaPdf : Float -> Float -> Float -> Float = lam alpha. lam beta. lam x.
  exp (betaLogPdf alpha beta x)
let betaSample = lam alpha:Float. lam beta:Float.
  externalBetaSample alpha beta

-- Binomial, with N trials and success probability theta (as in Stan)
external externalBinomialLogPmf : Int -> Int -> Float -> Float
external externalBinomialSample ! : Int -> Float -> Int
let binomialLogPmf : Int -> Float -> Int -> Float = lam n. lam theta. lam x.
  externalBinomialLogPmf x n theta
let binomialPmf : Int -> Float -> Int -> Float = lam n. lam theta. lam x.
  exp (binomialLogPmf n theta x)
let binomialSample = lam n:Int. lam theta:Float.
  externalBinomialSample n theta

-- Categorical, with event probabilities p, 1-based (as in Stan)
external externalCategoricalLogPmf : Int -> [Float] -> Float
external externalCategoricalSample ! : [Float] -> Int
let categoricalLogPmf : [Float] -> Int -> Float = lam p. lam x.
  externalCategoricalLogPmf x p
let categoricalPmf : [Float] -> Int -> Float = lam p. lam x.
  exp (categoricalLogPmf p x)
-- Does not check that p is a simplex, which makes it O(1) rather than
-- O(length p); only for callers that already know p is valid.
let unsafeCategoricalLogPmf : [Float] -> Int -> Float = lam p. lam x.
  if or (lti x 1) (gti x (length p)) then negf inf
  else log (get p (subi x 1))
let categoricalSample : [Float] -> Int = lam p.
  externalCategoricalSample p

-- Chi-square, with degrees of freedom nu (as in Stan)
external externalChiSquareLogPdf : Float -> Float -> Float
external externalChiSquareCdf : Float -> Float -> Float
external externalChiSquareSample ! : Float -> Float
let chiSquareLogPdf : Float -> Float -> Float = lam nu. lam x.
  -- for continuity purposes
  if (and (eqf x 0.) (eqf nu 2.)) then
      log 0.5
  else
    if (eqf x inf) then
      negf inf
    else
      externalChiSquareLogPdf x nu
let chiSquarePdf : Float -> Float -> Float = lam nu. lam x.
  exp (chiSquareLogPdf nu x)
let chiSquareCdf : Float -> Float -> Float = lam nu. lam x.
  externalChiSquareCdf x nu
let chiSquareSample : Float -> Float = lam nu.
  externalChiSquareSample nu

-- Dirichlet, with concentration parameters alpha
external externalDirichletLogPdf : [Float] -> [Float] -> Float
external externalDirichletSample ! : [Float] -> [Float]
let dirichletLogPdf : [Float] -> [Float] -> Float = lam alpha. lam theta.
  externalDirichletLogPdf theta alpha
let dirichletPdf : [Float] -> [Float] -> Float = lam alpha. lam theta.
  exp (dirichletLogPdf alpha theta)
let dirichletSample : [Float] -> [Float] = lam alpha.
  externalDirichletSample alpha

-- Discrete range, uniform over the integers lower, ..., upper (inclusive, as in Stan)
external externalDiscreteRangeLogPmf : Int -> Int -> Int -> Float
external externalDiscreteRangeSample ! : Int -> Int -> Int
let discreteRangeLogPmf : Int -> Int -> Int -> Float = lam lower. lam upper. lam x.
  externalDiscreteRangeLogPmf x lower upper
let discreteRangePmf : Int -> Int -> Int -> Float = lam lower. lam upper. lam x.
  exp (discreteRangeLogPmf lower upper x)
let discreteRangeSample : Int -> Int -> Int = lam lower. lam upper.
  externalDiscreteRangeSample lower upper

-- Exponential, with rate beta (as in Stan, mean 1 / beta)
external externalExponentialLogPdf : Float -> Float -> Float
external externalExponentialSample ! : Float -> Float
let exponentialLogPdf : Float -> Float -> Float = lam beta. lam x.
  externalExponentialLogPdf x beta
let exponentialPdf : Float -> Float -> Float = lam beta. lam x.
  exp (exponentialLogPdf beta x)
let exponentialSample : Float -> Float = lam beta.
  externalExponentialSample beta

-- Gamma, with shape alpha and rate beta (as in Stan)
external externalGammaLogPdf : Float -> Float -> Float -> Float
external externalGammaCdf : Float -> Float -> Float -> Float
external externalGammaSample ! : Float -> Float -> Float
let gammaLogPdf : Float -> Float -> Float -> Float = lam alpha. lam beta. lam x.
  -- for continuity purposes
  if eqf x 0. then
    if ltf alpha 1. then
      inf
    else
      if eqf alpha 1. then
        log beta
      else
        negf inf
  else
    externalGammaLogPdf x alpha beta
let gammaPdf : Float -> Float -> Float -> Float = lam alpha. lam beta. lam x.
  exp (gammaLogPdf alpha beta x)
let gammaCdf : Float -> Float -> Float -> Float = lam alpha. lam beta. lam x.
  if ltf x 0. then 0.
  else externalGammaCdf x alpha beta
let gammaSample = lam alpha:Float. lam beta:Float.
  externalGammaSample alpha beta

-- Multinomial, with event probabilities ps and number of trials n
external externalMultinomialLogPmf : [Int] -> [Float] -> Float
external externalMultinomialSample ! : [Float] -> Int -> [Int]
let multinomialLogPmf : [Float] -> Int -> [Int] -> Float =
  lam ps. lam n. lam x.
  -- NOTE(vipa, 2026-12-09): Stan infers `n` from `ps`, but we still
  -- want to check that the given `n` is valid and fits the data, so
  -- we do that here.
  if lti n 0 then error "multinomialLogPmf: number of trials must be non-negative" else
  let lp = externalMultinomialLogPmf x ps in
  if eqi n (foldl addi 0 x) then lp else negf inf
let multinomialPmf : [Float] -> Int -> [Int] -> Float =
  lam ps. lam n. lam x. exp (multinomialLogPmf ps n x)
let multinomialSample : [Float] -> Int -> [Int] =
  lam ps. lam n. externalMultinomialSample ps n

-- Negative binomial, with shape alpha and inverse scale beta (as in Stan, mean alpha / beta)
external externalNegBinomialLogPmf : Int -> Float -> Float -> Float
external externalNegBinomialSample ! : Float -> Float -> Int
let negBinomialLogPmf : Float -> Float -> Int -> Float = lam alpha. lam beta. lam x.
  externalNegBinomialLogPmf x alpha beta
let negBinomialPmf : Float -> Float -> Int -> Float = lam alpha. lam beta. lam x.
  exp (negBinomialLogPmf alpha beta x)
let negBinomialSample : Float -> Float -> Int = lam alpha. lam beta.
  externalNegBinomialSample alpha beta

-- Normal
external externalNormalLogPdf : Float -> Float -> Float -> Float
external externalNormalSample ! : Float -> Float -> Float
let normalPdf = lam mu:Float. lam sigma:Float. lam x:Float.
  exp (externalNormalLogPdf x mu sigma)
let normalLogPdf = lam mu:Float. lam sigma:Float. lam x:Float.
  externalNormalLogPdf x mu sigma
let normalSample = lam mu:Float. lam sigma:Float.
  externalNormalSample mu sigma

-- Pareto type 2 (Lomax when mu = 0), with location mu, scale lambda and
-- shape alpha (as in Stan), density alpha / lambda * (1 + (x - mu) / lambda)^(-(alpha + 1))
external externalParetoType2LogPdf : Float -> Float -> Float -> Float -> Float
external externalParetoType2Sample ! : Float -> Float -> Float -> Float
let paretoType2LogPdf : Float -> Float -> Float -> Float -> Float = lam mu. lam lambda. lam alpha. lam x.
  externalParetoType2LogPdf x mu lambda alpha
let paretoType2Pdf : Float -> Float -> Float -> Float -> Float = lam mu. lam lambda. lam alpha. lam x.
  exp (paretoType2LogPdf mu lambda alpha x)
let paretoType2Sample : Float -> Float -> Float -> Float = lam mu. lam lambda. lam alpha.
  externalParetoType2Sample mu lambda alpha

-- Poisson, with rate lambda (as in Stan, mean lambda)
external externalPoissonLogPmf : Int -> Float -> Float
external externalPoissonSample ! : Float -> Int
let poissonLogPmf : Float -> Int -> Float = lam lambda. lam x.
  externalPoissonLogPmf x lambda
let poissonPmf : Float -> Int -> Float = lam lambda. lam x.
  exp (poissonLogPmf lambda x)
let poissonSample : Float -> Int = lam lambda.
  externalPoissonSample lambda

-- Uniform, with lower bound alpha and upper bound beta (as in Stan)
external externalUniformLogPdf : Float -> Float -> Float -> Float
external externalUniformSample ! : Float -> Float -> Float
let uniformLogPdf : Float -> Float -> Float -> Float = lam alpha. lam beta. lam x.
  externalUniformLogPdf x alpha beta
let uniformPdf : Float -> Float -> Float -> Float = lam alpha. lam beta. lam x.
  exp (uniformLogPdf alpha beta x)
let uniformSample : Float -> Float -> Float = lam alpha. lam beta.
  externalUniformSample alpha beta

-- Internal definition

-- Geometric, the number of failures before the first success with success
-- probability p
let geometricSample : Float -> Int = lam p.
  negBinomialSample 1. (divf p (subf 1. p))
let geometricLogPmf : Float -> Int -> Float = lam p. lam x.
  if or (ltf p 0.) (gtf p 1.) then
    error "ERROR(mi-stats): geometricLogPmf: p is out of bound, but must be [0,1]"
  else
    if (lti x 0) then
      negf inf
    else
      addf (mulf (int2float x) (log (subf 1. p))) (log p)
let geometricPmf : Float -> Int -> Float = lam p. lam x.
  exp (geometricLogPmf p x)

-- Tree inference categorical: a categorical over the pairs in pairSets
let indexOfUnion = lam pairSets. lam u.
  recursive let helper = lam i.
    if eqi i (length pairSets) then negi 1
    else let v = get pairSets i in
      if eqSeq eqi v u then i else helper (addi i 1)
  in helper 0

let treeInferenceCategoricalPmf = lam p. lam pairSets. lam x.
  let idx = indexOfUnion pairSets x in
  if lti idx 0 then 0.0 else get p idx

let treeInferenceCategoricalLogPmf = lam p. lam pairSets. lam x. log (treeInferenceCategoricalPmf p pairSets x)
let treeInferenceCategoricalSample = lam p. lam pairSets.
  get pairSets (subi (categoricalSample p) 1)

-- Lomax is a Pareto type 2 with mu = 0
let lomaxLogPdf : Float -> Float -> Float -> Float = lam lambda. lam alpha. lam x.
  paretoType2LogPdf 0. lambda alpha x
let lomaxPdf : Float -> Float -> Float -> Float = lam lambda. lam alpha. lam x.
  exp (lomaxLogPdf lambda alpha x)
let lomaxSample : Float -> Float -> Float = lam lambda. lam alpha.
  paretoType2Sample 0. lambda alpha

-- Reciprocal (log-uniform) on [a, b]
let reciprocalSample : Float -> Float -> Float = lam a. lam b.
  exp (uniformSample (log a) (log b))
let reciprocalLogPdf : Float -> Float -> Float -> Float = lam a. lam b. lam x.
  if and (gtf a 0.) (gtf b a) then
    if geqf x a then
      if leqf x b then negf (log (mulf (log (divf b a)) x))
      else negf inf
    else negf inf
  else
    error "ERROR(mi-stats): reciprocalLogPdf: paramters are defined as 0 < a < b"
let reciprocalPdf : Float -> Float -> Float -> Float = lam a. lam b. lam x.
  exp (reciprocalLogPdf a b x)

-- Seed
external externalMiStatsSetSeed ! : Int -> ()
-- Sets the seed used by the sampling functions in this file. Note
-- that this is independent of the seed set by the `randSetSeed`
-- intrinsic.
let miStatsSetSeed : Int -> () = lam seed.
  externalMiStatsSetSeed seed

mexpr

-- Functions for testing floats. Should perhaps be in another library.
let maxf = lam r. lam l. if gtf r l then r else l in
let absf = lam f. maxf f (negf f) in
let eqfApprox = lam epsilon. lam r. lam l.
  if leqf (absf (subf r l)) epsilon then true else false in
let _eqf = eqfApprox 1e-11 in

-- Testing special functions
utest logGamma 3. with log 2. using _eqf in
utest logGamma 0.5 with 0.572364942924700 using _eqf in
utest logGamma 10. with log 362880. using _eqf in
utest logCombination 4 2 with log 6. using _eqf in
utest logCombination 10 3 with log 120. using _eqf in
utest logCombination 5 0 with 0. using _eqf in

-- Testing Bernoulli
utest bernoulliPmf 0.3 false with 0.7 using _eqf in
utest bernoulliPmf 0.3 true with 0.3 using _eqf in
utest exp (bernoulliLogPmf 0.6 true) with 0.6 using _eqf in
utest exp (bernoulliLogPmf 0.6 false) with 0.4 using _eqf in
utest bernoulliPmf 0. false with 1. using _eqf in
utest bernoulliLogPmf 0. true with negf inf using eqf in
utest bernoulliPmf 1. true with 1. using _eqf in
utest bernoulliLogPmf 1. false with negf inf using eqf in
utest bernoulliSample 0. with false in
utest bernoulliSample 1. with true in
utest bernoulliSample 0.6 with false using lam. lam. true in

-- Testing Binomial (the values distinguish N and theta, and theta from 1 - theta)
utest binomialPmf 10 0.3 -1 with 0. using _eqf in

utest binomialPmf 10 0.3 4 with 0.200120949 using _eqf in
utest binomialPmf 10 0.7 4 with 0.036756909 using _eqf in
utest binomialPmf 5 0.5 2 with 0.3125 using _eqf in
utest exp (binomialLogPmf 20 0.5 10) with 0.176197052001953 using _eqf in
utest binomialPmf 1 0.3 1 with 0.3 using _eqf in

-- Testing Beta (the values distinguish alpha and beta)
utest betaPdf 2. 3. -0.1 with 0. using _eqf in
utest betaPdf 2. 3. 1.1 with 0. using _eqf in
utest betaPdf 2. 3. 0. with 0. using _eqf in
utest betaPdf 2. 3. 0. with 0. using _eqf in
utest betaPdf 2. 3. (negf inf) with 0. using _eqf in
utest betaPdf 2. 3. inf with 0. using _eqf in

utest betaLogPdf 1. 3. 0. with (log 3.) using _eqf in
utest betaLogPdf 2. 1. 1. with (log 2.) using _eqf in

utest betaPdf 2. 3. 0.2 with 1.536 using _eqf in
utest betaPdf 2. 3. 0.8 with 0.384 using _eqf in
utest exp (betaLogPdf 3. 5. 0.4) with 2.17728 using _eqf in
utest betaPdf 0.5 0.5 0.5 with 0.636619772368 using _eqf in
utest betaSample 2. 2. with 0. using lam a. lam b. and (geqf a 0.) (leqf a 1.) in

-- Testing Beta-binomial (the values distinguish N, alpha and beta)
utest betaBinomialPmf 1 2. 3. -1 with 0. using _eqf in

utest betaBinomialPmf 5 2. 3. 1 with 0.238095238095 using _eqf in
utest betaBinomialPmf 5 3. 2. 1 with 0.119047619048 using _eqf in
utest exp (betaBinomialLogPmf 4 2. 1. 0) with 0.066666666667 using _eqf in
utest betaBinomialPmf 4 1. 2. 0 with 0.333333333333 using _eqf in
utest exp (betaBinomialLogPmf 5 1. 1. 2) with 0.166666666667 using _eqf in
utest betaBinomialSample 3 2. 3. with 0 using lam a. lam b. and (geqi a 0) (leqi a 3) in

-- Testing Categorical (1-based)
utest categoricalLogPmf [0.3, 0.2, 0.5] 3 with log 0.5 using _eqf in
utest categoricalPmf [0.1, 0.3, 0.6] 3 with 0.6 using _eqf in
utest categoricalPmf [0.1, 0.3, 0.6] 2 with 0.3 using _eqf in
utest categoricalPmf [0.1, 0.3, 0.6] 0 with 0. using _eqf in
utest categoricalPmf [0.1, 0.3, 0.6] 4 with 0. using _eqf in
utest categoricalLogPmf [0.1, 0.3, 0.6] 0 with negf inf using eqf in
utest unsafeCategoricalLogPmf [0.3, 0.2, 0.5] 3 with log 0.5 using _eqf in
utest unsafeCategoricalLogPmf [0.3, 0.2, 0.5] 0 with negf inf using eqf in
utest unsafeCategoricalLogPmf [0.3, 0.2, 0.5] 4 with negf inf using eqf in
-- no simplex check
utest unsafeCategoricalLogPmf [0.5, 0.6] 2 with log 0.6 using _eqf in
utest categoricalSample [0.1, 0.4, 0.2, 0.3] with 0 using lam a. lam. and (geqi a 1) (leqi a 4) in
utest categoricalSample [0., 1., 0.] with 2 in

-- Testing Chi-square (the values distinguish nu from other degrees of freedom)
utest chiSquarePdf 2. -1. with 0. using _eqf in
utest chiSquarePdf 2. 0. with 0.5 using _eqf in
utest chiSquarePdf 2. (negf inf) with 0. using _eqf in
utest chiSquarePdf 2. inf with 0. using _eqf in

utest chiSquareCdf 3. -1. with 0. using _eqf in
utest chiSquareCdf 2. 0. with 0. using _eqf in
utest chiSquareCdf 2. (negf inf) with 0. using _eqf in
utest chiSquareCdf 2. inf with 1. using _eqf in

utest chiSquarePdf 2. 1. with 0.303265329856 using _eqf in
utest chiSquarePdf 4. 1. with 0.151632664928 using _eqf in
utest chiSquarePdf 6. 2. with 0.091969860293 using _eqf in
utest exp (chiSquareLogPdf 4. 2.) with 0.183939720586 using _eqf in
utest chiSquareCdf 2. 1. with 0.393469340287 using _eqf in
utest chiSquareCdf 4. 2. with 0.264241117657 using _eqf in
utest chiSquareSample 2. with 0. using lam a. lam b. geqf a 0. in

-- Testing Dirichlet
utest dirichletLogPdf [1.5, 1.5, 1.5] [0.5, 0.25, 0.25] with 1.08321533235 using _eqf in
utest dirichletPdf [1.0, 1.0, 2.0] [0.01, 0.01, 0.98] with 5.88 using _eqf in
utest dirichletPdf [1.0, 2.0] [0.0, 1.0] with 2. using _eqf in
utest dirichletPdf [1.0, 1.0, 1.0] [0.0, 0.5, 0.5] with 2. using _eqf in
utest dirichletPdf [2.0, 2.0] [0.0, 1.0] with 0. using _eqf in
utest dirichletPdf [1.5, 1.5] [0.5, 0.6] with 0. using _eqf in
utest dirichletPdf [1.5, 1.5] [0.5, 0.25, 0.25] with 0. using _eqf in
utest dirichletPdf [1.5, 1.5] [1.5, negf 0.5] with 0. using _eqf in
utest dirichletSample [5.0, 5.0, 5.0] with [0.] using
  lam l. lam. and (eqi (length l) 3) (_eqf (foldl addf 0. l) 1.0) in
utest dirichletSample [0.1, 0.2] with [0.] using
  lam l. lam. and (forAll (lam x. and (geqf x 0.) (leqf x 1.)) l) (_eqf (foldl addf 0. l) 1.0) in

-- Testing Discrete range (the values distinguish lower and upper, with both bounds inclusive)
utest discreteRangePmf 3 7 8 with 0. using _eqf in
utest discreteRangePmf 3 7 2 with 0. using _eqf in

utest discreteRangePmf 3 7 7 with 0.2 using _eqf in
utest discreteRangePmf 3 7 3 with 0.2 using _eqf in
utest exp (discreteRangeLogPmf 1 6 4) with 0.166666666667 using _eqf in
utest discreteRangeLogPmf 2 10 2 with -2.197224577336 using _eqf in
utest discreteRangePmf 0 2 1 with 0.333333333333 using _eqf in
utest discreteRangeSample 1 6 with 0 using lam a. lam b. and (geqi a 1) (leqi a 6) in

-- Testing Exponential (the values distinguish beta from 1 / beta)
utest exponentialPdf 2. -1. with 0. using _eqf in
utest exponentialPdf 2. (negf inf) with 0. using _eqf in
utest exponentialPdf 2. inf with 0. using _eqf in

utest exponentialPdf 2. 1. with 0.270670566473 using _eqf in
utest exponentialPdf 0.5 1. with 0.303265329856 using _eqf in
utest exponentialPdf 1. 2. with 0.135335283237 using _eqf in
utest exponentialLogPdf 3. 0. with 1.098612288668 using _eqf in
utest exponentialPdf 4. 0.25 with 1.471517764686 using _eqf in
utest exponentialSample 1. with 0. using lam a. lam b. geqf a 0. in

-- Testing Gamma (the values distinguish shape and rate from shape and scale)
utest gammaPdf 2. 3. -1. with 0. using _eqf in
utest gammaPdf 2. 3. (negf inf) with 0. using _eqf in
utest gammaPdf 2. 3. inf with 0. using _eqf in

utest gammaPdf 0.1 3. 0. with inf using eqf in
utest gammaPdf 1. 3. 0. with 3. using _eqf in
utest gammaPdf 1.1 3. 0. with 0. using _eqf in

utest gammaCdf 0.1 3. 0. with 0. using _eqf in
utest gammaCdf 1. 3. 0. with 0. using _eqf in
utest gammaCdf 1.1 3. 0. with 0. using _eqf in

utest gammaPdf 2. 3. 1. with 0.448083615311 using _eqf in
utest gammaLogPdf 3. 2. 0.5 with -1. using _eqf in
utest gammaCdf 2. 3. 1. with 0.800851726529 using _eqf in
utest gammaCdf 1. 2. 0.5 with 0.632120558829 using _eqf in
utest gammaSample 1. 1000000. with 0. using lam a. lam b. and (geqf a 0.) (ltf a 0.01) in

-- Testing Multinomial
utest multinomialPmf [0.1, 0.3, 0.6] 0 [-1,1,0] with 0. using _eqf in
utest multinomialPmf [0.1, 0.3, 0.6] 2 [0,1,0] with 0. using _eqf in
utest multinomialPmf [0.1, 0.3, 0.6] 1 [0,1] with 0. using _eqf in
utest multinomialPmf [0.1, 0.3, 0.6] 1 [0,1,0,0] with 0. using _eqf in

utest multinomialLogPmf [0.1, 0.3, 0.6] 1 [0,1,0] with log 0.3 using _eqf in
utest multinomialPmf [0.1, 0.3, 0.6] 1 [0,0,1] with 0.6 using _eqf in
utest multinomialPmf [0.1, 0.3, 0.6] 5 [0,2,3] with 0.1944 using _eqf in
utest multinomialSample [0.2, 0.8] 3 with [] using
    lam l. lam r. match l with [v1,v2] then eqi (addi v1 v2) 3 else false in

-- Testing Negative binomial (the values distinguish alpha and beta, and beta from 1 / beta)
utest negBinomialPmf 2. 3. -1 with 0. using _eqf in

utest negBinomialPmf 2. 3. 1 with 0.281250000000 using _eqf in
utest negBinomialPmf 3. 2. 1 with 0.296296296296 using _eqf in
utest negBinomialPmf 2. (divf 1. 3.) 1 with 0.09375 using _eqf in
utest negBinomialPmf 0.5 3. 1 with 0.108253175473 using _eqf in
utest negBinomialPmf 3. 3. 2 with 0.158203125 using _eqf in
utest negBinomialLogPmf 2. 3. 0 with -0.575364144904 using _eqf in
utest negBinomialSample 2. 3. with 0 using lam a. lam b. geqi a 0 in

-- Testing Normal (the values distinguish mu and sigma, and sigma from the variance)
utest normalPdf 0. 0.4472 (negf inf) with 0. using _eqf in
utest normalPdf 0. 0.4472 inf with 0. using _eqf in

utest normalPdf 0. 0.4472 0. with 0.8920891779996 using _eqf in
utest exp (normalLogPdf 2. 1. 2.) with 0.3989422804 using _eqf in
utest exp (normalLogPdf 1. 2. 3.) with 0.12098536226 using _eqf in
utest normalPdf 2. 3. 1. with 0.125794409231 using _eqf in
utest normalSample 0. 0.2 with 0. using lam a. lam b. or (leqf a b) (geqf a b) in

-- Testing Pareto type 2 (the values distinguish mu, lambda and alpha)
utest paretoType2Pdf 1. 2. 3. 0. with 0. using _eqf in
utest paretoType2Pdf 1. 2. 3. (negf inf) with 0. using _eqf in
utest paretoType2Pdf 1. 2. 3. inf with 0. using _eqf in

utest paretoType2Pdf 1. 2. 3. 3. with 0.09375 using _eqf in
utest paretoType2LogPdf 1. 2. 3. 3. with -2.367123614132 using _eqf in
utest paretoType2Pdf 0. 2. 3. 1. with 0.296296296296 using _eqf in
utest paretoType2Pdf 0. 0.5 2. 1. with 0.148148148148 using _eqf in
utest paretoType2LogPdf -1. 1. 1. 0. with -1.386294361120 using _eqf in
utest paretoType2Sample 1. 2. 3. with 1. using lam a. lam b. geqf a b in

-- Testing Poisson (the values distinguish lambda from 1 / lambda)
utest poissonPmf 0. 1 with 0. using _eqf in
utest poissonPmf 1. -1 with 0. using _eqf in

utest poissonPmf 3. 2 with 0.224041807655 using _eqf in
utest poissonPmf 0.5 3 with 0.012636055411 using _eqf in
utest poissonPmf 0.5 5 with 0.000157950693 using _eqf in
utest poissonPmf 2. 1 with 0.270670566473 using _eqf in
utest poissonPmf 0.5 2 with 0.075816332464 using _eqf in
utest poissonPmf 2.5 4 with 0.133601885781 using _eqf in
utest poissonPmf 0.4 4 with 0.000715008049 using _eqf in
utest poissonLogPmf 4. 10 with -5.241468961877 using _eqf in
utest poissonSample 2. with 0 using lam a. lam b. geqi a 0 in

-- Testing Uniform (the values distinguish alpha and beta, and beta - alpha from 1 / (beta - alpha))
utest uniformPdf 2. 3. 0. with 0. using _eqf in
utest uniformPdf 2. 3. 4. with 0. using _eqf in
utest uniformPdf 2. 3. (negf inf) with 0. using _eqf in
utest uniformPdf 2. 3. inf with 0. using _eqf in

utest uniformPdf 2. 5. 3. with 0.333333333333 using _eqf in
utest uniformPdf 0.5 4. 1. with 0.285714285714 using _eqf in
utest uniformLogPdf 0. 4. 1. with -1.386294361120 using _eqf in
utest uniformLogPdf 2. 5. 1. with negf inf using eqf in
utest uniformSample 2. 5. with 0. using lam a. lam b. and (geqf a 2.) (leqf a 5.) in

-- Testing Lomax (the values distinguish lambda and alpha)
utest lomaxPdf 1. 2. -1. with 0. using _eqf in
utest lomaxPdf 1. 2. (negf inf) with 0. using _eqf in
utest lomaxPdf 1. 2. inf with 0. using _eqf in

utest lomaxPdf 2. 3. 3. with 0.0384 using _eqf in
utest lomaxLogPdf 2. 3. 3. with -3.25969781939 using _eqf in
utest lomaxPdf 2. 3. 1. with 0.296296296296 using _eqf in
utest lomaxPdf 0.5 2. 1. with 0.148148148148 using _eqf in
utest lomaxLogPdf 1. 1. 0.1 with -0.190620359609 using _eqf in
utest lomaxSample 2. 3. with 0.1 using lam a. lam b. geqf a b in

-- Testing Geometric
utest geometricPmf 0.3 -1 with 0. using _eqf in
utest geometricPmf 0.3 0 with 0.3 using _eqf in
utest exp (geometricLogPmf 0.3 1) with 0.21 using _eqf in
utest geometricPmf 0.3 2 with 0.147 using _eqf in
utest exp (geometricLogPmf 0.3 3) with 0.1029 using _eqf in
utest geometricSample 0.3 with 0 using geqi in

-- Testing Reciprocal
utest reciprocalLogPdf 1. 2. 1.5 with -0.038952187526 using _eqf in
utest reciprocalLogPdf 1. 2. 2.5 with negf inf using leqf in
utest exp (reciprocalLogPdf 4. 6. 5.) with 0.493260692475 using _eqf in
utest reciprocalPdf 4. 6. 5. with 0.493260692475 using _eqf in
utest reciprocalSample 0.5 0.7 with 0.5 using lam a. lam. and (geqf a 0.5) (leqf a 0.7) in

-- Testing treeInferenceCategorical
let pairSetsTest = [[0,1],[1,2],[2,3]] in
let pTest = [0.2, 0.5, 0.3] in
utest indexOfUnion pairSetsTest [0,1] with 0 using eqi in
utest indexOfUnion pairSetsTest [1,2] with 1 using eqi in
utest indexOfUnion pairSetsTest [2,3] with 2 using eqi in
utest indexOfUnion pairSetsTest [9,9] with negi 1 using eqi in
utest treeInferenceCategoricalPmf pTest pairSetsTest [2,3] with 0.3 using _eqf in
utest treeInferenceCategoricalPmf pTest pairSetsTest [9,9] with 0.0 using _eqf in
utest treeInferenceCategoricalLogPmf pTest pairSetsTest [0,1] with log 0.2 using _eqf in
utest treeInferenceCategoricalLogPmf pTest pairSetsTest [9,9] with negf inf using eqf in
utest let s = treeInferenceCategoricalSample pTest pairSetsTest in
  any (lam x. eqSeq eqi x s) pairSetsTest
with true in
utest treeInferenceCategoricalSample [0., 0., 1.] pairSetsTest with [2,3] in

-- Testing seed
utest miStatsSetSeed 0; normalSample 0. 1.; normalSample 0. 1.
with  miStatsSetSeed 0; normalSample 0. 1.; normalSample 0. 1. in
utest miStatsSetSeed 0; bernoulliSample 0.5; normalSample 0. 1.
with  miStatsSetSeed 0; bernoulliSample 0.5; normalSample 0. 1. in

-- We only provide one sampler that is not based on Stan's samplers,
-- namely gamma, which is indirectly used in several other
-- distributions. See `cpp/distributions/mi_rng.hpp` for more details on why and how
-- this is done. Here we test that we actually use our implementation
-- rather than that of Stan by checking an exact sample return with a
-- known seed. Boost would give `1.2164267802570086`.
utest miStatsSetSeed 0; gammaSample 2. 1. with 1.2796479554387827 using _eqf in
-- We know beta is implemented via two draws from gamma and a simple
-- formula, the code below compares that knowledge with the actual
-- return from beta, thus checking that it is indeed using the same
-- gamma sampler.
utest miStatsSetSeed 0; betaSample 2. 3.
with (miStatsSetSeed 0;
      let a = gammaSample 2. 1. in
      let b = gammaSample 3. 1. in
      divf a (addf a b))
using _eqf in

()
