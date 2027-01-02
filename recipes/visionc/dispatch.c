/* x86-64 only: run the AVX2 build of visionc.c if the processor has AVX2, otherwise the plain build. */
int visionc_main_base(int argc, char **argv);
int visionc_main_avx2(int argc, char **argv);

int main(int argc, char **argv) {
    __builtin_cpu_init();
    return __builtin_cpu_supports("avx2") ? visionc_main_avx2(argc, argv) : visionc_main_base(argc, argv);
}
