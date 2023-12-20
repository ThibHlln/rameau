#include <nanobind/nanobind.h>
#include <nanobind/stl/string.h>

namespace nb = nanobind;


class CFiles {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CFiles(bool alloc);
        ~CFiles();
        void setRainfall(std::string &s);
        std::string getRainfall();
        void setPet(std::string &s);
        std::string getPet();
        void setTemperature(std::string &s);
        std::string getTemperature();
        void setSnow(std::string &s);
        std::string getSnow();
        void setRiverobs(std::string &s);
        std::string getRiverobs();
        void setRiverpumping(std::string &s);
        std::string getRiverpumping();
        void setGroundwaterobs(std::string &s);
        std::string getGroundwaterobs();
        void setGroundwaterpumping(std::string &s);
        std::string getGroundwaterpumping();
        void setTree(std::string &s);
        std::string getTree();
        void setStates(std::string &s);
        std::string getStates();
};