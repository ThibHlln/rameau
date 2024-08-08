#ifndef CINPUTCOLLECTION
#define CINPUTCOLLECTION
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
        void setInput(CInput &v, int id);
        CInput getInput(int id);
        void setInputFormat(CInputFormat &v);
        CInputFormat getInputFormat();
        void setFiles(CFiles &v);
        CFiles getFiles();
        CErrorType read_data_from_files();
};
#endif