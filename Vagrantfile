Vagrant.configure(2) do |config|

  config.vm.box = "gbailey/al2023"
  config.vm.provision :shell, inline: "hostnamectl set-hostname dossier"
  config.vm.provision :hosts do |provisioner|
    provisioner.add_host '127.0.0.1', ["dossier-aws.xtec.cat"]
  end

  # The range 100.64.0.0/10 is not routed through the VPN of the Departament, which takes the private ranges
  config.vm.network "private_network", ip: "100.64.56.24"

  config.vm.synced_folder "../dossier", "/git/dossier"
  config.vm.synced_folder "../dossier/html", "/dades/dossier/html", mount_options: ["dmode=777", "fmode=666"]
  config.vm.synced_folder ".", "/vms"

  config.vm.provider "virtualbox" do |vb|
    vb.customize ["modifyvm", :id,
                  "--name", "Dossier - PHP 8.5",
                  "--cpus", "4",
                  "--memory", "2000",
                  "--natdnshostresolver1", "on",
                  "--natdnsproxy1", "on"]
  end

  config.vm.provision :shell, path: "provision.sh"
end
