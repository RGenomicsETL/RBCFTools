# RBCFTools Samtools vendor receipt

- Upstream: https://github.com/samtools/samtools
- Release: 1.25
- Archive: `samtools-1.25.tar.bz2`
- Archive URL: https://github.com/samtools/samtools/releases/download/1.25/samtools-1.25.tar.bz2
- SHA-256: `8bbd2b3cb447953149a74ab0b00e3ec4e88a789a27b8373a31fa6b5b2dee02b1`

RBCFTools omits the archive's `htslib-1.25/` copy and upstream test data.
The package configure script builds Samtools against the one canonical HTSlib
source tree at `src/bcftools-1.25/htslib-1.25/`, with
`--disable-configure-htslib` so HTSlib is configured and built only once.
