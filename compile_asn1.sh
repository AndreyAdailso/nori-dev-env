
# Acessar a pasta do ASN1C do E2Sim
cd e2-interface/e2sim/asn1c/
# 1. Limpar arquivos C/H antigos gerados anteriormente
rm -f *.c *.h Makefile.am.libasncodec asn_constant.h
# 2. Compilar os arquivos ASN.1 do E2AP v03.01
asn1c -fcompound-names -fno-include-deps -findirect-choice -no-gen-OER -no-gen-example ./asn/v03/e2ap-common-v03.01.asn ./asn/v03/e2ap-constant-v03.01.asn ./asn/v03/e2ap-container-v03.01.asn ./asn/v03/e2ap-epd-v03.01.asn ./asn/v03/e2ap-ied-v03.01.asn ./asn/v03/e2ap-pdu-v03.01.asn
# 3. Compilar os arquivos ASN.1 do E2SM KPM v03.00
asn1c -fcompound-names -fno-include-deps -findirect-choice -no-gen-OER -no-gen-example ./asn/v03/e2sm-v03.01.asn ./asn/v03/e2sm-kpm-v03.00.asn
# 4. Compilar o pacote e2sim-dev e instalar no sistema do contêiner
cd ..
mkdir -p build && cd build
cmake .. -DDEV_PKG=1
make package -j$(nproc)
sudo dpkg --install ./e2sim-dev_1.0.0_amd64.deb
sudo ldconfig
# Voltar para a raiz do projeto
cd /home/developer/nori-project
