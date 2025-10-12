#!/bin/bash
# A script to create and destroy the nixos-01 VirtualBox VM for testing.

# Exit immediately if a command fails.
set -e

# --- CONFIGURATION ---
# --- All your settings go here ---

VM_NAME="nix-binary-cache"
# Use a Windows path for the ISO, as VBoxManage.exe needs it.
ISO_PATH="C:\Users\LordDevi\Downloads\nixos-minimal-25.05.809873.9a094440e02a-x86_64-linux.iso"
# The exact name of the host network adapter to bridge to.
BRIDGE_ADAPTER_NAME="Marvell AQtion 10Gbit Network Adapter"
# A 12-digit hex MAC address (no colons or hyphens)
MAC_ADDRESS="B0BA309BEDD0"

# VM Specs
RAM_MB=8192
CPUS=4
VDI_SIZE_MB=61440 # 60 GB

# --- SCRIPT INTERNALS ---
# You shouldn't need to edit below this line

VM_FOLDER="C:\Users\LordDevi\VirtualBox VMs"
VDI_PATH="${VM_FOLDER}\\${VM_NAME}\\${VM_NAME}.vdi"

# --- FUNCTIONS ---

# Function to display how to use the script
show_usage() {
    echo "Usage: $(basename "$0") [ --create | -c | --destroy | -d ]"
    echo "  --create, -c: Destroys any existing VM and creates a new one."
    echo "  --destroy, -d: Destroys the existing VM."
}

# Function to destroy the VM
destroy_vm() {
    echo "--- Checking for and destroying existing VM: '$VM_NAME' ---"
    if VBoxManage.exe showvminfo "$VM_NAME" > /dev/null 2>&1; then
        echo "Found existing VM. Powering it off and deleting all files..."
        # Power off the VM if it's running, ignore errors if it's not.
        VBoxManage.exe controlvm "$VM_NAME" poweroff || true
        # Unregister and delete all files.
        VBoxManage.exe unregistervm "$VM_NAME" --delete
        echo "VM '$VM_NAME' destroyed."
    else
        echo "No existing VM named '$VM_NAME' found."
    fi
}

# Function to create and start the VM
create_vm() {
    echo "--- Creating new VM: '$VM_NAME' ---"

    echo "Creating VM definition..."
    VBoxManage.exe createvm --name "$VM_NAME" --ostype "Linux_64" --register

    echo "Configuring VM settings..."
    VBoxManage.exe modifyvm "$VM_NAME" --memory $RAM_MB --cpus $CPUS --firmware efi
    VBoxManage.exe modifyvm "$VM_NAME" --vram 16
    VBoxManage.exe modifyvm "$VM_NAME" --nic1 bridged --bridge-adapter1 "$BRIDGE_ADAPTER_NAME"
    VBoxManage.exe modifyvm "$VM_NAME" --mac-address1 "$MAC_ADDRESS"

    echo "Creating and attaching storage..."
    VBoxManage.exe createmedium disk --filename "$VDI_PATH" --size $VDI_SIZE_MB --format VDI
    VBoxManage.exe storagectl "$VM_NAME" --name "SATA Controller" --add sata --controller IntelAhci
    VBoxManage.exe storageattach "$VM_NAME" --storagectl "SATA Controller" --port 0 --device 0 --type hdd --medium "$VDI_PATH"
    VBoxManage.exe storagectl "$VM_NAME" --name "IDE Controller" --add ide --controller PIIX4
    VBoxManage.exe storageattach "$VM_NAME" --storagectl "IDE Controller" --port 0 --device 0 --type dvddrive --medium "$ISO_PATH"

    echo "Setting boot order to boot from DVD..."
    VBoxManage.exe modifyvm "$VM_NAME" --boot1 dvd --boot2 disk --boot3 none --boot4 none

    echo "Starting VM..."
    VBoxManage.exe startvm "$VM_NAME"

    echo "--- ✅ Success! VM '$VM_NAME' is up and running, booted from the ISO. ---"
}

# --- MAIN LOGIC ---
# --- This part reads your command-line input ---

# If no argument is given, show usage and exit.
if [ -z "$1" ]; then
    show_usage
    exit 1
fi

# Check the first argument and call the correct function
case "$1" in
    -c|--create)
        # For 'create', we always destroy first to ensure a clean state.
        destroy_vm
        create_vm
        ;;
    -d|--destroy)
        destroy_vm
        ;;
    *)
        # If the argument is anything else, show usage and exit.
        echo "Error: Invalid option '$1'" >&2
        show_usage
        exit 1
        ;;
esac
