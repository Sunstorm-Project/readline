PKG_CODE="SSTrdln"
VERSION="8.3"
URL="https://ftpmirror.gnu.org/gnu/readline/readline-8.3.tar.gz"
SHA256="fe5383204467828cd495ee8d1d3c037a7eba1389c22bc6a041f627976f9061cc"

build_readline() {
    banner "Building: readline ${VERSION}"
    local dest="${STAGING}/readline"
    rm -rf "$dest" "${WORK}/readline-${VERSION}"

    download "${URL}" "${SOURCES}/readline-${VERSION}.tar.gz"
    verify_sha256 "${SOURCES}/readline-${VERSION}.tar.gz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/readline-${VERSION}.tar.gz"

    # Fix: posixtime.h uses PARAMS macro before it is defined
    sed -i '1i#include "rlstdc.h"' "${WORK}/readline-${VERSION}/posixtime.h"

    # readline needs to know where ncurses is
    std_cross_build readline "${WORK}/readline-${VERSION}" "$dest" \
        --with-curses \
        --disable-install-examples \
        CFLAGS="${COMMON_CFLAGS} -include signal.h" \
        CPPFLAGS="${COMMON_CPPFLAGS} -I${SYSROOT}${PREFIX}/include/ncursesw" \
        LIBS="${COMMON_LIBS} -lncursesw"

    # Stage for downstream
    cp "${dest}${PREFIX}/lib"/libreadline.* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp "${dest}${PREFIX}/lib"/libhistory.* "${SYSROOT}${PREFIX}/lib/" 2>/dev/null || true
    cp -r "${dest}${PREFIX}/include"/readline "${SYSROOT}${PREFIX}/include/" 2>/dev/null || true

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/readline"
}
