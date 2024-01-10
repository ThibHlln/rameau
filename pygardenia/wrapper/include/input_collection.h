#include "input.h"
#include "files.h"
#include "input_format.h"
#include "error_type.h"

class CInputCollection {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CInputCollection(bool alloc);
        ~CInputCollection();
        void setRainfall(CInput &v);
        CInput getRainfall();
        void setPET(CInput &v);
        CInput getPET();
        void setSnow(CInput &v);
        CInput getSnow();
        void setTemperature(CInput &v);
        CInput getTemperature();
        void setRiverobs(CInput &v);
        CInput getRiverobs();
        void setGroundwaterobs(CInput &v);
        CInput getGroundwaterobs();
        void setRiverpumping(CInput &v);
        CInput getRiverpumping();
        void setGroundwaterpumping(CInput &v);
        CInput getGroundwaterpumping();
        void setInputFormat(CInputFormat &v);
        CInputFormat getInputFormat();
        void setFiles(CFiles &v);
        CFiles getFiles();
        CErrorType read_data_from_files();
};