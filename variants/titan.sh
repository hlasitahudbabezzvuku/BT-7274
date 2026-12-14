# Variant definition: titan
# shellcheck shell=bash disable=SC2034

VARIANT_STEPS=( packages finalize )
VARIANT_TARGET="multi-user.target"
VARIANT_INITRAMFS=false
VARIANT_REMOVE=( )
VARIANT_EXCLUDES=( )
VARIANT_PACKAGES=( )
# TODO: populate package list
