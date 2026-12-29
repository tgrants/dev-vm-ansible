# Instructions for creating the VM

These instructions are for linux systems.

If you are using Windows or any other operating system that does not have the
necessary tools, you can build the VM inside dvm itself.

## Host

### Create the ISO

- Download a Debian netinstall ISO and copy it to the top level directory of the
  project
  - For example, `cp ~/Downloads/debian-* ./debian.iso`
- Install `xorriso` and `7zip`
- Check if `build/` directory exists. If it does, remove it `rm -r build/`
- In the top level directory of this project, run `tools/mkiso.sh`
  - A `debian-preseed.iso` should be created

### Create and configure the VM

- Delete old VMs, if they exist `vboxmanage unregistervm dev_vm --delete`
- Set your bridge interface if it is not default (eth0),
  for example `BRIDGE_INTERFACE=wlp0s26u1u6`
- Run `tools/mkvm.sh`
- Start the vm in virtualbox
- In the debian installer, select `Advanced options > Automated install`

### Apply playbooks

- Prepare the VM for Ansible (after booting it for the first time)
  - Log in as root
  - Get the IP address with `ip a` and update [`hosts`](hosts) in this
    repository
  - Add user to sudoers `adduser user sudo`
  - Copy your SSH key by logging into the VM over SSH: `ssh user@ip_address`
    - Remember to exit before running commands on control machine
- Setup the VM
  - Copy and adjust the hosts file `cp hosts.example hosts`
    - Replace `VM_IP_ADDRESS` with the IP address from the previous step
  - Edit files to customize your setup
    - [group_vars/](group_vars/) - basic settings
    - [roles/base/](roles/base/) - base packages and configuration, included
      scripts
    - [roles/dev/](roles/dev/) - development tool configuration
    - [roles/lxqt/](roles/lxqt/) - LXQt and GUI configuration
  - Run the setup playbook `ansible-playbook playbooks/setup.yml`
    - Some checks may report errors the first time the playbook is run
  - Reboot
