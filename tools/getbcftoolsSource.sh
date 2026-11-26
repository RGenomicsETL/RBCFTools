#!/usr/bin/env bash
set -euo pipefail

# Recreate the bundled BCFtools, HTSlib and Samtools source trees from exact
# upstream release archives, the freeseek/score plugins at a pinned commit and
# the patches under tools/patches. Upstream test data is not kept.
BCFTOOLS_VERSION=1.25
BCFTOOLS_SHA256=f96e583d2315998645bb56756f1c8f230c489512db2655b0f623198ebc8a2d99
HTSLIB_VERSION=1.25
HTSLIB_SHA256=158c271e4e2986bb2dd11283b640edc10c56695b293df77a109ce99480303730
SAMTOOLS_VERSION=1.25
SAMTOOLS_SHA256=8bbd2b3cb447953149a74ab0b00e3ec4e88a789a27b8373a31fa6b5b2dee02b1
SCORE_COMMIT=a9ffa435913101439974fce7c4812235b61e6df5
SCORE_SHA256=7be50ad72c6cc1de3a53d79d4353d1d0fdb44e05241f9226f38a3383837167c3

THIS_DIR=$(cd -- "$(dirname -- "$0")" && pwd)
SRC_DIR="${THIS_DIR}/../src"
BCFTOOLS_DIR="${SRC_DIR}/bcftools-${BCFTOOLS_VERSION}"
HTSLIB_DIR="${BCFTOOLS_DIR}/htslib-${HTSLIB_VERSION}"
SAMTOOLS_DIR="${SRC_DIR}/samtools-${SAMTOOLS_VERSION}"

# fetch <url> <sha256> <file>: download into SRC_DIR and verify the checksum.
fetch() {
  curl --fail --location --retry 3 --output "$3" "$1"
  printf '%s  %s\n' "$2" "$3" | sha256sum -c -
}

cd "${SRC_DIR}"
rm -rf "${BCFTOOLS_DIR}" "${SAMTOOLS_DIR}"

echo "Downloading bcftools ${BCFTOOLS_VERSION}"
fetch "https://github.com/samtools/bcftools/releases/download/${BCFTOOLS_VERSION}/bcftools-${BCFTOOLS_VERSION}.tar.bz2" \
  "${BCFTOOLS_SHA256}" "bcftools-${BCFTOOLS_VERSION}.tar.bz2"
tar -xjf "bcftools-${BCFTOOLS_VERSION}.tar.bz2"
rm -f "bcftools-${BCFTOOLS_VERSION}.tar.bz2"
rm -rf "${BCFTOOLS_DIR}"/htslib-* "${BCFTOOLS_DIR}/test"
patch -d "${BCFTOOLS_DIR}" -p1 < "${THIS_DIR}/patches/bcftools-${BCFTOOLS_VERSION}/libbcftools-shared.patch"

echo "Downloading freeseek/score ${SCORE_COMMIT}"
fetch "https://github.com/freeseek/score/archive/${SCORE_COMMIT}.tar.gz" \
  "${SCORE_SHA256}" "score-${SCORE_COMMIT}.tar.gz"
tar -xzf "score-${SCORE_COMMIT}.tar.gz" -C "${BCFTOOLS_DIR}/plugins" --strip-components=1
rm -f "score-${SCORE_COMMIT}.tar.gz"
patch -d "${BCFTOOLS_DIR}" -p1 < "${THIS_DIR}/patches/bcftools-${BCFTOOLS_VERSION}/optional-pgs-plugin.patch"

echo "Downloading htslib ${HTSLIB_VERSION}"
fetch "https://github.com/samtools/htslib/releases/download/${HTSLIB_VERSION}/htslib-${HTSLIB_VERSION}.tar.bz2" \
  "${HTSLIB_SHA256}" "htslib-${HTSLIB_VERSION}.tar.bz2"
mkdir -p "${HTSLIB_DIR}"
tar -xjf "htslib-${HTSLIB_VERSION}.tar.bz2" --strip-components=1 -C "${HTSLIB_DIR}"
rm -f "htslib-${HTSLIB_VERSION}.tar.bz2"
rm -rf "${HTSLIB_DIR}/test"
patch -d "${HTSLIB_DIR}" -p1 < "${THIS_DIR}/patches/htslib-${HTSLIB_VERSION}/isal-bgzf.patch"

echo "Downloading samtools ${SAMTOOLS_VERSION}"
fetch "https://github.com/samtools/samtools/releases/download/${SAMTOOLS_VERSION}/samtools-${SAMTOOLS_VERSION}.tar.bz2" \
  "${SAMTOOLS_SHA256}" "samtools-${SAMTOOLS_VERSION}.tar.bz2"
tar -xjf "samtools-${SAMTOOLS_VERSION}.tar.bz2"
rm -f "samtools-${SAMTOOLS_VERSION}.tar.bz2"
rm -rf "${SAMTOOLS_DIR}"/htslib-* "${SAMTOOLS_DIR}/test"
cat > "${SAMTOOLS_DIR}/RBCFTOOLS_VENDOR.md" <<EOF
# RBCFTools Samtools vendor receipt

- Upstream: https://github.com/samtools/samtools
- Release: ${SAMTOOLS_VERSION}
- Archive: \`samtools-${SAMTOOLS_VERSION}.tar.bz2\`
- Archive URL: https://github.com/samtools/samtools/releases/download/${SAMTOOLS_VERSION}/samtools-${SAMTOOLS_VERSION}.tar.bz2
- SHA-256: \`${SAMTOOLS_SHA256}\`

RBCFTools omits the archive's \`htslib-${HTSLIB_VERSION}/\` copy and upstream test data.
The package configure script builds Samtools against the one canonical HTSlib
source tree at \`src/bcftools-${BCFTOOLS_VERSION}/htslib-${HTSLIB_VERSION}/\`, with
\`--disable-configure-htslib\` so HTSlib is configured and built only once.
EOF
