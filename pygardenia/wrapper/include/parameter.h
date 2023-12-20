#ifndef PARAMETER
#define PARAMETER
#include <nanobind/nanobind.h>

namespace nb = nanobind;

class CParameter {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CParameter(bool alloc);
        ~CParameter();
        void setValue(float v);
        float getValue();
        void setLower(float v);
        float getLower();
        void setUpper(float v);
        float getUpper();
        void setSameas(int v);
        float getSameas();
        void setOpti(bool v);
        bool getOpti();
};
#endif