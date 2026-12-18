# Kubernetes desde cero, operado con Claude

> Las direcciones IP, los nombres de las máquinas, los usuarios y las fechas son de ejemplo. Los mensajes de error son reales, con esos datos cambiados.

- [Parte I. Definición del proyecto](#parte-i-definición-del-proyecto)
  - [1. Presentación](#1-presentación)
  - [2. Conceptos básicos](#2-conceptos-básicos)
- [Parte II. Claude integrado con Kubernetes](#parte-ii-claude-integrado-con-kubernetes)
  - [3. Qué es Claude Code y qué aporta](#3-qué-es-claude-code-y-qué-aporta)
  - [4. Trabajo seguro con Claude](#4-trabajo-seguro-con-claude)
  - [5. Método de trabajo diario](#5-método-de-trabajo-diario)
- [Parte III. Arquitectura](#parte-iii-arquitectura)
  - [6. Vista general](#6-vista-general)
  - [7. Arquitectura por capas](#7-arquitectura-por-capas)
  - [8. Decisiones y límites](#8-decisiones-y-límites)
- [Parte IV. Manual de instalación](#parte-iv-manual-de-instalación)
  - [9. Preparación de las máquinas](#9-preparación-de-las-máquinas)
  - [10. Clúster base en control1](#10-clúster-base-en-control1)
  - [11. Unión de los workers](#11-unión-de-los-workers)
  - [12. Almacenamiento: local-path-provisioner](#12-almacenamiento-local-path-provisioner)
  - [13. metrics-server](#13-metrics-server)
  - [14. Prometheus, Alertmanager y Grafana](#14-prometheus-alertmanager-y-grafana)
  - [15. VictoriaMetrics](#15-victoriametrics)
  - [16. Vigilancia de certificados](#16-vigilancia-de-certificados)
  - [17. SeaweedFS](#17-seaweedfs)
  - [18. Velero](#18-velero)
  - [19. Verificación final](#19-verificación-final)
- [Parte V. Manual de pruebas](#parte-v-manual-de-pruebas)
  - [20. Clúster](#20-clúster)
  - [21. Red](#21-red)
  - [22. Almacenamiento](#22-almacenamiento)
  - [23. metrics-server](#23-metrics-server)
  - [24. Prometheus](#24-prometheus)
  - [25. Alertmanager](#25-alertmanager)
  - [26. Grafana](#26-grafana)
  - [27. VictoriaMetrics](#27-victoriametrics)
  - [28. Certificados](#28-certificados)
  - [29. SeaweedFS](#29-seaweedfs)
  - [30. Velero](#30-velero)
  - [31. Fallos simulados](#31-fallos-simulados)
  - [32. Acta de pruebas](#32-acta-de-pruebas)
- [Parte VI. Monitoreo](#parte-vi-monitoreo)
  - [33. Qué se vigila y por qué](#33-qué-se-vigila-y-por-qué)
  - [34. Grafana para principiantes](#34-grafana-para-principiantes)
  - [35. Consultas básicas en Prometheus](#35-consultas-básicas-en-prometheus)
  - [36. Catálogo de alertas](#36-catálogo-de-alertas)
  - [37. Envío de avisos](#37-envío-de-avisos)
- [Parte VII. Observabilidad](#parte-vii-observabilidad)
  - [38. En qué se diferencia del monitoreo](#38-en-qué-se-diferencia-del-monitoreo)
  - [39. Los tres pilares](#39-los-tres-pilares)
  - [40. Tráfico de red con Hubble](#40-tráfico-de-red-con-hubble)
  - [41. Caso práctico: Grafana no arranca](#41-caso-práctico-grafana-no-arranca)
- [Parte VIII. Operación y mantenimiento](#parte-viii-operación-y-mantenimiento)
  - [42. Revisiones](#42-revisiones)
  - [43. Respaldos automáticos](#43-respaldos-automáticos)
  - [44. Actualizaciones](#44-actualizaciones)
  - [45. Renovación de certificados](#45-renovación-de-certificados)
  - [46. Problemas frecuentes](#46-problemas-frecuentes)
  - [47. Recuperación ante desastres](#47-recuperación-ante-desastres)
- [Parte IX. Registro de problemas](#parte-ix-registro-de-problemas)
  - [P1. Certificados vencidos](#p1-certificados-vencidos)
  - [P2. La imagen de MinIO no se puede descargar](#p2-la-imagen-de-minio-no-se-puede-descargar)
  - [P3. Responde en control1, pero no desde la red](#p3-responde-en-control1-pero-no-desde-la-red)
  - [P4. Helm rechaza una plantilla de Grafana](#p4-helm-rechaza-una-plantilla-de-grafana)
  - [P5. Grafana se reinicia sin parar](#p5-grafana-se-reinicia-sin-parar)
  - [P6. Máquinas clonadas con la misma identidad](#p6-máquinas-clonadas-con-la-misma-identidad)
  - [P7. Velero no muestra el detalle de los respaldos](#p7-velero-no-muestra-el-detalle-de-los-respaldos)
  - [P8. Los accesos automáticos no arrancan al encender](#p8-los-accesos-automáticos-no-arrancan-al-encender)
  - [Incidentes menores](#incidentes-menores)
- [Parte X. Mejoras futuras](#parte-x-mejoras-futuras)
  - [48. Acceso por nombre y HTTPS](#48-acceso-por-nombre-y-https)
  - [49. Seguridad](#49-seguridad)
  - [50. Almacenamiento y alta disponibilidad](#50-almacenamiento-y-alta-disponibilidad)
  - [51. Despliegue desde Git](#51-despliegue-desde-git)
- [Anexos](#anexos)
  - [A. Glosario ampliado](#a-glosario-ampliado)
  - [B. Comandos esenciales](#b-comandos-esenciales)
  - [C. Dónde está cada archivo](#c-dónde-está-cada-archivo)
  - [D. Plantillas](#d-plantillas)
  - [E. Bitácora](#e-bitácora)
  - [F. Documentación oficial](#f-documentación-oficial)

## Parte I. Definición del proyecto

Este proyecto monta un clúster de Kubernetes de cuatro máquinas, con monitoreo, alertas y respaldos, y usa a Claude como asistente para instalarlo, revisarlo y documentarlo. El manual permite repetirlo desde cero sin experiencia previa en Kubernetes.

### 1. Presentación

**Qué problema resuelve.** Instalar Kubernetes exige muchos pasos, y es fácil perder la cuenta de qué se hizo y por qué. Aquí cada paso tiene su comando, su resultado esperado y su prueba.

**Para quién es.** Personas que saben abrir una terminal y conectarse por SSH, pero que nunca administraron Kubernetes.

**Qué no es.** Es un laboratorio en una red privada, no un entorno de producción. Los límites están en el capítulo 8 y las mejoras, en la Parte X.

**Cómo leerlo:**

- Para entender: partes I, II y III.
- Para instalar: parte IV, en orden y sin saltar capítulos.
- Para comprobar: parte V, después de cada instalación.
- Para el día a día: partes VI, VIII y IX.

### 2. Conceptos básicos

Una **aplicación en contenedor** lleva dentro todo lo que necesita para funcionar, así que corre igual en cualquier máquina. **Kubernetes** reparte esos contenedores entre varias máquinas, los vigila y los vuelve a arrancar si fallan.

Sirve pensar en un restaurante: el encargado decide qué se cocina y dónde, y los cocineros lo preparan. Si un cocinero falta, el encargado pasa sus platos a otro.

| Término | Qué es | En el restaurante |
| --- | --- | --- |
| Clúster | El conjunto de máquinas que trabajan juntas | El restaurante completo |
| Nodo | Cada una de las máquinas | Una persona del equipo |
| Control plane | El nodo que decide y guarda el estado | El encargado |
| Worker | El nodo donde corren las aplicaciones | Un cocinero |
| Imagen | El paquete del que se crea un contenedor | La receta |
| Pod | La unidad mínima que corre: uno o más contenedores | Un plato en preparación |
| Deployment | La orden de mantener cierta cantidad de pods | «Siempre dos sopas listas» |
| Service | Una dirección fija para llegar a pods que cambian | La ventanilla de entrega |
| Namespace | Una división lógica para ordenar recursos | Una sección de la cocina |
| PVC | El pedido de espacio en disco de una aplicación | Pedir un estante |
| PV | El espacio en disco que se entrega | El estante asignado |
| StorageClass | La forma de crear ese espacio de manera automática | El proveedor de estantes |
| Secret | Una clave guardada aparte de la configuración | La caja fuerte |
| Taint | Una marca que impide que un nodo reciba pods comunes | «Solo personal autorizado» |

![La aplicación corre en un pod, y todo lo demás existe para sostenerlo](imagenes/conceptos.svg)

*Cómo encajan los conceptos básicos*

**Las tres herramientas que más se usan:**

- **`kubectl`** es el comando para hablar con el clúster: ver, crear y borrar recursos.
- **YAML** es el formato de los archivos que describen lo que se quiere tener. Los espacios al inicio de cada línea importan.
- **Helm** instala aplicaciones completas a partir de un paquete llamado *chart*. La configuración propia va en un archivo de valores.

## Parte II. Claude integrado con Kubernetes

Claude Code es un asistente que trabaja en la terminal: se le pide algo en español, propone o ejecuta los comandos y explica el resultado. En este proyecto corre en `control1`, la máquina que administra el clúster.

### 3. Qué es Claude Code y qué aporta

| Claude ayuda a | Una persona sigue a cargo de |
| --- | --- |
| Revisar el estado del clúster y explicarlo | Decidir qué se instala y cuándo |
| Escribir archivos YAML y comandos | Escribir las contraseñas de `sudo` |
| Leer logs y encontrar la causa de un fallo | Aprobar los cambios |
| Documentar y subir el trabajo a GitHub | Comprobar el resultado desde fuera |

**Cómo accede al clúster.** Usa los mismos comandos que una persona: `kubectl`, `helm`, `velero` y `git`. No hay una conexión especial: tiene los permisos del archivo `~/.kube/config` del usuario que lo abrió.

**Instalación y primer uso, en `control1`:**

```bash
curl -fsSL https://claude.ai/install.sh | bash
source ~/.bashrc
cd ~/laboratorio
claude
```

La primera vez pide iniciar sesión y confirmar que se confía en la carpeta. Una buena primera petición es: «revisa el estado del clúster, solo lectura».

### 4. Trabajo seguro con Claude

1. **Empezar mirando.** Pedir primero una revisión de solo lectura y después el cambio.
2. **Aprobar los cambios.** Leer cada comando que instala, modifica o borra antes de aceptarlo.
3. **Cuidar las claves.** No pegar contraseñas en el chat ni guardarlas en el repositorio. La de Grafana vive en un Secret del clúster.
4. **Comprobar desde otra máquina.** Un servicio que responde en `control1` puede estar bloqueado para el resto de la red. Ocurrió en este proyecto: es el problema P3 de la Parte IX.
5. **Guardar las decisiones.** Lo que se decide va al `README.md` o al `CLAUDE.md`, para no repetir la discusión.

![Claude mira y propone; tú apruebas antes de cada cambio](imagenes/trabajo-con-claude.svg)

*Reparto del trabajo entre tú y Claude*

**Mejora recomendada: acceso de solo lectura.** Claude usa los permisos de la persona que lo abre. Estos comandos crean una cuenta que puede ver aplicaciones, pero no cambiarlas ni leer Secrets. No se probaron en el laboratorio:

```bash
kubectl create serviceaccount claude-lectura -n kube-system
kubectl create clusterrolebinding claude-lectura \
  --clusterrole=view --serviceaccount=kube-system:claude-lectura
```

Falta además crear un kubeconfig que use esa cuenta.

### 5. Método de trabajo diario

Cada trabajo es una carpeta de un repositorio de GitHub, con los mismos archivos:

| Archivo | Para qué sirve |
| --- | --- |
| `README.md` | Estado, componentes, accesos y pendientes |
| `CLAUDE.md` | Reglas y datos fijos que Claude debe conocer |
| `TAREA.md` | Qué hay que hacer, escrito antes de empezar |
| `docs/` | Instalación, comandos ejecutados y pruebas |

**La rutina de cada día:**

1. Escribir en `TAREA.md` el objetivo y cómo se sabrá que está terminado.
2. Abrir Claude en la carpeta y pedir que lea la tarea.
3. Revisar el estado actual, solo lectura.
4. Hacer un cambio a la vez y probarlo antes del siguiente.
5. Actualizar el `README.md` con el resultado y los pendientes.
6. Subir el trabajo a GitHub.

**Para que la sesión rinda más:** usar `/clear` al cambiar de tema, `/compact` si el tema sigue y la conversación es larga, y `claude --resume` para retomar una sesión cerrada. Con `tmux` la terminal sigue viva aunque se corte la conexión SSH.

| En lugar de | Conviene pedir |
| --- | --- |
| «Revisa todo» | «Revisa los pods del namespace `velero` y sus últimos errores» |
| «Arregla Grafana» | «Grafana no abre desde mi PC en el puerto 32000. Busca la causa y no cambies nada todavía» |
| «Instala lo que falta» | «Instala Velero 1.17.0 con SeaweedFS y prueba un respaldo completo» |

## Parte III. Arquitectura

El clúster tiene un nodo que coordina y tres que ejecutan las aplicaciones. Son máquinas virtuales con Ubuntu 24.04 e IP fija en la red 192.0.2.0/24.

### 6. Vista general

![control1 coordina y tres workers ejecutan las aplicaciones](imagenes/arquitectura.svg)

*Arquitectura del clúster · 4 nodos*

Kubernetes decide en qué worker corre cada pod, así que el reparto puede cambiar. Los que usan disco local siempre vuelven al nodo donde están sus datos.

| Nodo | CPU | Memoria | Disco |
| --- | --- | --- | --- |
| control1 | 4 | 4.7 GB | 30 GB |
| worker1, worker2 y worker3 | 4 cada uno | 3.8 GB cada uno | 60 GB cada uno |

**Qué hay instalado.** Versiones usadas en el laboratorio:

| Componente | Versión | Namespace | Para qué sirve |
| --- | --- | --- | --- |
| Kubernetes | 1.33.13 | `kube-system` | Coordina todo el clúster |
| containerd | 2.4.3 | En cada nodo | Ejecuta los contenedores |
| Cilium y Hubble | 1.18.17 | `kube-system` | Red entre pods y registro de su tráfico |
| local-path-provisioner | 0.0.39 | `local-path-storage` | Crea volúmenes en el disco de los nodos |
| metrics-server | 0.9.0 (chart 3.14.0) | `kube-system` | Consumo actual, para `kubectl top` |
| kube-prometheus-stack | Chart 96.4.0 | `monitoring` | Prometheus, Alertmanager y Grafana 13.4.0 |
| VictoriaMetrics | 1.158.0 (chart 0.53.0) | `monitoring` | Guarda métricas por 3 meses |
| x509-certificate-exporter | 4.2.6 | `monitoring` | Vigila el vencimiento de certificados |
| SeaweedFS | 4.58 | `minio` | Almacén de archivos para los respaldos |
| Velero | 1.17.0 | `velero` | Respalda y restaura aplicaciones |

### 7. Arquitectura por capas

**Red.** Cilium conecta los pods de distintos nodos mediante un túnel y reemplaza a kube-proxy, la pieza habitual de Kubernetes. Hubble registra qué conexiones pasan y cuáles se bloquean.

**Almacenamiento.** Hay dos formas de crear volúmenes, y las dos guardan los datos en el disco de un solo nodo:

- `local-path` los crea solos cuando una aplicación los pide, y los borra con ella.
- `manual` usa volúmenes definidos a mano. Los datos se conservan aunque se borre el pedido.

**Monitoreo.** Prometheus consulta a cada componente y guarda las respuestas:

![Prometheus recoge las métricas y las reparte a tres destinos](imagenes/recorrido-metrica.svg)

*Recorrido de una métrica*

**Respaldos.** Velero lee los objetos desde la API de Kubernetes y los guarda en el bucket `velero-backups` de SeaweedFS. Hoy copia las definiciones (Deployments, Services, Secrets), pero no los datos de los volúmenes.

![Velero copia las definiciones; los datos todavía no](imagenes/respaldos.svg)

*Recorrido de un respaldo · qué se copia y qué no*

Al restaurar, el camino es el inverso: Velero lee el bucket y vuelve a crear los objetos en la API.

**Accesos.** Un *NodePort* abre un puerto fijo en todos los nodos, así que sirve la IP de cualquiera de ellos:

![Se entra por control1 y Cilium lleva hasta Grafana, en otro nodo](imagenes/visita-grafana.svg)

*Recorrido de una visita a Grafana*

| Aplicación | Dirección | Usuario |
| --- | --- | --- |
| Grafana | http://192.0.2.10:32000 | `admin`; la contraseña se ve con `scripts/grafana-clave.sh` |
| Prometheus | http://192.0.2.10:30090 | Sin usuario |
| Alertmanager | http://192.0.2.10:30093 | Sin usuario |
| SeaweedFS (S3) | http://192.0.2.10:31000 | Claves de `credentials-velero`; no es una página web |
| API de Kubernetes | https://192.0.2.10:6443 | Archivo `~/.kube/config` |

Velero y metrics-server no tienen dirección: se usan con los comandos `velero` y `kubectl top`. VictoriaMetrics abre en http://192.0.2.10:8428/vmui con un script que arranca al encender la máquina (problema P8).

### 8. Decisiones y límites

| Decisión | Motivo |
| --- | --- |
| `control1` no ejecuta aplicaciones | Tiene poca memoria libre y, si se satura, se detiene todo el clúster |
| Volúmenes en el disco de los nodos | Es lo más simple para un laboratorio |
| SeaweedFS en lugar de MinIO | Las imágenes públicas de MinIO que se probaron ya no se pueden descargar |
| Prometheus y Alertmanager abiertos a la red local | Es una demo privada y se pidió tenerlos siempre disponibles |
| Alertas solo en pantalla | Se eligió no enviar avisos fuera por ahora |

**Límites que hay que conocer:**

- Hay un solo control plane. Si `control1` falla, no se puede administrar el clúster.
- Si falla un worker, se pierden los datos guardados en su disco.
- Los respaldos están en worker1, dentro del mismo clúster que protegen.
- Prometheus y Alertmanager no piden contraseña.

## Parte IV. Manual de instalación

La instalación sigue un orden fijo: máquinas, clúster, almacenamiento, monitoreo y respaldos. Cada capítulo termina con el resultado esperado; si no aparece, hay que detenerse y consultar la Parte IX.

![Cada etapa necesita que la anterior funcione](imagenes/orden-instalacion.svg)

*Orden de instalación · 6 etapas*

**Antes de empezar:**

- Cuatro máquinas con Ubuntu 24.04, IP fija y el mismo usuario con `sudo` en todas.
- Los nombres `control1`, `worker1`, `worker2` y `worker3`. Los volúmenes del capítulo 15 los usan; con otros nombres hay que cambiar `monitoreo/volumenes.yaml`.
- Salvo que se indique otra cosa, los comandos se ejecutan en `control1`.

Descargar este repositorio en `control1`:

```bash
sudo apt update && sudo apt install -y git
git clone https://github.com/mbr4v0v/kubernetes-desde-cero-operado-con-claude ~/laboratorio
```

**Cambiar las direcciones.** Las 192.0.2.x son de ejemplo y no funcionan en una red real. Este comando las reemplaza en todos los archivos, incluido este manual:

```bash
cd ~/laboratorio
# Las IP propias, en este orden: control1 worker1 worker2 worker3
IPS=(IP_CONTROL1 IP_WORKER1 IP_WORKER2 IP_WORKER3)
for n in 0 1 2 3; do
  grep -rl --exclude-dir=.git "192\.0\.2\.1$n" . | xargs -r sed -i "s/192\.0\.2\.1$n/${IPS[$n]}/g"
done
```

**Qué se probó.** Los capítulos 11 a 18 se ejecutaron en el laboratorio. El clúster base se creó antes con otro script, y los capítulos 9 y 10 son su versión corregida: la configuración se validó, pero la instalación completa no se ha repetido desde cero. El capítulo 14 usa la configuración final de una sola vez; en el laboratorio se llegó a ella en varias actualizaciones.

### 9. Preparación de las máquinas

Estos pasos van en **las cuatro máquinas**. Kubernetes necesita la memoria de intercambio (*swap*) apagada y un programa que ejecute contenedores, containerd.

1. Dar a cada máquina su nombre. Si son clones, también un identificador propio. El procedimiento está en [docs/procedimientos.md](../docs/procedimientos.md).
2. Apagar la swap y preparar la red:

```bash
sudo swapoff -a
sudo sed -i -E '/\sswap\s/ s/^([^#])/#\1/' /etc/fstab
printf "overlay\nbr_netfilter\n" | sudo tee /etc/modules-load.d/k8s.conf
sudo modprobe -a overlay br_netfilter
printf "net.bridge.bridge-nf-call-iptables = 1\nnet.bridge.bridge-nf-call-ip6tables = 1\nnet.ipv4.ip_forward = 1\n" | sudo tee /etc/sysctl.d/k8s.conf
sudo sysctl --system
```

3. Instalar containerd:

```bash
sudo apt-get update && sudo apt-get install -y ca-certificates curl gpg
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu noble stable" | sudo tee /etc/apt/sources.list.d/docker.list
sudo apt-get update && sudo apt-get install -y containerd.io
containerd config default | sed "s/SystemdCgroup = false/SystemdCgroup = true/" | sudo tee /etc/containerd/config.toml >/dev/null
sudo systemctl enable containerd && sudo systemctl restart containerd
```

4. Instalar los programas de Kubernetes y fijar su versión:

```bash
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.33/deb/Release.key | sudo gpg --dearmor --yes -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.33/deb/ /" | sudo tee /etc/apt/sources.list.d/kubernetes.list
sudo apt-get update
sudo apt-get install -y kubeadm="1.33.13-*" kubelet="1.33.13-*" kubectl="1.33.13-*"
sudo apt-mark hold kubeadm kubelet kubectl
```

**Resultado esperado:** `swapon --show` no muestra nada, `systemctl is-active containerd` responde `active` y `kubeadm version -o short` responde `v1.33.13`.

### 10. Clúster base en `control1`

Aquí nace el clúster: `kubeadm` crea el control plane y Cilium le da red. Todo va **solo en `control1`**.

1. Guardar esta configuración como `kubeadm-config.yaml`. Omite kube-proxy porque Cilium hace su trabajo:

```yaml
apiVersion: kubeadm.k8s.io/v1beta4
kind: InitConfiguration
localAPIEndpoint:
  advertiseAddress: 192.0.2.10
  bindPort: 6443
skipPhases:
- addon/kube-proxy
---
apiVersion: kubeadm.k8s.io/v1beta4
kind: ClusterConfiguration
kubernetesVersion: v1.33.13
controlPlaneEndpoint: "192.0.2.10:6443"
networking:
  serviceSubnet: 10.96.0.0/12
  podSubnet: 10.244.0.0/16
---
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
cgroupDriver: systemd
```

2. Crear el clúster y dar acceso al usuario:

```bash
kubeadm config validate --config kubeadm-config.yaml
sudo kubeadm init --config kubeadm-config.yaml
mkdir -p ~/.kube
sudo cp /etc/kubernetes/admin.conf ~/.kube/config
sudo chown $(id -u):$(id -g) ~/.kube/config
chmod 600 ~/.kube/config
```

3. Instalar Helm y, con él, Cilium:

```bash
curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash
helm repo add cilium https://helm.cilium.io
helm install cilium cilium/cilium --version 1.18.17 -n kube-system \
  -f ~/laboratorio/cilium/values.yaml
kubectl -n kube-system rollout status ds/cilium --timeout=300s
```

4. Instalar el comando `cilium`, que sirve para revisar la red:

```bash
V=$(curl -fsSL https://raw.githubusercontent.com/cilium/cilium-cli/main/stable.txt)
curl -fsSLO https://github.com/cilium/cilium-cli/releases/download/$V/cilium-linux-amd64.tar.gz
sudo tar xzf cilium-linux-amd64.tar.gz -C /usr/local/bin
rm cilium-linux-amd64.tar.gz
cilium status
```

**Resultado esperado:** `kubectl get nodes` muestra `control1` en `Ready`. Antes de instalar Cilium aparece `NotReady`, y es normal: todavía no hay red.

### 11. Unión de los workers

Cada worker se une con un código temporal (*token*). Se hace de uno en uno, para detectar enseguida si alguno falla.

1. Crear una clave SSH y copiarla a cada worker:

```bash
ssh-keygen -t ed25519 -f ~/.ssh/k8s-lab -N ""
for ip in 192.0.2.11 192.0.2.12 192.0.2.13; do
  ssh-copy-id -i ~/.ssh/k8s-lab.pub $ip
done
```

2. Unir el primer worker. El script crea un token de 15 minutos, lo usa y lo borra:

```bash
bash ~/laboratorio/scripts/unir-worker.sh 192.0.2.11
kubectl wait --for=condition=Ready node/worker1 --timeout=300s
```

3. Repetir con 192.0.2.12 (`worker2`) y 192.0.2.13 (`worker3`).
4. Confirmar que `control1` no recibe aplicaciones:

```bash
kubectl describe node control1 | grep Taints
# Si responde <none>:
kubectl taint nodes control1 node-role.kubernetes.io/control-plane:NoSchedule
```

**Resultado esperado:** los cuatro nodos en `Ready` y `cilium status` con todo en `OK`.

### 12. Almacenamiento: local-path-provisioner

Permite que una aplicación pida disco y lo reciba sin intervención. Los datos quedan en `/opt/local-path-provisioner`, en el nodo donde arranca el pod.

```bash
kubectl apply -f https://raw.githubusercontent.com/rancher/local-path-provisioner/v0.0.39/deploy/local-path-storage.yaml
kubectl -n local-path-storage rollout status deploy/local-path-provisioner
kubectl get storageclass
```

**Resultado esperado:** aparece la StorageClass `local-path`.

### 13. metrics-server

Mide el consumo actual de CPU y memoria.

```bash
helm repo add metrics-server https://kubernetes-sigs.github.io/metrics-server/
helm install metrics-server metrics-server/metrics-server --version 3.14.0 \
  -n kube-system --set args={--kubelet-insecure-tls}
kubectl -n kube-system rollout status deploy/metrics-server
```

La opción `--kubelet-insecure-tls` omite la verificación de los certificados de los nodos. Es aceptable en un laboratorio, no en producción.

**Resultado esperado:** `kubectl top nodes` muestra los cuatro nodos. Puede tardar un minuto.

### 14. Prometheus, Alertmanager y Grafana

Un solo chart instala las tres aplicaciones y sus alertas de fábrica.

1. Crear el namespace y una contraseña al azar para Grafana, que queda solo en el clúster:

```bash
kubectl create namespace monitoring
kubectl -n monitoring create secret generic grafana-admin \
  --from-literal=admin-user=admin \
  --from-literal=admin-password="$(openssl rand -base64 24)"
```

2. Instalar el stack con la configuración del proyecto:

```bash
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm install prometheus prometheus-community/kube-prometheus-stack --version 96.4.0 \
  -n monitoring -f ~/laboratorio/monitoreo/kube-prometheus-stack.yaml \
  --wait --timeout 10m
```

3. Agregar las alertas propias:

```bash
kubectl apply -f ~/laboratorio/monitoreo/alertas-base.yaml
kubectl apply -f ~/laboratorio/monitoreo/alertas.yaml
```

4. Ver la contraseña de Grafana cuando haga falta:

```bash
kubectl -n monitoring get secret grafana-admin -o jsonpath='{.data.admin-password}' | base64 -d; echo
```

**Resultado esperado:** Grafana, Prometheus y Alertmanager abren desde otra máquina en los puertos 32000, 30090 y 30093. Algunas alertas se activan hasta completar los capítulos siguientes, porque vigilan servicios que aún no existen.

### 15. VictoriaMetrics

Guarda una copia de las métricas durante 3 meses; Prometheus solo conserva 15 días. El primer archivo crea sus volúmenes a mano y también el pod `prueba-volumen`, que se usa en la Parte V.

```bash
kubectl apply -f ~/laboratorio/monitoreo/volumenes.yaml
helm repo add vm https://victoriametrics.github.io/helm-charts/
helm install victoria-metrics vm/victoria-metrics-single --version 0.53.0 \
  -n monitoring -f ~/laboratorio/monitoreo/victoria-metrics.yaml --wait
```

**Resultado esperado:** `kubectl -n monitoring get pvc victoria-metrics` muestra `Bound`. El envío desde Prometheus ya está incluido en la configuración del capítulo 14.

Para abrir VictoriaMetrics desde la red, el script `accesos.sh` se programa para cada encendido de `control1`. La IP está escrita dentro del script:

```bash
A=~/laboratorio/scripts/accesos.sh
(crontab -l 2>/dev/null; echo "@reboot sleep 60; $A") | crontab -
nohup $A >/dev/null 2>&1 &
```

### 16. Vigilancia de certificados

Los certificados internos de Kubernetes vencen al año y, sin ellos, el clúster se detiene. Este componente publica cuántos días les quedan.

```bash
helm repo add enix https://charts.enix.io
helm install x509-certificate-exporter enix/x509-certificate-exporter --version 4.2.6 \
  -n monitoring -f ~/laboratorio/monitoreo/x509-certificate-exporter.yaml --wait
```

**Resultado esperado:** dos pods en `Running`, uno en `control1` y otro en un worker.

### 17. SeaweedFS

Es el almacén donde Velero deja los respaldos. Habla el protocolo S3, el mismo del almacenamiento de Amazon. Usa el namespace `minio` porque reemplazó a esa aplicación.

El repositorio solo trae plantillas de las claves. Los primeros comandos crean los archivos reales con una clave al azar, la misma en los dos; `.gitignore` evita subirlos.

```bash
cd ~/laboratorio
cp respaldo/credentials-velero.example respaldo/credentials-velero
cp respaldo/seaweedfs-secret.example.yaml respaldo/seaweedfs-secret.yaml
CLAVE=$(openssl rand -hex 20)
sed -i "s/CAMBIAR_CLAVE/$CLAVE/" respaldo/credentials-velero respaldo/seaweedfs-secret.yaml

kubectl create namespace minio
kubectl apply -f respaldo/seaweedfs-secret.yaml
kubectl apply -f respaldo/seaweedfs.yaml
kubectl -n minio rollout status deploy/seaweedfs
kubectl -n minio exec deploy/seaweedfs -- sh -c \
  'echo "s3.bucket.create -name velero-backups" | weed shell -master=localhost:9333'
```

**Resultado esperado:** el último comando responde `created bucket velero-backups`.

### 18. Velero

Respalda y restaura aplicaciones. Primero se instala su comando y después el servicio en el clúster:

```bash
cd ~
curl -fsSLO https://github.com/vmware-tanzu/velero/releases/download/v1.17.0/velero-v1.17.0-linux-amd64.tar.gz
tar xzf velero-v1.17.0-linux-amd64.tar.gz
sudo install velero-v1.17.0-linux-amd64/velero /usr/local/bin/velero

cd ~/laboratorio
velero install \
  --provider aws \
  --plugins velero/velero-plugin-for-aws:v1.13.0 \
  --bucket velero-backups \
  --secret-file respaldo/credentials-velero \
  --use-volume-snapshots=false \
  --backup-location-config region=minio,s3ForcePathStyle="true",s3Url=http://minio.minio.svc.cluster.local:9000,publicUrl=http://192.0.2.10:31000 \
  --namespace velero
kubectl apply -f monitoreo/velero-podmonitor.yaml
```

El plugin dice «aws» porque SeaweedFS imita a Amazon S3. No se usa ninguna cuenta de Amazon.

**Resultado esperado:** `velero backup-location get` muestra `Available` en menos de un minuto.

### 19. Verificación final

- [ ] Los cuatro nodos están en `Ready`
- [ ] `kubectl get pods -A | grep -v Running` solo muestra el encabezado
- [ ] `cilium status` está en `OK`
- [ ] Todos los PVC están en `Bound`
- [ ] Grafana, Prometheus y Alertmanager abren **desde otra máquina**
- [ ] La única alerta activa es `Watchdog`
- [ ] Velero completó un respaldo y una restauración de prueba

**Cómo deshacer un componente.** Estos comandos borran la aplicación. Conviene revisar antes qué datos se pierden:

| Componente | Comando | Qué pasa con los datos |
| --- | --- | --- |
| Monitoreo | `helm uninstall prometheus -n monitoring` | Los PVC de Prometheus y Alertmanager quedan; el de Grafana se borra |
| VictoriaMetrics | `helm uninstall victoria-metrics -n monitoring` | Se conservan en worker3 |
| Certificados | `helm uninstall x509-certificate-exporter -n monitoring` | No guarda datos |
| metrics-server | `helm uninstall metrics-server -n kube-system` | No guarda datos |
| Velero | `velero uninstall` | Los respaldos siguen en SeaweedFS |
| SeaweedFS | `kubectl delete namespace minio` | **Se borran todos los respaldos** |

## Parte V. Manual de pruebas

Cada servicio tiene una prueba corta que se puede repetir en cualquier momento. Las pruebas 20 a 29 solo leen información, salvo la alerta de ejemplo del capítulo 25. Las de los capítulos 30 y 31 crean, borran o apagan cosas.

Varias usan el pod `prueba-volumen`, que corre en worker1 y sirve para probar desde dentro del clúster.

### 20. Clúster

Comprueba que los nodos y los pods están sanos.

```bash
kubectl get nodes
kubectl get pods -A | grep -v Running
```

- **Esperado:** cuatro nodos en `Ready` y, en el segundo comando, solo el encabezado.
- **Si falla:** `kubectl describe node NOMBRE` muestra la causa al final, en *Conditions* y *Events*.

### 21. Red

Comprueba los nombres internos, la conexión entre nodos y los bloqueos.

```bash
# Nombres internos (DNS)
kubectl exec deploy/prueba-volumen -- nslookup kubernetes.default.svc.cluster.local

# De worker1 a Grafana, en worker3
kubectl exec deploy/prueba-volumen -- wget -qO- -T5 http://prometheus-grafana.monitoring/api/health

# Conexiones bloqueadas hace poco, en uno de los nodos
kubectl -n kube-system exec ds/cilium -c cilium-agent -- hubble observe --verdict DROPPED --last 5
```

- **Esperado:** el DNS responde `10.96.0.1`, Grafana responde `"database": "ok"` y no hay conexiones `DROPPED`.
- **Si falla:** revisar `cilium status` y el problema P3.

### 22. Almacenamiento

Comprueba que los volúmenes existen y siguen escribiendo.

```bash
kubectl get pvc -A
kubectl exec deploy/prueba-volumen -- tail -2 /datos/registro.txt
```

- **Esperado:** todos los PVC en `Bound` y dos líneas con fecha de los últimos minutos.
- **Si falla:** un PVC en `Pending` suele indicar que ningún pod lo usa todavía o que falta la StorageClass.

### 23. metrics-server

```bash
kubectl top nodes
```

- **Esperado:** CPU y memoria de los cuatro nodos.
- **Si falla:** `kubectl -n kube-system logs deploy/metrics-server`.

### 24. Prometheus

Cuenta cuántos puntos de medición responden.

```bash
curl -s http://192.0.2.10:30090/api/v1/targets | grep -o '"health":"[a-z]*"' | sort | uniq -c
```

- **Esperado:** una sola línea, con `"health":"up"`.
- **Si falla:** abrir http://192.0.2.10:30090/targets, que muestra el error de cada uno.

### 25. Alertmanager

La alerta `Watchdog` está siempre activa a propósito: si desaparece, el sistema de alertas no funciona.

```bash
curl -s http://192.0.2.10:30093/api/v2/alerts | grep -o '"alertname":"[A-Za-z0-9]*"'
```

- **Esperado:** `Watchdog` y ninguna otra.

Para ver llegar una alerta, se puede enviar una de ejemplo. Aparece en la página y desaparece sola a los pocos minutos:

```bash
curl -X POST http://192.0.2.10:30093/api/v2/alerts \
  -H 'Content-Type: application/json' \
  -d '[{"labels":{"alertname":"PruebaManual","severity":"info"}}]'
```

### 26. Grafana

```bash
curl -s http://192.0.2.10:32000/api/health
```

- **Esperado:** `"database": "ok"`. Desde el navegador, entrar con `admin` y abrir un panel con datos.
- **Si falla:** `kubectl -n monitoring logs deploy/prometheus-grafana -c grafana --tail=30`.

### 27. VictoriaMetrics

Compara el mismo conteo en los dos sistemas.

```bash
kubectl exec deploy/prueba-volumen -- wget -qO- 'http://victoria-metrics.monitoring:8428/api/v1/query?query=count(up)'
curl -s 'http://192.0.2.10:30090/api/v1/query?query=count(up)'
```

- **Esperado:** el último número es el mismo en las dos respuestas.

### 28. Certificados

En la página de Prometheus, ejecutar esta consulta, que da los días que faltan para el primer vencimiento:

```
min((x509_cert_not_after - time()) / 86400)
```

- **Esperado:** más de 30.
- **Si falla:** renovar, como en el capítulo 45.

### 29. SeaweedFS

```bash
curl -s -o /dev/null -w "%{http_code}\n" http://192.0.2.10:31000
kubectl -n minio exec deploy/seaweedfs -- sh -c \
  'echo "fs.ls /buckets/velero-backups/backups" | weed shell -master=localhost:9333'
```

- **Esperado:** `403`, que significa «funciona, pero pide clave», y la lista de respaldos guardados.
- **Si falla:** `kubectl -n minio get pods` y `kubectl -n minio logs deploy/seaweedfs --tail=30`.

### 30. Velero

La prueba que importa no es respaldar, sino recuperar. Crea una aplicación, la respalda, la borra y la restaura.

```bash
B=prueba-$(date +%Y%m%d-%H%M)
kubectl create ns nginx-test
kubectl -n nginx-test create deployment nginx --image=nginx:1.25
kubectl -n nginx-test wait --for=condition=available deploy/nginx --timeout=120s
velero backup create $B --include-namespaces nginx-test --wait
kubectl delete ns nginx-test
velero restore create --from-backup $B --wait
kubectl -n nginx-test get pods
kubectl delete ns nginx-test
```

- **Esperado:** las dos operaciones terminan en `Completed` y el pod `nginx` vuelve a `Running`.
- **Si falla:** `kubectl -n velero logs deploy/velero --tail=50`.

### 31. Fallos simulados

Enseñan cómo se comporta el clúster cuando algo se rompe. Conviene hacerlos con un respaldo reciente y fuera del horario de uso.

| Fallo | Cómo provocarlo | Qué debe ocurrir |
| --- | --- | --- |
| Se cae un pod | `kubectl delete pod -l app=prueba-volumen` | Kubernetes crea otro y `registro.txt` conserva las líneas anteriores |
| Se apaga un worker | `sudo shutdown now` en worker3 | El nodo pasa a `NotReady` y la alerta `NodoNoResponde` se activa a los 5 minutos. Grafana y VictoriaMetrics no vuelven hasta encenderlo |
| Se reinicia todo | Apagar y encender las cuatro máquinas | Todos los pods vuelven a `Running` sin intervención |

### 32. Acta de pruebas

| Prueba | Resultado obtenido | Estado |
| --- | --- | --- |
| 20. Clúster | 4 nodos en `Ready`, 33 pods en `Running` | Aprobada |
| 21. Red | DNS `10.96.0.1`, Grafana responde desde otro nodo, sin bloqueos | Aprobada |
| 22. Almacenamiento | 6 PVC en `Bound`, última línea escrita hace menos de un minuto | Aprobada |
| 23. metrics-server | Responden los 4 nodos | Aprobada |
| 24. Prometheus | 30 de 30 puntos en `up` | Aprobada |
| 25. Alerta de ejemplo | Sin ejecutar; `Watchdog` sí está activa y es la única | Pendiente |
| 26. Grafana | Base de datos `ok`, versión 13.4.0 | Aprobada |
| 27. VictoriaMetrics | 30 en los dos sistemas | Aprobada |
| 28. Certificados | Más de 300 días para el primer vencimiento | Aprobada |
| 29. SeaweedFS | `403` y un respaldo guardado | Aprobada |
| 30. Velero | Respaldo y restauración en `Completed`, 0 errores | Aprobada |
| 31. Caída de un pod | Sin ejecutar | Pendiente |
| 31. Caída de un worker | Sin ejecutar | Pendiente |
| 31. Reinicio completo | Todos los pods volvieron al encender las máquinas | Aprobada |

La restauración dejó 2 avisos inofensivos: dos objetos que Kubernetes crea solo ya existían. Las pruebas de acceso se hicieron desde `control1`; falta repetirlas desde otra máquina de la red.

## Parte VI. Monitoreo

El monitoreo responde una pregunta: ¿está todo funcionando? Aquí lo hacen tres aplicaciones: Prometheus mide, Grafana muestra y Alertmanager reúne los avisos.

### 33. Qué se vigila y por qué

| Qué | Por qué importa |
| --- | --- |
| Nodos: CPU, memoria y disco | Un nodo lleno deja de aceptar pods o los expulsa |
| Pods: estado y reinicios | Un pod que se reinicia mucho tiene un error que todavía no es una caída |
| Certificados: días restantes | Ya vencieron una vez y detuvieron el clúster (problema P1) |
| Respaldos: resultado y antigüedad | Un respaldo que falla en silencio se descubre cuando ya es tarde |
| El propio monitoreo | Si no mide, tampoco avisa |

### 34. Grafana para principiantes

1. Abrir http://192.0.2.10:32000 y entrar con `admin`.
2. En el menú **Dashboards** están los paneles que vienen instalados.
3. Empezar por *Kubernetes / Compute Resources / Cluster*, que resume CPU y memoria.
4. Seguir con *Node Exporter / Nodes*, que muestra una máquina a la vez.
5. Elegir el período arriba a la derecha. «Last 1 hour» sirve para un problema actual y «Last 7 days», para ver tendencias.

Para leer un gráfico importa más el cambio que el número: una línea que sube sin bajar durante días merece atención, aunque todavía esté lejos del límite.

### 35. Consultas básicas en Prometheus

Se escriben en http://192.0.2.10:30090 y se ejecutan con *Execute*.

| Pregunta | Consulta |
| --- | --- |
| ¿Qué componentes no responden? | `up == 0` |
| ¿Cuánta memoria usa cada nodo, en %? | `(1 - node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes) * 100` |
| ¿Cuánta CPU usa cada nodo, en %? | `(1 - avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m]))) * 100` |
| ¿Qué contenedores se reiniciaron en la última hora? | `increase(kube_pod_container_status_restarts_total[1h]) > 0` |
| ¿Cuántos días le quedan a cada certificado? | `sort((x509_cert_not_after - time()) / 86400)` |

Una respuesta vacía en la primera o en la cuarta es buena noticia: nada cumple la condición.

### 36. Catálogo de alertas

Hay 13 alertas propias en Prometheus y 4 en Grafana, además de unas 150 que trae el chart. Las alertas **críticas** piden actuar ya; las de **advertencia**, revisar en el día.

![Una alerta espera, se activa y llega a Alertmanager](imagenes/alertas.svg)

*Recorrido de una alerta · ejemplo con la memoria de un nodo*

La espera evita avisos por picos de pocos segundos. Si el valor baja antes de tiempo, la alerta vuelve a normal sin avisar.

| Alerta | Cuándo se activa | Nivel | Qué hacer primero |
| --- | --- | --- | --- |
| `NodoNoResponde` | Un nodo lleva 5 min sin estar `Ready` | Crítica | Comprobar que la máquina esté encendida |
| `CertificadoVenceEn7Dias` | Quedan menos de 7 días | Crítica | Renovar hoy (capítulo 45) |
| `SeaweedFSCaido` | El almacén lleva 5 min caído | Crítica | `kubectl -n minio get pods` |
| `VictoriaMetricsCaido` | No responde en 5 min | Crítica | `kubectl -n monitoring get pods` |
| `VeleroCaido` | No responde en 5 min | Crítica | `kubectl -n velero logs deploy/velero` |
| VictoriaMetrics no recibe datos (Grafana) | 10 min sin datos nuevos | Crítica | Revisar Prometheus y VictoriaMetrics |
| `NodoCPUAlta` | Más de 90% durante 15 min | Advertencia | `kubectl top pods -A --sort-by=cpu` |
| `NodoMemoriaAlta` | Más de 85% durante 10 min | Advertencia | `kubectl top pods -A --sort-by=memory` |
| `DiscoSobre80` | Disco sobre 80% durante 15 min | Advertencia | Borrar imágenes sin uso: `sudo crictl rmi --prune` |
| `PodReiniciosFrecuentes` | Más de 3 reinicios en 1 hora | Advertencia | `kubectl logs POD --previous` |
| `GrafanaCaido` | No responde en 5 min | Advertencia | Leer los logs de Grafana |
| `CertificadoVenceEn30Dias` | Quedan menos de 30 días | Advertencia | Planificar la renovación |
| `VeleroBackupFallido` | Falló un respaldo en la última hora | Advertencia | `velero backup get` |
| `VeleroSinBackupReciente` | Una programación lleva 25 h sin respaldo correcto | Advertencia | `velero schedule get` |
| CPU o memoria del clúster (Grafana) | Más de 80% durante 15 min | Advertencia | Buscar qué aplicación creció |
| Pods que no están Running (Grafana) | Más de 15 min así | Advertencia | `kubectl describe pod POD` |

### 37. Envío de avisos

Hoy las alertas solo se ven en la página de Alertmanager, así que alguien tiene que mirarla. Para recibirlas hay que elegir un canal (correo, Telegram o Slack) y agregarlo como *receiver* en el archivo `kube-prometheus-stack.yaml`. La clave del canal debe ir en un Secret.

## Parte VII. Observabilidad

Hoy el clúster tiene uno de los tres pilares de la observabilidad, las métricas. Los logs se leen a mano y las trazas no existen todavía.

### 38. En qué se diferencia del monitoreo

El monitoreo avisa **que** algo falla. La observabilidad permite averiguar **por qué**, incluso ante un fallo que nadie había previsto.

Es como un automóvil: la luz del tablero avisa del problema y el diagnóstico del taller encuentra la pieza.

### 39. Los tres pilares

| Pilar | Qué responde | Hoy | Propuesta |
| --- | --- | --- | --- |
| Métricas | Cuánto y desde cuándo | Prometheus, VictoriaMetrics y Grafana | Agregar las métricas de Cilium y Hubble |
| Logs | Qué dijo la aplicación al fallar | `kubectl logs`, pod por pod | [VictoriaLogs](https://docs.victoriametrics.com/victorialogs/) o [Loki](https://grafana.com/docs/loki/latest/) |
| Trazas | Por dónde pasó una petición y en qué paso se demoró | No hay | [OpenTelemetry](https://opentelemetry.io/docs/) con Tempo o Jaeger |

![Hoy solo el camino de las métricas está completo](imagenes/observabilidad.svg)

*Observabilidad · lo instalado y lo propuesto*

**Orden recomendado:** primero los logs, con VictoriaLogs, porque es de la misma familia que VictoriaMetrics. Las trazas solo aportan cuando haya aplicaciones propias con varios servicios que se llaman entre sí.

**Por qué hacen falta logs centralizados.** `kubectl logs` solo muestra el contenedor actual y el anterior. Cuando el pod se borra, sus mensajes se pierden. Un almacén central los conserva y permite buscar en todos a la vez.

### 40. Tráfico de red con Hubble

Hubble ya registra el tráfico y se consulta por comandos, como en la prueba 21. Su página web está desactivada. Para tenerla hay que cambiar `hubble.ui.enabled` a `true` en `cilium/values.yaml` y actualizar Cilium con ese archivo. No se ha probado en este clúster.

### 41. Caso práctico: Grafana no arranca

Ocurrió al actualizar las alertas. Muestra cómo cada fuente aporta una parte de la respuesta:

1. **La métrica avisó.** Se activaron `TargetDown` y `PodReiniciosFrecuentes` para Grafana. Se sabía qué fallaba, pero no la causa.
2. **Los eventos ubicaron el fallo.** `kubectl get events -n monitoring` mostró que el contenedor `grafana` se reiniciaba una y otra vez.
3. **El log dio la causa.** `kubectl logs` terminaba en `data source not found`: la nueva configuración cambiaba el identificador de una fuente de datos.
4. **El cambio reciente dio la solución.** Se corrigió ese identificador y Grafana arrancó.

El detalle está en el problema P5. Con logs centralizados, los pasos 2 y 3 habrían sido una sola búsqueda en Grafana.

## Parte VIII. Operación y mantenimiento

Mantener el clúster sano pide unos minutos al día y una revisión más larga al mes. Lo más urgente que falta es programar los respaldos.

### 42. Revisiones

| Frecuencia | Qué revisar | Cómo |
| --- | --- | --- |
| Diaria | Nodos, pods y alertas | Pruebas 20 y 25 |
| Diaria | Último respaldo | `velero backup get` |
| Semanal | Disco y memoria de los nodos | `kubectl top nodes` y Grafana |
| Semanal | Restaurar un respaldo de prueba | Prueba 30 |
| Mensual | Certificados | Prueba 28 |
| Mensual | Versiones nuevas y actualizaciones de Ubuntu | `helm repo update` y `apt list --upgradable` |

### 43. Respaldos automáticos

El laboratorio no tiene ninguno programado. Este comando crea uno diario que se conserva 7 días:

```bash
velero schedule create diario --schedule="0 16 * * *" --ttl 168h
velero schedule get
```

La hora está en UTC. Conviene elegir una en la que las máquinas estén encendidas.

**Los datos de los volúmenes quedan fuera.** Velero puede copiar archivos con su *node agent*, pero [no admite volúmenes de tipo `hostPath`](https://velero.io/docs/v1.17/file-system-backup/), y hoy los seis volúmenes del clúster son de ese tipo. Para respaldarlos hay que cambiar antes el tipo de almacenamiento (capítulo 50).

**Copia fuera del clúster.** Los respaldos viven en el disco de worker1. Falta enviar una copia a otra máquina o a un servicio externo.

### 44. Actualizaciones

1. Hacer un respaldo de etcd y de la máquina virtual.
2. Leer las notas de la versión nueva.
3. Subir Cilium primero y Kubernetes después, sin saltar versiones menores.
4. Actualizar los workers de uno en uno.
5. Repetir las pruebas de la Parte V.

El plan del laboratorio lleva Cilium a 1.19.11 y 1.20.5, y Kubernetes a 1.34.13, 1.35.12 y 1.36.8. Los comandos están en [docs/procedimientos.md](../docs/procedimientos.md).

### 45. Renovación de certificados

Los certificados del clúster duran un año. Se renuevan al actualizar Kubernetes o con estos comandos, en `control1`:

```bash
sudo kubeadm certs check-expiration
sudo cp -a /etc/kubernetes /etc/kubernetes.bak-$(date +%F)
sudo kubeadm certs renew all
sudo reboot

# Al volver, actualizar el acceso del usuario
sudo cp /etc/kubernetes/admin.conf ~/.kube/config
sudo chown $(id -u):$(id -g) ~/.kube/config
```

El reinicio hace que el control plane use los certificados nuevos. Una tarea programada que solo los renueve no basta: sin reinicio se siguen usando los anteriores.

### 46. Problemas frecuentes

Ante cualquier fallo, estos cuatro comandos dan casi siempre la primera pista:

```bash
kubectl get pods -A | grep -v Running
kubectl -n NAMESPACE describe pod POD
kubectl -n NAMESPACE logs POD --previous
kubectl get events -A --sort-by=.lastTimestamp | tail -20
```

![Cuatro preguntas, en orden, ubican el fallo](imagenes/diagnostico.svg)

*Qué revisar cuando una aplicación no abre*

| Lo que se ve | Qué significa | Por dónde empezar |
| --- | --- | --- |
| `ImagePullBackOff` | No se puede descargar la imagen | Nombre, versión y acceso a la imagen (P2) |
| `CrashLoopBackOff` | El contenedor arranca y se cae | `logs --previous` (P5) |
| `Pending` | Ningún nodo puede recibir el pod o falta su volumen | `describe pod`, sección *Events* |
| `NotReady` en un nodo | El nodo no se comunica | Máquina encendida, `systemctl status kubelet` |
| Funciona en `control1` y no desde otra máquina | Un filtro de red lo bloquea | Hubble (P3) |
| `connection refused` en el puerto 6443 | La API no está arriba | `systemctl status kubelet` y certificados (P1) |

### 47. Recuperación ante desastres

Esta tabla resume qué se puede recuperar hoy. La recuperación de etcd no se ha ensayado.

| Qué se pierde | Cómo se recupera | Qué no vuelve |
| --- | --- | --- |
| Una aplicación borrada | Restaurar con Velero, si hay un respaldo | Los datos de sus volúmenes |
| worker2 o worker3 | Crear la máquina y unirla (capítulo 11) | Las métricas guardadas en su disco |
| worker1 | Igual que el anterior | **Todos los respaldos de Velero** |
| `control1` | Copia de la máquina virtual o de etcd | Lo ocurrido desde esa copia |

## Parte IX. Registro de problemas

Los ocho problemas principales están resueltos. Los mensajes son reales, recortados donde aparece «…» y con direcciones, nombres y fechas cambiados.

| N.º | Problema | Estado |
| --- | --- | --- |
| P1 | Certificados vencidos: el clúster dejó de funcionar | Resuelto |
| P2 | La imagen de MinIO no se puede descargar | Resuelto |
| P3 | Los servicios responden en `control1`, pero no desde la red | Resuelto |
| P4 | Helm rechaza una plantilla de Grafana | Resuelto |
| P5 | Grafana se reinicia sin parar | Resuelto |
| P6 | Máquinas clonadas con la misma identidad | Resuelto |
| P7 | Velero no muestra el detalle de los respaldos | Resuelto |
| P8 | Los accesos automáticos no arrancan al encender | Resuelto |

### P1. Certificados vencidos

- **Síntoma:** el clúster dejó de funcionar al cumplir un año.
- **Causa:** los certificados de kubeadm duran un año y nadie los había renovado. También vencieron los de Hubble, así que `hubble-relay` siguió fallando después de recuperar el clúster.
- **Registro:** no se guardaron los mensajes de error. Estos son los comandos que lo arreglaron:

```bash
sudo kubeadm certs check-expiration
sudo cp -a /etc/kubernetes /etc/kubernetes.bak-$(date +%F)
sudo kubeadm certs renew all

# kubelet.conf no se renueva con el comando anterior: se creó de nuevo
sudo mv /etc/kubernetes/kubelet.conf /etc/kubernetes/kubelet.conf.old
sudo rm -f /var/lib/kubelet/pki/kubelet-client*
sudo kubeadm init phase kubeconfig kubelet --node-name control1 --apiserver-advertise-address 192.0.2.10
sudo systemctl restart kubelet

# Hubble: borrar sus certificados y dejar que Helm cree otros, válidos por 3 años
kubectl -n kube-system delete secret hubble-server-certs hubble-relay-client-certs
helm -n kube-system upgrade cilium cilium/cilium --version 1.18.2 --reuse-values
kubectl -n kube-system rollout restart ds/cilium deploy/hubble-relay
```

- **Para que no se repita:** x509-certificate-exporter avisa a los 30 y a los 7 días. Los certificados nuevos duran un año en Kubernetes y tres en Hubble.

### P2. La imagen de MinIO no se puede descargar

- **Síntoma:** el pod de MinIO quedó en `ImagePullBackOff`.

```
Failed to pull image "quay.io/minio/minio:RELEASE.2024-01-05T22-17-24Z": …
  unexpected status from HEAD request to https://quay.io/v2/minio/minio/manifests/…: 401 Unauthorized

Failed to pull image "docker.io/minio/minio:RELEASE.2025-04-22T22-12-26Z": …
  pull access denied, repository does not exist or may require authorization
```

- **Causa:** los dos registros públicos niegan el acceso a esas imágenes sin una cuenta autorizada.
- **Solución:** usar SeaweedFS, que también habla S3. Conserva el nombre del servicio, las claves y el bucket, así que la configuración de Velero no cambió.
- **Mejora de paso:** el script anterior guardaba los respaldos en una carpeta temporal y se perdían al recrear el pod. Ahora usan un volumen de 20 Gi.
- **Lección:** una imagen pública puede dejar de serlo. Conviene guardar una copia de las que son importantes.

### P3. Responde en `control1`, pero no desde la red

- **Síntoma:** Grafana, Prometheus y Alertmanager respondían `200` en `control1` y no abrían en otra máquina.

```
… 10.0.0.20:40000 (world) <> monitoring/alertmanager-…-0:9093 policy-verdict:none INGRESS DENIED (TCP Flags: SYN)
… 10.0.0.20:40000 (world) <> monitoring/alertmanager-…-0:9093 Policy denied DROPPED (TCP Flags: SYN)
```

- **Causa:** una política de red recién creada solo permitía la red 192.0.2.0/24. Cilium cambia la dirección de origen por una interna, 10.0.0.20, y la política bloqueaba a todos.
- **Solución:** quitar la política. Se decidió no restringir el acceso, por ser una demo en red privada.
- **Lección:** probar siempre desde otra máquina. La prueba hecha en `control1` dio un falso «funciona».

![La política miraba una dirección que ya había cambiado](imagenes/p3-politica-de-red.svg)

*Por qué la red quedaba bloqueada · problema P3*

### P4. Helm rechaza una plantilla de Grafana

- **Síntoma:** la actualización se detuvo antes de cambiar nada.

```
Error: UPGRADE FAILED: template: kube-prometheus-stack/charts/grafana/templates/deployment.yaml:39:28: …
  error calling tpl: cannot parse template …
```

- **Causa:** el texto `{{ $values.A }}` es para Grafana, pero Helm usa las mismas llaves e intentó interpretarlo.
- **Solución:** envolverlo para que Helm lo deje pasar tal cual:

```yaml
summary: Hay {{`{{ $values.A }}`}} pods en Pending/Failed/Unknown desde hace 15 minutos
```

### P5. Grafana se reinicia sin parar

- **Síntoma:** tras corregir P4, la actualización esperó 10 minutos y falló. El Grafana anterior siguió funcionando, sin corte.

```
prometheus-grafana-…   2/3   CrashLoopBackOff   6 (3m ago)   9m54s

Error: ✗ invalid service state: Failed, … failure: Datasource provisioning error: data source not found

Error: UPGRADE FAILED: context deadline exceeded
```

- **Causa:** la configuración nueva asignaba un identificador (`uid`) distinto a la fuente de datos VictoriaMetrics, que ya existía con otro.
- **Solución:** quitar ese `uid`, usar en las alertas el que ya tenía (`P4169E866C3094E38`) y repetir la actualización. Eso también corrigió el estado `failed` de Helm.
- **Lección:** Kubernetes no retira la versión vieja hasta que la nueva está lista. Por eso el error no se notó desde fuera.

### P6. Máquinas clonadas con la misma identidad

- **Síntoma:** al revisar los workers antes de unirlos, dos compartían `machine-id` y clave SSH, y había un nombre repetido.
- **Causa:** se crearon clonando una máquina virtual.
- **Solución:** dar a cada una su nombre, `machine-id` y claves antes de unirla. Este comando los compara:

```bash
for ip in 192.0.2.11 192.0.2.12 192.0.2.13; do
  ssh -i ~/.ssh/k8s-lab $ip 'hostname; cat /etc/machine-id; ip -br link | grep -v "^lo"'
done
```

### P7. Velero no muestra el detalle de los respaldos

- **Síntoma:** los respaldos funcionan, pero `velero backup logs` y parte de `velero restore describe` fallan en `control1`.

```
An error occurred: Get "http://minio.minio.svc.cluster.local:9000/velero-backups/backups/prueba-seaweedfs/…":
  dial tcp: lookup minio.minio.svc.cluster.local on 127.0.0.53:53: server misbehaving
```

- **Causa:** el comando descarga el registro desde una dirección que solo existe dentro del clúster.
- **Solución:** indicar una dirección de la red para las descargas. Ahora los dos comandos muestran el detalle completo en `control1`.

```bash
kubectl -n velero patch bsl default --type merge \
  -p '{"spec":{"config":{"publicUrl":"http://192.0.2.10:31000"}}}'
```

- **Lección:** un nombre interno del clúster no sirve fuera de él, ni siquiera en `control1`.

### P8. Los accesos automáticos no arrancan al encender

- **Síntoma:** después de encender `control1`, VictoriaMetrics no abría en http://192.0.2.10:8428. Los puertos 9090 y 9093 tampoco respondían, aunque a Prometheus y Alertmanager ya se llegaba por el 30090 y el 30093.
- **Registro:** la tarea se lanzaba en cada encendido, pero el script salía enseguida.

```
… control1 CRON[…]: (usuario) CMD (sleep 60; …/scripts/accesos.sh)

Reproducción de su comprobación inicial:
  lanzado como cron: coincidencias=2 -> Ya está corriendo (sale)
  lanzado a mano:    coincidencias=1 -> arrancaría
```

- **Causa:** el script contaba cuántos procesos llevaban su nombre, para no arrancar dos veces. Al lanzarlo cron, el propio proceso de cron también lo llevaba.

![El script se confundía con el proceso que lo lanzaba](imagenes/p8-accesos.svg)

*Arranque de accesos.sh · antes y ahora*

- **Solución:** reemplazar esa cuenta por un archivo de bloqueo.

```bash
exec 9>"$LOGS/.lock"
flock -n 9 || { echo "Ya está corriendo"; exit 0; }
```

- **Comprobado:** lanzado igual que lo hace cron, abre los tres puertos. Un segundo arranque se rechaza, y si un acceso se cae, vuelve solo. Falta verlo en un encendido real de `control1`.
- **Lección:** una tarea de arranque se prueba lanzándola como lo hará el sistema, no solo a mano.

### Incidentes menores

| Qué pasó | Causa | Solución |
| --- | --- | --- |
| PuTTY no deja copiar texto de Claude Code | El programa captura el ratón | Mantener **Shift** al seleccionar; Shift y clic derecho para pegar |
| `fatal: unable to auto-detect email address` al hacer commit | Git no tenía nombre ni correo en `control1` | Indicarlos en el commit o con `git config` |
| `bind: address already in use` al abrir un port-forward | Otro proceso ya usaba el puerto | Cerrar el anterior antes de abrir otro |
| Varias alertas `pending` tras instalar Prometheus | Los componentes aún estaban arrancando | Esperar unos minutos: se resolvieron solas |
| Alertmanager muestra el clúster como `disabled` | Solo hay una copia de Alertmanager; no se refiere a Kubernetes | Ninguna, es normal |
| La configuración original de kubeadm no pasa la validación | Incluía un bloque con una versión que no existe | Usar la del capítulo 10 |
| El repositorio de Helm del script original no responde | La dirección `baltocdn.com` ya no está disponible | Usar el instalador oficial del capítulo 10 |

## Parte X. Mejoras futuras

Antes de agregar aplicaciones nuevas conviene cerrar lo que protege a las actuales. El orden propuesto es este:

1. Programar respaldos diarios y guardar una copia fuera del clúster (capítulo 43).
2. Elegir un canal para recibir las alertas (capítulo 37).
3. Centralizar los logs (capítulo 39).
4. Actualizar Cilium y Kubernetes (capítulo 44).

Después vienen los cambios de mayor alcance.

### 48. Acceso por nombre y HTTPS

Reemplazar las direcciones con puerto por nombres como `grafana.lab.local`, con conexión cifrada. Cilium ya puede hacerlo con *Gateway API* y un grupo de IP propias; cert-manager se encargaría de los certificados.

### 49. Seguridad

- Dar a Claude un acceso de solo lectura (capítulo 4).
- Pedir contraseña en Prometheus y Alertmanager.
- Cambiar cada cierto tiempo la clave de SeaweedFS.
- Limitar con políticas de red qué aplicaciones pueden hablar entre sí.
- Activar el firewall de las máquinas.

### 50. Almacenamiento y alta disponibilidad

Un almacenamiento replicado, como Longhorn, guarda cada volumen en varios nodos. Permitiría perder un worker sin perder datos y respaldar los volúmenes con Velero. Para que el clúster resista la caída de `control1` hacen falta tres control planes.

### 51. Despliegue desde Git

Herramientas como Argo CD o Flux aplican solas lo que está en el repositorio. Así el repositorio siempre describe lo que corre y cada cambio queda registrado.

## Anexos

### A. Glosario ampliado

Los términos básicos están en el capítulo 2.

| Término | Significado |
| --- | --- |
| API | La puerta de entrada al clúster: todo comando pasa por ella |
| Bucket | Una carpeta principal en un almacén S3 |
| Chart | Un paquete de instalación de Helm |
| DNS interno | El servicio que traduce nombres como `minio.minio` a direcciones |
| etcd | La base de datos con el estado completo del clúster |
| kubelet | El programa que, en cada nodo, arranca los pods que le asignan |
| Log | Los mensajes que escribe un programa mientras funciona |
| Métrica | Un número medido en el tiempo, como el uso de memoria |
| NodePort | Un puerto abierto en todos los nodos para entrar desde fuera |
| port-forward | Un acceso temporal, abierto mientras dura el comando |
| S3 | La forma estándar de guardar archivos que creó Amazon |
| Target | Un punto que Prometheus consulta para obtener métricas |
| Token | Un código temporal que da acceso |

### B. Comandos esenciales

| Para | Comando |
| --- | --- |
| Ver los nodos | `kubectl get nodes -o wide` |
| Ver todos los pods | `kubectl get pods -A -o wide` |
| Ver qué le pasa a un pod | `kubectl -n NAMESPACE describe pod POD` |
| Leer sus mensajes | `kubectl -n NAMESPACE logs POD` |
| Ver el consumo | `kubectl top pods -A --sort-by=memory` |
| Ver servicios y puertos | `kubectl get svc -A` |
| Ver lo instalado con Helm | `helm list -A` |
| Volver a la versión anterior de un chart | `helm rollback NOMBRE -n NAMESPACE` |
| Reiniciar una aplicación | `kubectl -n NAMESPACE rollout restart deploy/NOMBRE` |
| Probar un archivo sin aplicarlo | `kubectl apply --dry-run=server -f ARCHIVO` |

### C. Dónde está cada archivo

Las rutas son de este repositorio.

| Archivo | Contenido |
| --- | --- |
| [cilium/values.yaml](../cilium/values.yaml) | Configuración de Cilium |
| [docs/procedimientos.md](../docs/procedimientos.md) | Máquinas clonadas, copia de etcd y actualizaciones |
| [docs/instalacion.md](../docs/instalacion.md) | Guía corta para agregar respaldos y alertas a un clúster que ya existe |
| [monitoreo/](../monitoreo) | Prometheus, VictoriaMetrics, certificados, volúmenes y alertas |
| [respaldo/](../respaldo) | SeaweedFS y las plantillas de sus claves |
| [scripts/](../scripts) | Unión de workers, accesos y contraseña de Grafana |

### D. Plantillas

**Tarea diaria (`TAREA.md`):**

```markdown
# Tarea: QUÉ SE QUIERE LOGRAR

Fecha: DD-MM-AAAA

## Objetivo
Una o dos frases.

## Pasos
1. Revisar el estado actual, solo lectura.
2. ...

## Terminado cuando
- [ ] La prueba ... da el resultado ...
- [ ] README actualizado y cambios subidos a GitHub

## No tocar
- ...
```

**Registro de un problema:**

```markdown
## P9. TÍTULO
- Síntoma: qué se vio y desde dónde
- Mensaje: log original, sin claves
- Causa:
- Solución:
- Lección:
```

### E. Bitácora

| Etapa | Cambio |
| --- | --- |
| 1 | Creación del clúster |
| 2 | Certificados renovados y clúster recuperado (P1) |
| 3 | Kubernetes 1.33.13 y Cilium 1.18.17; workers preparados (P6) |
| 4 | Tres workers unidos; almacenamiento, monitoreo, certificados y VictoriaMetrics |
| 5 | SeaweedFS y Velero; accesos por NodePort; alertas propias en Prometheus y Grafana (P2 a P5) |
| 6 | Manual y pruebas; corregidos los accesos al encender (P8) y la consulta de respaldos (P7) |

### F. Documentación oficial

- [Kubernetes: crear un clúster con kubeadm](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/create-cluster-kubeadm/)
- [Cilium y Hubble](https://docs.cilium.io/en/stable/)
- [Helm](https://helm.sh/docs/)
- [Prometheus](https://prometheus.io/docs/)
- [Grafana](https://grafana.com/docs/grafana/latest/)
- [VictoriaMetrics](https://docs.victoriametrics.com/)
- [SeaweedFS](https://github.com/seaweedfs/seaweedfs)
- [Velero](https://velero.io/docs/)
- [Claude Code](https://code.claude.com/docs)
