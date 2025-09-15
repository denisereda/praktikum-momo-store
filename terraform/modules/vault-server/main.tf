# resource "yandex_compute_instance" "vault-server" {
#   name = var.vm_name

#   zone        = var.zone
#   platform_id = var.platform_id

#   # Конфигурация ресурсов
#   resources {
#     cores  = 2
#     memory = 2
#   }

#   # Загрузочный диск
#   boot_disk {
#     initialize_params {
#       image_id = var.image_id
#       size     = 30
#     }
#   }

#   # Стратегии останова и перезапуска VM
#   scheduling_policy {
#     preemptible = true
#   }

#   # Сетевой интерфейс
#   network_interface {
#     subnet_id = var.subnet_id
#     nat       = true
#   }

#   # provisioner "file" {
#   #   content = templatefile("${path.module}/templates/vault-config.hcl.tpl", {
#   #     vault_address = self.network_interface[0].nat_ip_address
#   #   })
#   #   destination = "/tmp/vault-config.hcl"

#   #   connection {
#   #     type        = "ssh"
#   #     user        = var.vault_vm_user
#   #     private_key = file("~/.ssh/id_rsa")
#   #     host        = self.network_interface[0].nat_ip_address
#   #   }
#   # }

#   # provisioner "remote-exec" {
#   #   inline = [
#   #     "sudo mv /tmp/vault-config.hcl /etc/vault.d/vault-config.hcl",
#   #     "sudo chown vault:vault /etc/vault.d/vault-config.hcl",
#   #     "sudo chmod 640 /etc/vault.d/vault-config.hcl"
#   #   ]

#   #   connection {
#   #     type        = "ssh"
#   #     user        = var.vault_vm_user
#   #     private_key = file("~/.ssh/id_rsa")
#   #     host        = self.network_interface[0].nat_ip_address
#   #   }
#   # }
  

#   # Метаданные машины (скрипт, ключи)
#   metadata = {
#     # ssh-keys = file("~/.ssh/momo-store-vault.pub") # Путь к публичному SSH-ключу
#     user-data = templatefile("./scripts/init.yaml", { key = var.key })
#   }
# }

