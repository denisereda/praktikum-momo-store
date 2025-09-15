
module "k8s_cluster" {
  source = "./modules/k8s-cluster"

  yc_app_namespace  = var.yc_app_namespace
  yc_zone           = var.yc_zone
  yc_cloud_id       = var.yc_cloud_id
  yc_folder_id      = var.yc_folder_id
  yc_platform_id    = var.yc_platform_id
  network_id        = var.network_id
  network_subnet_id = var.network_subnet_id
}