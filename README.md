# Kubernetes desde cero, operado con Claude

Manual y archivos para montar un clúster de Kubernetes de laboratorio de cuatro nodos, con monitoreo, alertas y respaldos. Está pensado para personas que empiezan. Se instaló y documentó con ayuda de [Claude Code](https://code.claude.com/docs).

**Por dónde empezar**

- Desde cero: [manual completo](manual/README.md), con arquitectura, instalación, pruebas, operación y problemas resueltos.
- Con un clúster que ya funciona: [guía corta](docs/instalacion.md), que solo agrega respaldos y alertas.

> **Es una prueba de concepto para una red interna, no para producción.** Prometheus y Alertmanager no piden contraseña y el almacén S3 usa HTTP sin cifrar. No exponer estos puertos a internet.

Las direcciones 192.0.2.x, los nombres de las máquinas y los usuarios son de ejemplo. El [manual](manual/README.md#parte-iv-manual-de-instalación) trae un comando para reemplazar las direcciones en todos los archivos.

## Qué hace falta para la guía corta

El manual completo instala todo esto:

- Un clúster de Kubernetes funcionando. Este usa la versión 1.33.13.
- La StorageClass `local-path`, de [local-path-provisioner](https://github.com/rancher/local-path-provisioner).
- El namespace `monitoring` y en él un Secret `grafana-admin`, con las claves `admin-user` y `admin-password`.
- VictoriaMetrics en el namespace `monitoring`, con el Service `victoria-metrics` en el puerto 8428. Sin él, quitar `remoteWrite`, `additionalDataSources` y la primera regla de Grafana en `monitoreo/kube-prometheus-stack.yaml`, y la alerta `VictoriaMetricsCaido` en `monitoreo/alertas.yaml`.

## Componentes

| Componente | Versión | Namespace | Para qué |
|---|---|---|---|
| Kubernetes | 1.33.13 | `kube-system` | Coordina el clúster |
| Cilium y Hubble | 1.18.17 | `kube-system` | Red entre pods y registro de su tráfico |
| VictoriaMetrics | chart 0.53.0 | `monitoring` | Guarda las métricas 3 meses |
| x509-certificate-exporter | 4.2.6 | `monitoring` | Vigila el vencimiento de los certificados |
| SeaweedFS | 4.58 | `minio` | Almacén S3 de los respaldos, con un volumen de 20 Gi |
| Velero | v1.17.0, plugin AWS v1.13.0 | `velero` | Respaldo y restauración de aplicaciones |
| kube-prometheus-stack | chart 96.4.0 | `monitoring` | Prometheus, Grafana y Alertmanager, con alertas propias |

**Por qué SeaweedFS y no MinIO:** las imágenes de MinIO que se probaron ya no se pueden descargar sin cuenta (quay.io responde 401 y Docker Hub deniega el acceso). Se conservaron el namespace `minio`, sus Services y el bucket `velero-backups`, para que la configuración anterior siga sirviendo.

**Prueba:** se respaldó un namespace con nginx, se borró y se restauró. Ambos pasos terminaron en `Completed`, sin errores. Cubrió solo objetos de Kubernetes, no datos de volúmenes.

## Acceso

| Aplicación | Dirección en la red | Nota |
|---|---|---|
| Grafana | http://192.0.2.10:32000 | Usuario y contraseña del Secret `grafana-admin` |
| Prometheus | http://192.0.2.10:30090 | Sin autenticación |
| Alertmanager | http://192.0.2.10:30093 | Sin autenticación |
| S3 de SeaweedFS | http://192.0.2.10:31000 | Responde 403 sin credenciales, es lo esperado |

Sirve la IP de cualquier nodo. Velero no tiene dirección: se usa con su comando.

Prometheus y Alertmanager quedan abiertos a propósito: es una PoC en una red privada. Se probó limitar el origen con una política de Cilium y se quitó: en modo túnel, Cilium cambia la IP de origen y la política bloqueaba toda la red local.

Para ver los archivos de SeaweedFS en el navegador (http://localhost:8888):

```bash
kubectl -n minio port-forward deploy/seaweedfs 8888:8888
```

## Alertas

Solo se ven en las interfaces: Alertmanager no envía notificaciones fuera.

| Alerta | Origen | Se dispara cuando |
|---|---|---|
| `NodoNoResponde` | Prometheus | Un nodo lleva 5 min sin estar Ready |
| `DiscoSobre80` | Prometheus | Disco raíz sobre 80% durante 15 min |
| `CertificadoVenceEn30Dias`, `CertificadoVenceEn7Dias` | Prometheus | Un certificado está por vencer |
| `NodoCPUAlta` | Prometheus | CPU de un nodo sobre 90% durante 15 min |
| `NodoMemoriaAlta` | Prometheus | Memoria de un nodo sobre 85% durante 10 min |
| `PodReiniciosFrecuentes` | Prometheus | Más de 3 reinicios en 1 hora |
| `SeaweedFSCaido`, `VictoriaMetricsCaido`, `GrafanaCaido`, `VeleroCaido` | Prometheus | El servicio no responde durante 5 min |
| `VeleroBackupFallido` | Prometheus | Falla un respaldo, total o parcialmente |
| `VeleroSinBackupReciente` | Prometheus | Una programación lleva más de 25 h sin respaldo correcto |
| VictoriaMetrics no recibe datos | Grafana | Sin muestras nuevas durante 10 min |
| CPU o memoria del clúster sobre 80% | Grafana | Durante 15 min |
| Pods que no están Running | Grafana | Durante 15 min |

Dos detalles de la configuración de Grafana:

- No fijar un `uid` en la fuente de datos VictoriaMetrics ya creada: Grafana deja de arrancar con "data source not found".
- Las plantillas de Grafana dentro de los valores de Helm se escapan así: ``{{`{{ $values.A }}`}}``.

## Archivos

- [manual/](manual/README.md): manual completo con 12 diagramas
- [docs/instalacion.md](docs/instalacion.md): guía corta para un clúster que ya existe
- [docs/procedimientos.md](docs/procedimientos.md): máquinas clonadas, copia de etcd y actualizaciones
- [cilium/values.yaml](cilium/values.yaml): valores de Cilium
- [monitoreo/kube-prometheus-stack.yaml](monitoreo/kube-prometheus-stack.yaml): valores de Prometheus, Grafana y Alertmanager
- [monitoreo/victoria-metrics.yaml](monitoreo/victoria-metrics.yaml) y [monitoreo/volumenes.yaml](monitoreo/volumenes.yaml): VictoriaMetrics y sus volúmenes
- [monitoreo/x509-certificate-exporter.yaml](monitoreo/x509-certificate-exporter.yaml): vigilancia de certificados
- [monitoreo/velero-podmonitor.yaml](monitoreo/velero-podmonitor.yaml): lectura de las métricas de Velero
- [monitoreo/alertas-base.yaml](monitoreo/alertas-base.yaml) y [monitoreo/alertas.yaml](monitoreo/alertas.yaml): alertas de Prometheus
- [respaldo/seaweedfs.yaml](respaldo/seaweedfs.yaml): volumen, Deployment y Services de SeaweedFS
- [respaldo/seaweedfs-secret.example.yaml](respaldo/seaweedfs-secret.example.yaml) y [respaldo/credentials-velero.example](respaldo/credentials-velero.example): plantillas de las claves S3, sin valores reales
- [scripts/unir-worker.sh](scripts/unir-worker.sh), [scripts/accesos.sh](scripts/accesos.sh) y [scripts/grafana-clave.sh](scripts/grafana-clave.sh): unir un worker, abrir VictoriaMetrics en la red y ver la contraseña de Grafana

## Límites conocidos

- La instalación completa desde cero no se ha repetido de principio a fin; el manual indica qué partes se probaron.
- No hay respaldos programados; sin una programación, `VeleroSinBackupReciente` no actúa.
- Los respaldos se guardan en el mismo clúster, en el disco de un solo nodo.
- Velero guarda los objetos de Kubernetes, no los datos de los volúmenes.
- El puerto 31001 viene de la consola de MinIO y no responde.
