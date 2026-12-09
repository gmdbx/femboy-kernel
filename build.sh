#!/usr/bin/env bash
# Run in a clean build directory with bash /path/to/build.sh.
set -euo pipefail
project=$(cd "$(dirname "$0")" && pwd)
build=$PWD
fetch() {
  local name=$1 repository=$2 revision=$3
  git init -q "$name"
  git -C "$name" fetch -q --depth=1 "https://github.com/$repository.git" "$revision"
  git -C "$name" checkout -q --detach FETCH_HEAD
  test "$(git -C "$name" rev-parse HEAD)" = "$revision"
}
fetch kernel LineageOS/android_kernel_xiaomi_sm6125 e51dd574901c25905eb8a489ec3aead9e0819af8
fetch suki SukiSU-Ultra/SukiSU-Ultra f9aa2fec23c3f4a06a935f69dc04cb85b261e7f3
fetch clang kdrag0n/proton-clang 9fb011b183fe7e69b04b873ef6533b4b077e3c5e
fetch ak osm0sis/AnyKernel3 41f04bdb4ee30a44e429c2c1131d5e8bb32b15f1
git -C kernel apply "$project/willow.patch"
git -C suki apply "$project/sukisu.patch"
ln -s ../../suki/kernel kernel/drivers/kernelsu
export PATH="$build/clang/bin:$PATH"
cd kernel
kmake() {
  make -j"$(nproc)" O="$build/out" ARCH=arm64 LLVM=1 LLVM_IAS=1 \
    HOSTCC='gcc -B/usr/bin/' HOSTCXX='g++ -B/usr/bin/' CC=clang LD=ld.lld \
    CROSS_COMPILE=aarch64-linux-gnu- CROSS_COMPILE_ARM32=arm-linux-gnueabi- \
    CLANG_TRIPLE=aarch64-linux-gnu- CURL_BIN=true GITHUB_COMMITS=4691 \
    KSU_BUILD_REF=builtin "$@"
}
kmake vendor/trinket-perf_defconfig vendor/xiaomi-trinket.config vendor/ginkgo.config
scripts/config --file "$build/out/.config" -e KSU -d KSU_FEATURE_ADBROOT -d KSU_SUSFS -d KPM \
  -d DEBUG_INFO -e IR_MSM_GENI -e RMNET_PERF -e RMNET_SHS
kmake olddefconfig
for key in KSU MACH_XIAOMI_C3J NFC_NQ IR_MSM_GENI RMNET_PERF RMNET_SHS; do
  grep -qx "CONFIG_${key}=y" "$build/out/.config"
done
kmake Image.gz
cd "$build"
mkdir -p dist
cp out/arch/arm64/boot/Image.gz ak/Image.gz
gzip -t ak/Image.gz
grep -qw kernelsu_init out/System.map
cp "$project/anykernel.sh" ak/anykernel.sh
(cd ak && zip -qr9 "$build/dist/willow-lineage24-sukisu.zip" META-INF tools LICENSE anykernel.sh Image.gz)
cp "$project/willow-profile.sh" dist/
(cd dist && sha256sum willow-lineage24-sukisu.zip willow-profile.sh > SHA256SUMS)
