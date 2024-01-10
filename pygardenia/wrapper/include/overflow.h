#ifndef OVERFLOW
#define OVERFLOW
#include <nanobind/stl/string.h>
#include "parameter.h"

class COverflow {
    private:
        bool _alloc;

    public:
        void *_ptr;
        COverflow(bool alloc);
        ~COverflow();
        void setThreshold(CParameter &v);
        CParameter getThreshold();
        void setHalflife(CParameter &v);
        CParameter getHalflife();
        void setLoss(std::string &s);
        std::string getLoss();
};
#endif