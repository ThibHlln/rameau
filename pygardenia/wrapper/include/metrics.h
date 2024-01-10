class CMetricsWatertable {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CMetricsWatertable(bool alloc);
        ~CMetricsWatertable();
        void setNSE(float &v);
        float getNSE();
};

class CMetricsRiverflow {
    private:
        bool _alloc;

    public:
        void *_ptr;
        CMetricsRiverflow(bool alloc);
        ~CMetricsRiverflow();
        float getNSE();
        float getKGE();
        float getKGE_2012();
        float getNSESqrt();
        float getKGESqrt();
        float getKGE_2012Sqrt();
        float getNSELog();
        float getKGELog();
        float getKGE_2012Log();
        float getRatio();
};