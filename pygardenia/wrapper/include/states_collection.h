#include <nanobind/stl/vector.h>
#include "states.h"
#include "error_type.h"
#include <nanobind/stl/string.h>

using StatesVector = std::vector<CStates *>;

class CStatesCollection {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CStatesCollection(bool alloc);
        ~CStatesCollection();
        void setStates(StatesVector &v);
        StatesVector getStates();
        CErrorType from_file(std::string &v);
};