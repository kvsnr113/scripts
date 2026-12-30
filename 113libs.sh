# Initial setup
setup() {
mkdir -p device/xiaomi
mkdir -p vendor/xiaomi
mkdir -p kernel/xiaomi

git clone https://github.com/LineageOS/android_hardware_xiaomi hardware/xiaomi --depth=1

git clone https://github.com/kvsnr113/android_kernel_xiaomi_marble kernel/xiaomi/marble --depth=1
cd kernel/xiaomi/marble
git submodule init
git submodule update
cd ../../..

git clone https://github.com/kvsnr113/android_kernel_xiaomi_marble-modules kernel/xiaomi/marble-modules --depth=1
git clone https://github.com/kvsnr113/android_kernel_xiaomi_marble-devicetrees kernel/xiaomi/marble-devicetrees --depth=1

git clone https://github.com/kvsnr113/android_device_xiaomi_marble device/xiaomi/marble --depth=1 
git clone https://github.com/kvsnr113/proprietary_vendor_xiaomi_marble vendor/xiaomi/marble --depth=1

git clone https://github.com/kvsnr113/android_device_xiaomi_miuicamera-marble device/xiaomi/miuicamera-marble --depth=1
git clone https://github.com/kvsnr113/proprietary_vendor_xiaomi_miuicamera-marble vendor/xiaomi/miuicamera-marble --depth=1
    
}

# Sign the build
signkey() {
    mkdir -p vendor/lineage-priv
    git clone https://github.com/kvsnr113/lineage-priv-template vendor/lineage-priv/keys --depth=1
    cd vendor/lineage-priv/keys
    ./keys.sh
    cd ../../..
}

checkkeys(){
    cd vendor/lineage-priv/keys
    ./check_keys.py ../../../out/target/product/marble
    cd ../../..
}

# Migrate from old repo structure to new one
migrate() {
    mkdir -p $2/device/xiaomi
    mkdir -p $2/vendor/xiaomi
    mkdir -p $2/kernel/xiaomi

    mv $1/kernel/xiaomi/marble $2/kernel/xiaomi/marble
    mv $1/kernel/xiaomi/marble-modules $2/kernel/xiaomi/marble-modules
    mv $1/kernel/xiaomi/marble-devicetrees $2/kernel/xiaomi/marble-devicetrees

    mv $1/device/xiaomi/marble $2/device/xiaomi/marble
    mv $1/vendor/xiaomi/marble $2/vendor/xiaomi/marble
}

build() {
    lunch marble
    brunch marble
    #. build/envsetup.sh
    #lunch lineage_"$1"-"$2"
    #mka bacon
}

outstat() {
    echo "Build artifacts: $OUT/target/product/$1"
    ls -lh $OUT/target/product/OBJ
    ls -lh $OUT/target/product/$1/*.zip
}

gen_kmod_list() {
    cd kernel/xiaomi/marble
    find out/ -name "*.ko" -exec basename {} \; | sort > built_modules.txt
    awk 'NR==FNR{a[$1];next} ($1 in a)' built_modules.txt modules.list.msm.waipio > modules.list.cleaned
    diff modules.list.msm.waipio modules.list.cleaned
    mv modules.list.cleaned modules.list.msm.waipio
    cd ../../..
}