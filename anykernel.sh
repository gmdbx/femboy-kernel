properties() { '
kernel.string=Redmi Note 8T | LineageOS 24.0 | SukiSU Ultra
do.devicecheck=1
do.modules=0
do.cleanup=1
device.name1=willow
device.name2=ginkgo
supported.versions=17
supported.patchlevels=
supported.vendorpatchlevels=
'; }
BLOCK=boot
IS_SLOT_DEVICE=0
RAMDISK_COMPRESSION=auto
PATCH_VBMETA_FLAG=0
. tools/ak3-core.sh
split_boot
flash_boot
