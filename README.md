# Hive + AlterNAT

Using OpenShift clusters created by [Hive](https://github.com/openshift/hive) in a VPC with NAT Instances created by [AlterNAT](https://github.com/chime/terraform-aws-alternat).

## Provisioning

### Deploy VPC and NAT Instances

```bash
cd alternat
terraform init
terraform plan
terraform apply
```

> [!IMPORTANT]  
> Make note of the subnet IDs as printed at the end of the deployment.

### Deploy the OpenShift clusters

> [!NOTE]  
> The Hive operator should be installed first on a running OpenShift cluster.  
> For testing, a cluster created by [CRC](https://crc.dev/docs/introducing/) should be fine.

> [!IMPORTANT]  
> Replace the \<placeholders\> in the YAML files with real values.  
> Use the subnet IDs from the Terraform output in the cluster-config files.

```bash
cd hive
oc apply -f pull-secret.yaml
oc patch hiveconfig hive --type=merge --patch '{"spec": {"globalPullSecretRef": {"name": "global-pull-secret"}}}'
oc apply -f 4.18-clusterimageset.yaml
oc create secret generic hive-aws-creds -n hive --from-literal=aws_access_key_id=<AWS_ACCESS_KEY_ID> --from-literal=aws_secret_access_key=<AWS_SECRET_ACCESS_KEY>
oc apply -f ssh-key-secret.yaml
oc apply -f cluster-config-01.yaml
oc apply -f cluster-config-02.yaml

# Start the cluster deployments
oc apply -f cluster-01.yaml
oc apply -f cluster-02.yaml
```

## Deprovisioning

### OpenShift clusters

```bash
oc delete -f cluster-01.yaml
oc delete -f cluster-02.yaml
```

### VPC and NAT Instances

```bash
terraform destroy
```