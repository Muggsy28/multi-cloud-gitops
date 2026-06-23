# Convenience wrapper. Requires: terraform, aws CLI, gcloud, kubectl, argocd.
.PHONY: aws-init aws-apply aws-destroy gcp-init gcp-apply gcp-destroy destroy

aws-init:
	cd terraform/aws-eks && terraform init

aws-apply:
	cd terraform/aws-eks && terraform apply

aws-destroy:
	cd terraform/aws-eks && terraform destroy

gcp-init:
	cd terraform/gcp-gke && terraform init

gcp-apply:
	cd terraform/gcp-gke && terraform apply -var="project_id=$(GCP_PROJECT)"

gcp-destroy:
	cd terraform/gcp-gke && terraform destroy -var="project_id=$(GCP_PROJECT)"

# Tear everything down (both clouds).
destroy: aws-destroy gcp-destroy
