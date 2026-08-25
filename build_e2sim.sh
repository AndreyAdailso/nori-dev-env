#!/bin/bash
set -e

# Obter diretório raiz onde o script está localizado
BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
E2SIM_DIR="$BASE_DIR/e2-interface/e2sim"
ASN1C_DIR="$E2SIM_DIR/asn1c"
BUILD_DIR="$E2SIM_DIR/build"

echo "==> 1. Limpando arquivos ASN.1 gerados anteriormente..."
cd "$ASN1C_DIR"
rm -f *.c *.h Makefile.am.libasncodec asn_constant.h

echo "==> 2. Compilando arquivos ASN.1 do E2AP v03.01..."
asn1c \
    -fcompound-names \
    -fno-include-deps \
    -findirect-choice \
    -no-gen-OER \
    -no-gen-example \
    ./asn/v03/e2ap-common-v03.01.asn \
    ./asn/v03/e2ap-constant-v03.01.asn \
    ./asn/v03/e2ap-container-v03.01.asn \
    ./asn/v03/e2ap-epd-v03.01.asn \
    ./asn/v03/e2ap-ied-v03.01.asn \
    ./asn/v03/e2ap-pdu-v03.01.asn

echo "==> 3. Compilando arquivos ASN.1 do E2SM KPM v03.00..."
asn1c \
    -fcompound-names \
    -fno-include-deps \
    -findirect-choice \
    -no-gen-OER \
    -no-gen-example \
    ./asn/v03/e2sm-v03.01.asn \
    ./asn/v03/e2sm-kpm-v03.00.asn \
    ./asn/v03/e2sm-rc-v03.01.asn

echo "==> 4. Aplicando patch de conformidade X.691/10.6 em constr_CHOICE.c..."
python3 -c "
path = '$ASN1C_DIR/constr_CHOICE.c'
content = open(path).read()
if 'if(ext_idx <= 63)' not in content:
    target = '\t\t// X691/23.8 normally encoded as a small non negative whole number\n\t\t\n\t\tif(ext_ct && aper_put_nsnnwn(po, ext_ct->range_bits, present_enc - specs->ext_start))\n\t\t\tASN__ENCODE_FAILED;'
    replacement = '\t\t// X691/23.8 encoded as normally small non-negative whole number\n\t\t// X691/10.6: if n <= 63, encode as 7 bits: [0] + [6-bit value]\n\t\tif(ext_ct) {\n\t\t\tint ext_idx = present_enc - specs->ext_start;\n\t\t\tif(ext_idx <= 63) {\n\t\t\t\tif(per_put_few_bits(po, ext_idx, 7))\n\t\t\t\t\tASN__ENCODE_FAILED;\n\t\t\t} else {\n\t\t\t\tif(per_put_few_bits(po, 1, 1))\n\t\t\t\t\tASN__ENCODE_FAILED;\n\t\t\t\tif(aper_put_nsnnwn(po, ext_idx + 1, ext_idx))\n\t\t\t\t\tASN__ENCODE_FAILED;\n\t\t\t}\n\t\t}'
    if target in content:
        open(path, 'w').write(content.replace(target, replacement))
        print('Patch aplicado com sucesso em constr_CHOICE.c')
    else:
        print('Aviso: Target não encontrado em constr_CHOICE.c')
else:
    print('Patch já presente em constr_CHOICE.c')
"

echo "==> 5. Verificando regras de exportação no CMakeLists.txt..."
CMAKE_FILE="$E2SIM_DIR/CMakeLists.txt"
if ! grep -q "e2ap_asn1c_codec.h" "$CMAKE_FILE"; then
    sed -i '/unset( DEV_PKG  CACHE )/i\
install(\
    FILES\
        src/messagerouting/e2ap_asn1c_codec.h\
    DESTINATION\
        ${install_inc}\
)\
' "$CMAKE_FILE"
fi

echo "==> 6. Configurando e compilando pacote e2sim..."
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

cmake .. -DDEV_PKG=1
make package -j"$(nproc)"

echo "==> 7. Instalando pacote e2sim-dev no sistema..."
sudo dpkg --install ./e2sim-dev_1.0.0_amd64.deb
sudo ldconfig

echo "==> 8. Retornando ao diretório do projeto..."
cd "$BASE_DIR"

echo "=========================================================="
echo "  e2sim compilado e instalado com sucesso no contêiner!   "
echo "=========================================================="