#include <nanobind/nanobind.h>
#include "halflife_parameter.h"

namespace nb = nanobind;

class CHalflifeCorrection {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CHalflifeCorrection(bool alloc);
        ~CHalflifeCorrection();
        void setRiver(CHalflifeParameter &v);
        CHalflifeParameter getRiver();
        void setGroundwater(CHalflifeParameter &v);
        CHalflifeParameter getGroundwater();
};