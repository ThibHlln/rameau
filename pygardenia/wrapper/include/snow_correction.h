#include <nanobind/nanobind.h>
#include "parameter.h"

namespace nb = nanobind;

class CSnowCorrection {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CSnowCorrection(bool alloc);
        ~CSnowCorrection();
        void setTemperature(CParameter &v);
        CParameter getTemperature();
        void setPet(CParameter &v);
        CParameter getPet();
        void setRainfall(CParameter &v);
        CParameter getRainfall();
};