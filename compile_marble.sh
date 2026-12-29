export ARCH=arm64
export SUBARCH=arm64
export PATH="$PWD../toolchains/clang/bin:$PATH"

rm -rf compile.log

make O=out marble_defconfig CC="clang" \
            CROSS_COMPILE=aarch64-linux-gnu- \
            CROSS_COMPILE_COMPAT=arm-linux-gnueabi- \
            LLVM=1 LLVM_IAS=1

if [[ $@ == *full* ]]; then
    make O=out -j$(nproc --all) CC="clang" \
            CROSS_COMPILE=aarch64-linux-gnu- \
            CROSS_COMPILE_COMPAT=arm-linux-gnueabi- \
            LLVM=1 LLVM_IAS=1 2>&1 | tee -a compile.log
fi

if [[ $@ == *ak3* ]]; then
    cp -af out/arch/arm64/boot/Image ../AnyKernel3
fi

# zip -r9 marble.zip META-INF tools anykernel.sh Image