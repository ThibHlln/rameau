#ifndef OPTIMIZATIONSETTINGS
#define OPTIMIZATIONSETTINGS
#include <nanobind/stl/vector.h>
#include <nanobind/stl/string.h>
#include <datetime_f.h>

using IntVector = std::vector<int>;

class COptimizationSettings {
    private:
        bool _alloc;

    public:
        void *_ptr;
        COptimizationSettings(bool alloc);
        ~COptimizationSettings();
        void setMaxit(int &v);
        int getMaxit();
        void setVerbose(bool &v);
        bool getVerbose();
        void setStartingDate(datetime &v);
        datetime getStartingDate();
        void setEndingDate(datetime &v);
        datetime getEndingDate();
        void setMethod(std::string &s);
        std::string getMethod();
        void setTransformation(std::string &s);
        std::string getTransformation();
        void setObjectiveFunction(std::string &s);
        std::string getObjectiveFunction();
        void setSelectedWatersheds(IntVector &v);
        IntVector getSelectedWatersheds();
};
#endif