#ifndef MI_RNG_HPP
#define MI_RNG_HPP

#include <boost/random/gamma_distribution.hpp>
#include <boost/random/mersenne_twister.hpp>

// This file primarily defines the rng-source used throughout the
// library, but it also gives an alternate implementation of the gamma
// sampler. This is done via adding a template specialization on
// `mi_rng`, and is done this way to minimize code changes in the
// vendored libraries while getting a faster implementation than
// Boost's default.

#include "./mi_standard_gamma.hpp"

// The rng-source used throughout mi-stats.
struct mi_rng : boost::mt19937_64 {
  using boost::mt19937_64::mt19937_64;
};

// This is a mildly hacky way to replace all uses of the gamma sampler
// with our (NumPy-derived) faster implementation. This means that all
// other distributions that build on gamma (e.g., beta, dirichlet, and
// chi-square) also get the improvement, not just the gamma
// distribution itself. It is placed here to ensure it is visible at
// all ponts where the gamma sampler is invoked. Finally, there are
// exact, seed-based tests in stats.mc that check that our
// implementation is used rather than that of Boost.
template <> template <>
inline double boost::random::gamma_distribution<double>::operator()(mi_rng &eng) {
  return mi_standard_gamma(eng, alpha()) * beta();
}

#endif
