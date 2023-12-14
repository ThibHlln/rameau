#include <nanobind/nanobind.h>
#include "parameter.h"

namespace nb = nanobind;

class CCorrection {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CCorrection(bool alloc);
        ~CCorrection();
        void setArea(CParameter &v);
        CParameter getArea();
        void setPet(CParameter &v);
        CParameter getPet();
        void setRainfall(CParameter &v);
        CParameter getRainfall();
};