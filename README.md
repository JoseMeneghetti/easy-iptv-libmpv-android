# libmpv para Android

Receita do AAR `io.github.josemeneghetti:libmpv:1.0.0-easy.2`. O módulo mantém a API `dev.jdtech.mpv.MPVLib` da [libmpv-android v1.0.0](https://github.com/jarnedemeulemeester/libmpv-android/tree/fcf6745703dc1265bca88f12fee8fc355ddf251e), que fornece a ponte JNI sob a [licença MIT](LICENSE). O AAR contém bibliotecas compartilhadas para `armeabi-v7a` e `arm64-v8a`, com bytecode Java 17. O manifesto do AAR declara API 26 como mínimo.

## Configuração e alterações

- **FFmpeg 8.1** em bibliotecas compartilhadas, com `--enable-version3` e sem as opções `--enable-gpl` e `--enable-nonfree`. Mbed TLS habilita HTTPS e requer a opção de licença v3. A licença reportada pelas bibliotecas é **LGPL-3.0-or-later**. [Licença do FFmpeg 8.1](https://github.com/FFmpeg/FFmpeg/blob/9047fa1b084f76b1b4d065af2d743df1b40dfb56/LICENSE.md)
- **mpv 0.41.0** em `libmpv.so`, com `-Dgpl=false`. A licença do código desse build é **LGPL-2.1-or-later**. [Copyright e condições de build do mpv](https://github.com/mpv-player/mpv/blob/41f6a645068483470267271e1d09966ca3b9f413/Copyright)
- As alterações desta distribuição foram feitas em 25 de novembro de 2026. Os patches do FFmpeg são aplicados em ordem. `0001` encaminha legendas CEA-608 do MediaCodec para o mpv. `0002` prioriza CC1 no modo automático. `0003` abre `video/dolby-vision` quando a opção é solicitada e o stream informa perfil Dolby Vision 4 ou 5. O terceiro patch adapta [o patch de ambient-tv](https://github.com/seinist/ambient-tv/blob/230fad89a3818a0646c6309895b8f2bf37da4039/native/ambientmpv/patches/ffmpeg-dolby-vision-decoder.patch), cujo autor disponibilizou as contribuições de ambient-tv sob [CC0 1.0](https://github.com/seinist/ambient-tv/blob/230fad89a3818a0646c6309895b8f2bf37da4039/LICENSE). Os arquivos resultantes do FFmpeg conservam os avisos e a licença do projeto.
- `libplayer.so` usa `libmpv.so`, `libavcodec.so` e a C++ runtime do NDK incluída no pacote. `libmpv.so` carrega as bibliotecas compartilhadas do FFmpeg.

As versões seguem a [receita do upstream](https://github.com/jarnedemeulemeester/libmpv-android/blob/fcf6745703dc1265bca88f12fee8fc355ddf251e/buildscripts/include/depinfo.sh). O próprio `build.sh` registra e verifica os commits de origem e os hashes dos tarballs.

## Fontes e licenças de terceiros

| Componente | Versão | Termos e avisos |
| --- | --- | --- |
| FFmpeg | 8.1 | [LGPL-3.0-or-later nesta configuração](https://github.com/FFmpeg/FFmpeg/blob/n8.1/LICENSE.md) |
| mpv | 0.41.0 | [LGPL-2.1-or-later nesta configuração](https://github.com/mpv-player/mpv/blob/v0.41.0/Copyright) |
| libmpv-android | 1.0.0 | [MIT](LICENSE) |
| dav1d | 1.5.3 | [BSD-2-Clause](https://code.videolan.org/videolan/dav1d/-/blob/b546257f770768b2c88258c533da38b91a06f737/COPYING) |
| Mbed TLS | 3.6.6 | [Apache-2.0, uma das opções oferecidas pelo upstream](https://github.com/Mbed-TLS/mbedtls/blob/0bebf8b8c7f07abe3571ded48a11aa907a1ffb20/LICENSE) |
| libxml2 | 2.15.2 | [MIT](https://gitlab.gnome.org/GNOME/libxml2/-/blob/3d840e17858de03a09fba8b202e3a89267d5795a/Copyright) |
| libplacebo | 7.360.1 | [LGPL-2.1-or-later](https://code.videolan.org/videolan/libplacebo/-/blob/cee9b076f2c63104ccfd497fa79c39a867293ec4/LICENSE) |
| libass | 0.17.4 | [ISC](https://github.com/libass/libass/blob/bbb3c7f1570a4a021e52683f3fbdf74fe492ae84/COPYING) |
| FreeType | 2.14.3 | [FreeType License, uma das opções oferecidas pelo upstream](https://gitlab.freedesktop.org/freetype/freetype/-/blob/0a0221a1347e2f1e07c395263540026e9a0aa7c7/docs/FTL.TXT) |
| fontconfig | 2.17.1 | [Termos e avisos](https://gitlab.freedesktop.org/fontconfig/fontconfig/-/blob/6d0a98982ec351c165c9224c8b7dbdfca3010e47/COPYING) |
| FriBidi | 1.0.16 | [LGPL-2.1-or-later](https://github.com/fribidi/fribidi/blob/68162babff4f39c4e2dc164a5e825af93bda9983/COPYING) |
| HarfBuzz | 14.1.0 | [Licença Old MIT](https://github.com/harfbuzz/harfbuzz/blob/cfb70b0b91af933a08339c7c8eef459df1098d7b/COPYING) |
| libunibreak | 6.1 | [Licença do código, com condições do tipo zlib](https://github.com/adah1972/libunibreak/blob/libunibreak_6_1/src/linebreak.c) |
| Lua | 5.2.4 | [MIT](https://www.lua.org/license.html) |
| Android NDK C++ runtime | 29.0.14206865 | [Avisos e licenças do libc++](https://android.googlesource.com/toolchain/llvm-project/+/5e96669f06077099aa41290cdb4c5e6fa0f59349/libcxx/LICENSE.TXT) |

A receita do upstream incorpora libplacebo e as dependências de legendas estaticamente em `libmpv.so`. As dependências externas do FFmpeg são incorporadas às bibliotecas dele. Os arquivos de licença e avisos de cada componente acompanham seu código no pacote de fontes.

## Como gerar o AAR

Use macOS, Homebrew, JDK 17 e aproximadamente 10 GB de espaço. A receita baixa o SDK Android 36, NDK 29.0.14206865, Build Tools 37.0.0, CMake 4.1.2 e Gradle 9.4.1. O build completo também usa as ferramentas do Homebrew e instala Jinja2 e MarkupSafe num ambiente virtual de build.

```bash
./build.sh /tmp/easy-iptv-libmpv-build
```

Escolha uma pasta de trabalho dedicada e sem dados pessoais no caminho. FFmpeg e mpv registram caminhos de compilação absolutos em suas strings de diagnóstico. A saída fica em `maven/io/github/josemeneghetti/libmpv/1.0.0-easy.2/`. O script publica o SHA-256 no terminal. O resultado byte a byte também depende da versão das ferramentas locais e do caminho usado para compilar.

Para preparar somente o código-fonte e aplicar as alterações, sem baixar o SDK ou compilar:

```bash
./build.sh --prepare-sources /tmp/easy-iptv-libmpv-src
```

O pacote de fontes do release inclui `recipe/`, o checkout público de `libmpv-android/` com a configuração modificada, as dependências na pasta `libmpv-android/buildscripts/deps/` e os três patches já aplicados à árvore do FFmpeg. Após extrair o pacote:

```bash
./recipe/build.sh --build-prepared ./libmpv-android
```

Esse comando usa as fontes extraídas. As ferramentas de build são baixadas à parte, incluindo o JAR do Gradle Wrapper na revisão fixada e o pré-processador de assembly, usado como ferramenta de build.
