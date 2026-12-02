# Vagrant VMS files for Projectes TAC

## Requirements


* You need to have [Vagrant](https://www.vagrantup.com/downloads.html) and the official [VirtualBox](https://www.virtualbox.org/wiki/Downloads) installed.
* [vagrant-hosts] vagrant plugin. It will be installed the first time you run vm script.

    `vagrant plugin install vagrant-hosts`

* The host machine probably needs at least 8 GB of RAM.
* You may need to [enable virtualization] manually.

## Installation

* Clone this project:

        git clone https://github.com/projectestac/vms.git

* Enter the repository and launch the install script:

        cd vms
        ./vm

* Please note that building the VM involves downloading an Ubuntu
  [base box](https://www.vagrantup.com/docs/boxes.html) which is ~400MB in size.

## VM usage

Always launch the Virtual Machine using the script **./vm**. It updates the vms project and downloads updates of the base image. You may also want to use vagrant standard commands:

* **vagrant up** to start the VM.

* **vagrant ssh** to enter into the VM via ssh.

* **vagrant halt** to stop the VM.

* **vagrant reload** to restart the VM.

* **vagrant destroy** to completely delete the VM. Asks for confirmation.

## Hostnames and IP

You must add the following line to your /etc/hosts in order to get access to the VM:

    100.64.56.24 dossier-aws.xtec.cat

The VM uses the range 100.64.0.0/10 because the VPN of the Departament routes all the private ranges (10.0.0.0/8,
172.16.0.0/12 and 192.168.0.0/16) through the tunnel, so the VM can't be reached in them while the VPN is on.
VirtualBox only allows the range 192.168.56.0/21 in host-only networks by default, so the new range must be allowed
in /etc/vbox/networks.conf (Linux and macOS):

    * 192.168.56.0/21 100.64.56.0/24


## Useful links

    Vagrant: https://www.vagrantup.com/
    VirtualBox: https://www.virtualbox.org/
    vagrant-hosts: https://github.com/oscar-stack/vagrant-hosts
    vbguest: https://github.com/dotless-de/vagrant-vbguest
    enable virtualization: https://www.sysprobs.com/disable-enable-virtualization-technology-bios
