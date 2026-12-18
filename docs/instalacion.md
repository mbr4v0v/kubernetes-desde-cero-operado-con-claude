# Instalación en un clúster que ya existe

Agrega respaldos y alertas. Para crear el clúster desde cero, seguir el [manual](../manual/README.md).

Los comandos se ejecutan desde la carpeta principal de este repositorio, con `kubectl`, `helm` y `velero` instalados.

## 0. Antes de empezar

**Claves.** El repositorio solo trae plantillas. Estos comandos crean los archivos reales con una clave al azar; `.gitignore` evita subirlos:

```bash
cp respaldo/credentials-velero.example respaldo/credentials-velero
cp respaldo/seaweedfs-secret.example.yaml respaldo/seaweedfs-secret.yaml
CLAVE=$(openssl rand -hex 20)
sed -i "s/CAMBIAR_CLAVE/$CLAVE/" respaldo/credentials-velero respaldo/seaweedfs-secret.yaml
```

**Dirección.** `192.0.2.10` es de ejemplo y no funciona en una red real. Reemplazarla por la de un nodo propio:

```bash
grep -rl 192.0.2.10 . --exclude-dir=.git | xargs sed -i 's/192\.0\.2\.10/IP_DE_TU_NODO/g'
```

## 1. SeaweedFS

```bash
kubectl create namespace minio

kubectl apply -f respaldo/seaweedfs-secret.yaml
kubectl apply -f respaldo/seaweedfs.yaml
kubectl -n minio rollout status deploy/seaweedfs

# Bucket
kubectl -n minio exec deploy/seaweedfs -- sh -c \
  'echo "s3.bucket.create -name velero-backups" | weed shell -master=localhost:9333'
```

## 2. Velero

```bash
velero install \
  --provider aws \
  --plugins velero/velero-plugin-for-aws:v1.13.0 \
  --bucket velero-backups \
  --secret-file respaldo/credentials-velero \
  --use-volume-snapshots=false \
  --backup-location-config region=minio,s3ForcePathStyle="true",s3Url=http://minio.minio.svc.cluster.local:9000,publicUrl=http://192.0.2.10:31000 \
  --namespace velero

velero backup-location get    # debe decir Available
```

`publicUrl` es la dirección que usa el comando `velero`, desde fuera del clúster, para descargar los registros. Sin ella, `velero backup logs` falla, porque el nombre interno de `s3Url` solo existe dentro del clúster.

## 3. Prueba de respaldo y restauración

```bash
kubectl create ns nginx-test
kubectl -n nginx-test create deployment nginx --image=nginx:1.25
velero backup create prueba-seaweedfs --include-namespaces nginx-test --wait
kubectl delete ns nginx-test
velero restore create --from-backup prueba-seaweedfs --wait
kubectl -n nginx-test get pods
kubectl delete ns nginx-test
```

## 4. Accesos y alertas

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm upgrade --install prometheus prometheus-community/kube-prometheus-stack \
  --version 96.4.0 -n monitoring -f monitoreo/kube-prometheus-stack.yaml

# Después del chart, porque usan tipos de recurso que él instala
kubectl apply -f monitoreo/velero-podmonitor.yaml -f monitoreo/alertas.yaml
```

El archivo de valores es el completo (`helm get values`), así que conserva los NodePort. Para un cambio puntual, usar `--reuse-values`.
