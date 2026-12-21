#!/bin/bash

# SPDX-FileCopyrightText: 2020 Intel Corporation
#
# SPDX-License-Identifier: MIT

LANGUAGE=$1
SAMPLES_TAG=$2

git clone --depth 1 --branch "$SAMPLES_TAG" https://github.com/oneapi-src/oneAPI-samples.git

#shellcheck disable=SC2010
LATEST_VERSION=$(ls -1 /opt/intel/oneapi/compiler/ | grep -v latest | sort | tail -1)
# shellcheck source=/dev/null
source /opt/intel/oneapi/compiler/"$LATEST_VERSION"/env/vars.sh
sycl-ls

case $LANGUAGE in
c++)
  cd oneAPI-samples/DirectProgramming/C++/CompilerInfrastructure/Intrinsics
  make && make run && make clean && make CC='icx -msse3' && make run
  ;;
fortran)
  cd oneAPI-samples/DirectProgramming/Fortran/CombinationalLogic/openmp-primes
  make && make run && make clean && make FC=ifx && make run
  ;;
dpc++)
  cd oneAPI-samples/DirectProgramming/C++SYCL/DenseLinearAlgebra/simple-add
  # WA: CMake 4.x (ubuntu-latest = 26.04) rejects the sample's cmake_minimum_required(VERSION 3.4).
  # Remove once https://github.com/oneapi-src/oneAPI-samples/pull/2772 reaches the samples branch used here.
  mkdir build && cd build && cmake -DCMAKE_POLICY_VERSION_MINIMUM=3.5 .. && make cpu-gpu
  # Sample has additional HW prerequisites. Please check sample Readme for details. Uncomment the following if the prerequisites are met.
  # mkdir build && cd build && cmake -DCMAKE_POLICY_VERSION_MINIMUM=3.5 .. && make cpu-gpu &&  ./simple-add-buffers

esac
