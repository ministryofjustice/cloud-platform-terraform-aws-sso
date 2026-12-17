terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.34.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.0.0"
    }
  }
}

variable "cluster_name" {
  type = string
}

variable "role_arn" {
  type = string
}

resource "aws_eks_access_entry" "kube_scale" {
  cluster_name      = var.cluster_name
  principal_arn     = var.role_arn
  kubernetes_groups = ["github-actions-kube-scale"]
  type              = "STANDARD"
}

resource "kubernetes_cluster_role_v1" "kube_scale" {
  metadata {
    name = "github-actions-kube-scale"
  }

  rule {
    api_groups = ["apps"]
    resources  = ["deployments"]
    verbs      = ["get", "list"]
  }

  rule {
    api_groups = ["apps"]
    resources  = ["deployments/scale"]
    verbs      = ["get", "update", "patch"]
  }

  rule {
    api_groups = ["apps"]
    resources  = ["statefulsets"]
    verbs      = ["get", "list"]
  }

  rule {
    api_groups = ["apps"]
    resources  = ["statefulsets/scale"]
    verbs      = ["get", "update", "patch"]
  }

  rule {
    api_groups = ["batch"]
    resources  = ["cronjobs"]
    verbs      = ["get", "list", "patch"]
  }
}

resource "kubernetes_cluster_role_binding_v1" "kube_scale" {
  metadata {
    name = "github-actions-kube-scale"
  }

  role_ref {
    api_group = "rbac.authorization.k8s.io"
    kind      = "ClusterRole"
    name      = kubernetes_cluster_role_v1.kube_scale.metadata[0].name
  }

  subject {
    kind      = "Group"
    name      = "github-actions-kube-scale"
    api_group = "rbac.authorization.k8s.io"
  }
}