#!/usr/bin/env bash
# This script creates a Virtualbox VM
#
# (c) Toms Grants, MIT License
# {{ source_url }}
#
# Last updated: 2026-12-29

set -euo pipefail

# Configuration
VM_NAME="dev_vm"
VM_DIR="$HOME/VirtualBox VMs/$VM_NAME"
RAM_MB=1024
DISK_SIZE_MB=20480
ISO_PATH="build/debian-preseed.iso"
BRIDGE_INTERFACE="${BRIDGE_INTERFACE:-eth0}"

echo "Creating Virtual Machine: $VM_NAME..."

# Create the vm and register it
vboxmanage createvm \
  --name "$VM_NAME" \
  --ostype "Debian_64" \
  --register \
  --basefolder "$HOME/VirtualBox VMs"

# Configure memory and cpu
vboxmanage modifyvm "$VM_NAME" \
  --memory "$RAM_MB" \
  --cpus 1

# Configure storage controller (sata for disk, ide for iso)
vboxmanage storagectl "$VM_NAME" \
  --name "SATA Controller" \
  --add sata \
  --controller IntelAhci

vboxmanage storagectl "$VM_NAME" \
  --name "IDE Controller" \
  --add ide

# Create and attach the disk with trim/discard enabled
vboxmanage createmedium disk \
  --filename "$VM_DIR/$VM_NAME.vdi" \
  --size "$DISK_SIZE_MB" \
  --format VDI

vboxmanage storageattach "$VM_NAME" \
  --storagectl "SATA Controller" \
  --port 0 \
  --device 0 \
  --type hdd \
  --medium "$VM_DIR/$VM_NAME.vdi" \
  --discard on

# Attach the iso image to the ide controller
vboxmanage storageattach "$VM_NAME" \
  --storagectl "IDE Controller" \
  --port 0 \
  --device 0 \
  --type dvddrive \
  --medium "$ISO_PATH"

# Configure network to use a bridged adapter
vboxmanage modifyvm "$VM_NAME" \
  --nic1 bridged \
  --bridgeadapter1 "$BRIDGE_INTERFACE"

# Enable boot order (optical first, then hard disk)
vboxmanage modifyvm "$VM_NAME" \
  --boot1 dvd \
  --boot2 disk \
  --boot3 none \
  --boot4 none

echo "Done."
