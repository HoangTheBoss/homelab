SHELL := /bin/bash

.PHONY: all prep kube-vip k3s cilium flux kubeconfig

## Bootstrap the entire cluster end-to-end (Genesis to Flux GitOps)
all:
	@echo "==> [Ansible] Running master site.yml playbook..."
	ansible-playbook site.yml

## Phase 1: Host OS tunings (sysctl, bpffs, iscsid, swapoff)
prep:
	ansible-playbook playbooks/bootstrap/01-prep.yml

## Phase 2: Deploy kube-vip HA static pod manifest (10.17.2.10:6443)
kube-vip:
	ansible-playbook playbooks/bootstrap/02-kube-vip.yml

## Phase 3: Bootstrap K3s HA cluster (embedded etcd, no flannel/kube-proxy)
k3s:
	ansible-playbook playbooks/bootstrap/03-k3s.yml

## Phase 4: Deploy Cilium eBPF CNI & Gateway API CRDs
cilium:
	ansible-playbook playbooks/bootstrap/04-cilium.yml

## Phase 5: Install Flux CD & Initialize GitOps sync (services/k8s)
flux:
	ansible-playbook playbooks/bootstrap/05-flux.yml

## Phase 6: Fetch sanitized kubeconfig to automation/kubeconfig.yaml
kubeconfig:
	ansible-playbook playbooks/bootstrap/06-kubeconfig.yml
