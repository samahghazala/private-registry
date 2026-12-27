Vagrant.configure("2") do |config|
  config.hostmanager.enabled = true
  config.hostmanager.manage_host = true
  
    ### Master VM ###
  config.vm.define "master01" do |master01|
    master01.vm.box = "ubuntu/jammy64"
    master01.vm.hostname = "master01"
    master01.vm.network "private_network", ip: "192.168.56.20"
    master01.vm.provider "virtualbox" do |vb|
      vb.memory = "3072"
	  vb.cpus = 2
      vb.linked_clone = true
    end
  end
  
   ### Workwe01 VM ###
  config.vm.define "worker01" do |worker01|
    worker01.vm.box = "ubuntu/jammy64"
    worker01.vm.hostname = "worker01"
    worker01.vm.network "private_network", ip: "192.168.56.21"
    worker01.vm.provider "virtualbox" do |vb|
      vb.memory = "2048"
	  vb.cpus = 2
      vb.linked_clone = true
    end
  end
	
  ### Workwe02 VM ###
  config.vm.define "worker02" do |worker02|
    worker02.vm.box = "ubuntu/jammy64"
    worker02.vm.hostname = "worker02"
    worker02.vm.network "private_network", ip: "192.168.56.22"
    worker02.vm.provider "virtualbox" do |vb|
      vb.memory = "2048"
	  vb.cpus = 2
      vb.linked_clone = true
    end
  end
   ### private Registery VM ###
  config.vm.define "privatereg" do |privatereg|
    privatereg.vm.box = "ubuntu/jammy64"
    privatereg.vm.hostname = "privatereg"
    privatereg.vm.network "private_network", ip: "192.168.56.23"
    privatereg.vm.provider "virtualbox" do |vb|
      vb.memory = "2048"
	  vb.cpus = 2
      vb.linked_clone = true
    end
  end
end
#git clone https://github.com/techiescamp/kubeadm-scripts