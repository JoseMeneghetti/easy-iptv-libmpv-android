#!/bin/bash
set -euo pipefail

UPSTREAM=https://github.com/jarnedemeulemeester/libmpv-android.git
UPSTREAM_TAG=v1.0.0
UPSTREAM_COMMIT=fcf6745703dc1265bca88f12fee8fc355ddf251e
GAS_COMMIT=ac1836309c2e77023c228b7184485597286289d3
GAS_SHA256=7124d70cdecba7c5612f9a71fbf3f28514dd9c2ca3022f58ad793f88bb925fcf
GRADLE_WRAPPER_SHA256=55243ef57851f12b070ad14f7f5bb8302daceeebc5bce5ece5fa6edb23e1145c
GRADLE_DISTRIBUTION_SHA256=2ab2958f2a1e51120c326cad6f385153bb11ee93b3c216c5fccebfdfbb7ec6cb
GROUP_ID=io.github.josemeneghetti
VERSION=1.0.0-easy.2
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
    printf 'Uso: %s [pasta-de-trabalho]\n       %s --prepare-sources pasta-de-trabalho\n       %s --build-prepared pasta-libmpv-android\n' "$0" "$0" "$0" >&2
    exit 2
}

fail() {
    echo "$*" >&2
    exit 1
}

verify_revision() {
    local tree=$1 expected=$2
    [ "$(git -C "$tree" rev-parse HEAD)" = "$expected" ] ||
        fail "Revisão inesperada em $tree (esperada $expected)"
}

verify_sha256() {
    printf '%s  %s\n' "$1" "$2" | shasum -a 256 --check --status ||
        fail "SHA-256 inesperado em $2"
}

download_tree() {
    local name=$1 url=$2 digest=$3 archive
    archive="$WORK/downloads/${url##*/}"
    mkdir -p "$WORK/downloads"
    if [ ! -f "$archive" ]; then
        curl -fSL --retry 3 "$url" -o "$archive.part"
        mv "$archive.part" "$archive"
    fi
    verify_sha256 "$digest" "$archive"
    rm -rf "deps/$name"
    mkdir "deps/$name"
    tar -xzf "$archive" --strip-components=1 -C "deps/$name"
}

prepare_sources() {
    if [ ! -d "$SRC" ]; then
        git clone --depth 1 --branch "$UPSTREAM_TAG" "$UPSTREAM" "$SRC"
    fi
    verify_revision "$SRC" "$UPSTREAM_COMMIT"
    cd "$SRC"
    git checkout -- buildscripts libmpv gradle/wrapper/gradle-wrapper.properties

    # FFmpeg com LGPL v3 ou posterior e mpv sem as fontes exclusivas da GPL.
    sed -i '' 's/--enable-{gpl,version3}/--enable-version3/' buildscripts/scripts/ffmpeg.sh
    sed -i '' '/libpostproc.so/d' buildscripts/scripts/ffmpeg.sh
    grep -q -- '--enable-version3' buildscripts/scripts/ffmpeg.sh ||
        fail 'Flag --enable-version3 ausente'
    if grep -Eq -- '--enable-(gpl|nonfree)|enable-\{gpl' buildscripts/scripts/ffmpeg.sh; then
        fail 'Configuração inesperada de licença no FFmpeg'
    fi
    sed -i '' 's/-Dmanpage-build=disabled/-Dmanpage-build=disabled -Dgpl=false/' buildscripts/scripts/mpv.sh
    grep -q -- '-Dgpl=false' buildscripts/scripts/mpv.sh || fail 'Flag -Dgpl=false ausente'

    sed -i '' 's/JavaVersion.VERSION_21/JavaVersion.VERSION_17/g' libmpv/build.gradle.kts
    sed -i '' "s/groupId = \"dev.jdtech.mpv\"/groupId = \"$GROUP_ID\"/" libmpv/build.gradle.kts
    sed -i '' "s/version = \"1.0.0\"/version = \"$VERSION\"/" libmpv/build.gradle.kts
    sed -i '' 's/        consumerProguardFiles("proguard-rules.pro")/        consumerProguardFiles("proguard-rules.pro")\
        ndk { abiFilters += listOf("armeabi-v7a", "arm64-v8a") }/' libmpv/build.gradle.kts
    sed -i '' "s@FFmpeg/gas-preprocessor/raw/master/@FFmpeg/gas-preprocessor/raw/$GAS_COMMIT/@" buildscripts/include/download-sdk.sh
    # O prefixo padrão do Meson do Homebrew não coincide com o da receita upstream.
    sed -i '' "s|^buildtype = 'release'|buildtype = 'release'\\
prefix = '/usr/local'|" buildscripts/build.sh
    grep -q "^prefix = '/usr/local'" buildscripts/build.sh || fail 'Prefixo do Meson ausente'

    printf '\ndistributionSha256Sum=%s\n' "$GRADLE_DISTRIBUTION_SHA256" >> gradle/wrapper/gradle-wrapper.properties

    cd buildscripts
    mkdir -p deps
    download_tree lua https://www.lua.org/ftp/lua-5.2.4.tar.gz \
        b9e2e4aad6789b3b63a056d442f7b39f0ecfca3ae0f1fc0ae4e9614401b69f4b
    download_tree libunibreak https://github.com/adah1972/libunibreak/releases/download/libunibreak_6_1/libunibreak-6.1.tar.gz \
        cc4de0099cf7ff05005ceabff4afed4c582a736abc38033e70fdac86335ce93f
    ./include/download-deps.sh
    while read -r name revision; do
        verify_revision "deps/$name" "$revision"
    done <<'REVISIONS'
mbedtls 0bebf8b8c7f07abe3571ded48a11aa907a1ffb20
mbedtls/framework dff9da04438d712f7647fd995bc90fadd0c0e2ce
dav1d b546257f770768b2c88258c533da38b91a06f737
ffmpeg 9047fa1b084f76b1b4d065af2d743df1b40dfb56
freetype 0a0221a1347e2f1e07c395263540026e9a0aa7c7
fribidi 68162babff4f39c4e2dc164a5e825af93bda9983
harfbuzz cfb70b0b91af933a08339c7c8eef459df1098d7b
libxml2 3d840e17858de03a09fba8b202e3a89267d5795a
fontconfig 6d0a98982ec351c165c9224c8b7dbdfca3010e47
libass bbb3c7f1570a4a021e52683f3fbdf74fe492ae84
libplacebo cee9b076f2c63104ccfd497fa79c39a867293ec4
libplacebo/3rdparty/Vulkan-Headers 450bd2232225d6c7728a4108055ac2e37cef6475
libplacebo/3rdparty/fast_float 97b54ca9e75f5303507699d27c6b4f4efe4641a1
libplacebo/3rdparty/glad 73db193f853e2ee079bf3ca8a64aa2eaf6459043
libplacebo/3rdparty/jinja 15206881c006c79667fe5154fe80c01c65410679
libplacebo/3rdparty/markupsafe 297fc8e356e6836a62087949245d09a28e9f1b13
libplacebo/demos/3rdparty/nuklear 242f35efa067a46c595645eeda7b1771ea1f83b1
mpv 41f6a645068483470267271e1d09966ca3b9f413
REVISIONS
    (
        cd deps/ffmpeg
        git checkout -- .
        for patch in "$HERE"/patches/ffmpeg/*.patch; do
            git apply --check "$patch"
            git apply "$patch"
        done
    )
}

build_aar() {
    local wrapper="$SRC/gradle/wrapper/gradle-wrapper.jar"
    if [ ! -f "$wrapper" ]; then
        curl -fSL --retry 3 "https://raw.githubusercontent.com/jarnedemeulemeester/libmpv-android/$UPSTREAM_COMMIT/gradle/wrapper/gradle-wrapper.jar" -o "$wrapper.part"
        mv "$wrapper.part" "$wrapper"
    fi
    verify_sha256 "$GRADLE_WRAPPER_SHA256" "$wrapper"

    cd "$SRC/buildscripts"
    IN_CI=0 ./include/download-sdk.sh
    verify_sha256 "$GAS_SHA256" sdk/bin/gas-preprocessor.pl
    # path.sh usa android-sdk-linux também no macOS.
    [ -e sdk/android-sdk-linux ] || ln -s android-sdk-mac sdk/android-sdk-linux
    local venv="$SRC/buildscripts/sdk/venv"
    [ -x "$venv/bin/python3" ] || python3 -m venv "$venv"
    "$venv/bin/python3" -c 'import jinja2' 2>/dev/null ||
        "$venv/bin/pip" install 'Jinja2==3.1.6' 'MarkupSafe==3.0.3'
    export PATH="$venv/bin:$PATH"
    rm -rf prefix
    ./build.sh --clean --arch armv7l mpv
    ./build.sh --clean --arch arm64 mpv
    ./build.sh -n --clean --arch arm64 mpv-android

    local aar=../libmpv/build/outputs/aar/libmpv-release.aar
    [ -f "$aar" ] || fail 'AAR release ausente'
    local out="$HERE/maven/${GROUP_ID//.//}/libmpv/$VERSION"
    mkdir -p "$out"
    cp "$aar" "$out/libmpv-$VERSION.aar"
    cat > "$out/libmpv-$VERSION.pom" <<POM
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0">
  <modelVersion>4.0.0</modelVersion>
  <groupId>$GROUP_ID</groupId>
  <artifactId>libmpv</artifactId>
  <version>$VERSION</version>
  <packaging>aar</packaging>
  <url>https://github.com/JoseMeneghetti/easy-iptv-libmpv-android</url>
</project>
POM
    shasum -a 256 "$out/libmpv-$VERSION.aar"
    unzip -l "$out/libmpv-$VERSION.aar" | grep '\.so$'
}

[ "$(uname -s)" = Darwin ] || fail 'A receita de build requer macOS'

case "${1:-}" in
    --build-prepared)
        [ "$#" -eq 2 ] || usage
        SRC="$(cd "$2" && pwd)"
        build_aar
        ;;
    --prepare-sources)
        [ "$#" -eq 2 ] || usage
        mkdir -p "$2"
        WORK="$(cd "$2" && pwd)"
        SRC="$WORK/libmpv-android"
        prepare_sources
        printf 'Fontes em %s\n' "$SRC"
        ;;
    --*) usage ;;
    *)
        [ "$#" -le 1 ] || usage
        WORK="${1:-$(mktemp -d /tmp/easy-iptv-libmpv.XXXXXXXX)}"
        mkdir -p "$WORK"
        WORK="$(cd "$WORK" && pwd)"
        SRC="$WORK/libmpv-android"
        prepare_sources
        build_aar
        ;;
esac
