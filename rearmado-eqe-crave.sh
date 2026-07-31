#!/bin/bash
# ============================================================================
#  rearmado-eqe-crave.sh  ·  VERSION PARA CRAVE (foss.crave.io)
# ----------------------------------------------------------------------------
#  NO reemplaza al rearmado-eqe.sh original (ese es para Clouding y no se toca).
#  Esta es la version adaptada a Crave. Diferencias con la original:
#    - Sin 'apt' (la imagen de Crave ya trae las dependencias).
#    - Sin root ni rutas /root (Crave trabaja en /tmp/src/android).
#    - Sincroniza con /opt/crave/resync.sh (metodo sancionado, NO 'repo sync').
#    - Base del proyecto Crave: LOS 22.1 (Android 15). Encima montamos crDroid 16.
#
#  PRUEBA 1: sin OpenEUICC (para confirmar que el nucleo compila).
#            OpenEUICC se agrega en la version 2, una vez que esto funcione.
#
#  Como se corre en Crave: en el casillero "Commands" del build, poner:
#     curl -Ls https://raw.githubusercontent.com/dvy-jp/crDroid-eqe/main/rearmado-eqe-crave.sh | bash
# ============================================================================
set -e

# 1) Reiniciar la fuente a crDroid 16 sobre la base los22 (--depth 1: liviano)
rm -rf .repo/local_manifests
repo init -u https://github.com/crdroidandroid/android.git -b 16.0 --git-lfs --depth=1

# 2) Escribir el local manifest del eqe (tus forks dvy-jp, por HTTPS, sin llaves privadas)
mkdir -p .repo/local_manifests
cat > .repo/local_manifests/eqe.xml << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<manifest>
  <remote name="dvy-jp" fetch="https://github.com/dvy-jp/" revision="sixteen" />
  <project path="device/motorola/eqe" name="android_device_motorola_eqe" remote="dvy-jp" />
  <project path="device/qcom/wfd" name="android_device_qcom_wfd" remote="dvy-jp" />
  <project path="hardware/motorola" name="android_hardware_motorola" remote="dvy-jp" />
  <project path="hardware/dolby" name="android_hardware_dolby" remote="dvy-jp" />
  <project path="vendor/motorola/eqe" name="proprietary_vendor_motorola_eqe" remote="dvy-jp" />
  <project path="vendor/qcom/wfd" name="proprietary_vendor_qcom_wfd" remote="dvy-jp" />
  <project path="kernel/motorola/sm7550" name="android_kernel_motorola_sm7550" remote="dvy-jp" />
  <project path="kernel/motorola/sm7550-devicetrees" name="android_kernel_motorola_sm7550-devicetrees" remote="dvy-jp" />
  <project path="kernel/motorola/sm7550-modules" name="android_kernel_motorola_sm7550-modules" remote="dvy-jp" />
</manifest>
EOF

# 3) Sincronizar (metodo de Crave, no 'repo sync' a mano)
/opt/crave/resync.sh

# 4) Compilar crDroid 16 para el eqe
source build/envsetup.sh
breakfast eqe
brunch eqe
