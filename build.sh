# abort on any error or undefined variable
set -eux

apk add --no-cache gcc g++ make gmp-dev mpfr-dev mpc1-dev

wget https://ftp.gnu.org/gnu/binutils/binutils-${BINUTILS_VER}.tar.xz -O binutils.tar.xz

# wget gcc while starting to compile binutils, so binutils doesn't have to wait
wget https://ftp.gnu.org/gnu/gcc/gcc-${GCC_VER}/gcc-${GCC_VER}.tar.xz -O gcc.tar.xz &

tar -xf binutils.tar.xz && rm binutils.tar.xz
mv binutils-$BINUTILS_VER binutils && cd binutils
sed -i "/ac_cpp=/s/\$CPPFLAGS/\$CPPFLAGS -Os -pipe/" libiberty/configure
mkdir binutils-build && cd binutils-build
../configure \
	--prefix=$SYSROOT --infodir=/usr/share/info/$TARGET --bindir=/usr/bin \
	--target=$TARGET --build=$CHOST --host=$CHOST \
	--disable-werror \
	--disable-nls \
	--with-gcc --with-gnu-as --with-gnu-ld \
	--enable-gold \
	--without-included-gettext \
	--disable-win32-registry
make -j$(nproc)
make -j$(nproc) install-strip
cd ../..
rm -rf binutils

wait

tar -xf gcc.tar.xz && rm gcc.tar.xz
mv gcc-$GCC_VER gcc && cd gcc
sed -i "/ac_cpp=/s/\$CPPFLAGS/\$CPPFLAGS -Os -pipe/" libiberty/configure gcc/configure
mkdir gcc-build && cd gcc-build
../configure \
	--prefix=/usr --libexecdir=/usr/lib \
	--target="$TARGET" \
	--with-newlib \
	--enable-fixed-point \
	--with-gnu-as --with-gnu-ld --with-as="/usr/bin/$TARGET-as"\
	--disable-nls \
	--disable-gcov \
	--disable-decimal-float \
	--disable-threads \
	--disable-libatomic \
	--disable-libgomp \
	--disable-libquadmath \
	--disable-libssp \
	--disable-libvtv \
	--disable-hosted-libstdcxx \
	--enable-languages=c,c++ \
	--disable-multilib --disable-libgcj \
	--enable-lto --disable-werror \
	--without-headers --disable-shared \
	--enable-initfini-array
make -j$(nproc)
make -j$(nproc) install-strip
cd ../..
rm -rf gcc

apk del --no-cache gmp-dev mpfr-dev mpc1-dev
