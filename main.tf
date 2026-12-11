# main.tf
locals {
  helm_values = templatefile("${path.module}/ingress-controller.tftpl", {
      ingress_controller_kind   = var.ingress_controller_kind
      replica_count             = var.replica_count
      ingress_class_name        = var.ingress_class_name
      service_type              = var.service_type
      service_annotations       = var.service_annotations
      load_balancer_ip          = var.load_balancer_ip
      src_ip_header             = var.src_ip_header
      global_config_snippet     = var.global_config_snippet
      log_format                = var.log_format
      tolerations               = var.tolerations
      affinity                  = var.affinity
      service_monitor_enable    = var.service_monitor_enable
      lim_cpu                 = var.controller_resources.lim_cpu
      lim_mem                 = var.controller_resources.lim_mem
      req_cpu                 = var.controller_resources.req_cpu
      req_mem                 = var.controller_resources.req_mem
    })
}
resource "kubernetes_namespace" "this" {
  metadata {
    name   = var.namespace
    labels = var.ns_labels
  }
}

resource "helm_release" "this" {
  name       = var.name
  namespace  = var.namespace
  chart      = "${path.module}/helm-chart"

  values = [
    local.helm_values,
    try(var.custom_helm_values),
  ]

  depends_on = [
    kubernetes_namespace.this
  ]
}