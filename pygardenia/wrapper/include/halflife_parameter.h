#include <nanobind/nanobind.h>

namespace nb = nanobind;

class CHalflifeParameter {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CHalflifeParameter(bool alloc);
        ~CHalflifeParameter();
        void setHalflife(float v);
        float getHalflife();
};