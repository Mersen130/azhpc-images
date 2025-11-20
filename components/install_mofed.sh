#!/bin/bash
set -ex

source ${UTILS_DIR}/utilities.sh

if [[ $DISTRIBUTION == "azurelinux3.0" ]]; then
    # Packages for MOFED
    tdnf install -y iptables-devel \
        libdb-devel \
        libmnl-devel \
        libgudev \
        fuse-devel \
        libgudev-devel \
        pciutils-devel \
        libusb \
        openssl-devel \
        libusb-devel \
        flex \
        lsof \
        automake \
        autoconf


    tdnf install -y libibumad \
                    infiniband-diags \
                    libibverbs \
                    libibverbs-utils \
                    ofed-scripts \
                    mlnx-tools \
                    librdmacm \
                    librdmacm-utils \
                    rdma-core \
                    rdma-core-devel \
                    mlnx-ofa_kernel.x86_64 \
                    mlnx-ofa_kernel-modules.x86_64 \
                    mlnx-ofa_kernel-devel.x86_64 \
                    mlnx-ofa_kernel-source.x86_64 \
                    mft_kernel.x86_64 \
                    mstflint \
                    fwctl.x86_64 \
                    ibacm \
                    ibarr \
                    ibsim \
                    iser.x86_64 \
                    isert.x86_64 \
                    knem.x86_64 \
                    knem-modules.x86_64 \
                    perftest \
                    libxpmem.x86_64 \
                    libxpmem-devel.x86_64 \
                    mlnx-ethtool \
                    mlnx-iproute2 \
                    mlnx-nfsrdma.x86_64 \
                    multiperf \
                    srp.x86_64 \
                    srp_daemon \
                    ucx \
                    ucx-cma \
                    ucx-devel \
                    ucx-ib \
                    ucx-ib-mlx5 \
                    ucx-rdmacm \
                    ucx-static \
                    ucx-knem \
                    xpmem.x86_64 \
                    xpmem-modules.x86_64 \
                    ucx-xpmem \
                    libunwind \
                    libunwind-devel
fi

# Extract mofed version from mlnx-ofa_kernel-devel package
MOFED_VERSION=$(sudo tdnf list installed | grep mlnx-ofa_kernel-devel | sed 's/.*\s\+\([0-9.]\+-[0-9]\+\)_.*/\1/')

SOURCE_VERSION=$(ofed_info | sed -n '1,1p' | awk -F'-' 'OFS="-" {print $3,$4}' | tr -d ':')

# MOFED_VERSION refers to the RPM package version used in tdnf install.
#   - Example: "24.10-20"
#   - Breakdown:
#       * 24.10  -> OFED major version series
#       * 20     -> RPM package release number (defined by the packager)
#
# SOURCE_VERSION refers to the upstream Mellanox source version, as reported by ofed_info.
#   - Example: "0.7.0"
#
echo "INSTALLED MOFED!! Release Version: ${MOFED_VERSION}, Source Version: ${SOURCE_VERSION}"

# Sanity check consumes the source package version printed by ofed_info. 
# Therefore, though we use release version in versions.json for tdnf install, we need to write the SOURCE_VERSION to the component version file.
write_component_version "OFED" $SOURCE_VERSION

systemctl enable openibd
