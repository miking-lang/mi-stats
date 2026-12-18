#ifndef MI_VECTOR_CONV_CPP
#define MI_VECTOR_CONV_CPP

#include <vector>

#include <caml/mlvalues.h>
#include <caml/alloc.h>
#include <caml/memory.h>
#include <caml/custom.h>
#include <caml/fail.h>

#if !defined(FLAT_FLOAT_ARRAY) || defined(ARCH_ALIGN_DOUBLE)
#error "mi-stats: arrayf_view assumes flat, 8-byte-aligned float arrays"
#endif

// A read-only view of an OCaml float array, without copying. The GC
// may move the array, so the view must not be used after anything
// that can allocate on the OCaml heap.
Eigen::Map<const Eigen::ArrayXd> arrayf_view(value arrayf) {
  return Eigen::Map<const Eigen::ArrayXd>(
    reinterpret_cast<const double *>(arrayf), Wosize_val(arrayf) / Double_wosize);
}

// The elements of an OCaml float array, without copying. The same
// caveat as for `arrayf_view` applies. An empty array is the shared
// atom, whose (empty) data must not be accessed.
inline double *arrayf_data(value arrayf) {
  return reinterpret_cast<double *>(arrayf);
}

std::vector<int> arrayi2vector(value arrayi) {
  std::vector<int> vec;
  vec.reserve(Wosize_val(arrayi));
  for(int i = 0; i < Wosize_val(arrayi); ++i) {
    vec.push_back(Int_val(Field(arrayi, i)));
  }
  return vec;
}

#endif
