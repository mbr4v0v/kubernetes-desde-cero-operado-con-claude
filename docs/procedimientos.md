# Procedimientos

Las direcciones 192.0.2.x son de ejemplo; el [manual](../manual/README.md#parte-iv-manual-de-instalación) explica cómo reemplazarlas. Los comandos se ejecutan en bash desde `control1`, en la carpeta principal de este repositorio, salvo que se indique otra cosa. Si un paso falla, parar antes de seguir con el siguiente.

## Acceso a los workers

Crear la clave y copiarla a cada worker, uno por uno:

```bash
ssh-keygen -t ed25519 -f ~/.ssh/k8s-lab -N ""
ssh-copy-id -o StrictHostKeyChecking=accept-new -i ~/.ssh/k8s-lab.pub 192.0.2.11
```

Función para actuar sobre los tres, guardada en `~/.bashrc`:

```bash
workers() {
  for ip in 192.0.2.11 192.0.2.12 192.0.2.13; do
    echo "=== $ip"
    ssh -t -o BatchMode=yes -o ConnectTimeout=5 -i ~/.ssh/k8s-lab $ip "$1"
  done
}
```

## Separar VMs clonadas

Antes de unir un clon al clúster, darle hostname, `machine-id` y claves SSH propios. Los pasos 1 a 6 se ejecutan **dentro del clon**, nunca en `control1` ni en un nodo que ya esté unido.

1. Comprobar en qué máquina estás:

   ```bash
   hostname; ip -br -4 addr; cat /etc/machine-id
   ```

2. Cambiar el hostname, en minúsculas:

   ```bash
   NOMBRE=worker4
   sudo hostnamectl set-hostname "$NOMBRE"
   sudo sed -i '/^127\.0\.1\.1/d' /etc/hosts
   echo "127.0.1.1 $NOMBRE" | sudo tee -a /etc/hosts
   ```

3. Cambiar el `machine-id`:

   ```bash
   sudo rm -f /etc/machine-id /var/lib/dbus/machine-id
   sudo systemd-machine-id-setup
   sudo ln -s /etc/machine-id /var/lib/dbus/machine-id
   ```

4. Regenerar las claves SSH del servidor:

   ```bash
   sudo rm -f /etc/ssh/ssh_host_*_key /etc/ssh/ssh_host_*_key.pub
   sudo ssh-keygen -A
   sudo systemctl restart ssh
   ```

5. Reiniciar:

   ```bash
   sudo reboot
   ```

6. Verificar al volver:

   ```bash
   hostname; cat /etc/machine-id; ip -br link; ip -br -4 addr
   ```

7. Desde `control1`, olvidar la huella SSH anterior:

   ```bash
   ssh-keygen -R IP_DEL_CLON
   ```

El hostname, el `machine-id`, la MAC y la IP deben ser distintos a los de las demás máquinas. Para comparar los workers desde `control1`:

```bash
workers 'hostname; cat /etc/machine-id; ip -br link | grep -v "^lo"; ip -4 route show default'
```

Tener en cuenta:

- El `machine-id` se genera a partir del UUID de la VM, así que en la VM original puede no cambiar. Si está repetido en otra máquina, revisar el UUID en el hipervisor.
- Con DHCP, la IP puede cambiar al reiniciar. Si es fija y el clon la heredó, cambiarla en `/etc/netplan/` antes de encender las dos máquinas a la vez.

## Preparar los workers

Desactivar swap y activar los ajustes de red:

```bash
workers 'sudo swapoff -a && sudo sed -i "/^\/swap.img/s/^/#/" /etc/fstab && printf "overlay\nbr_netfilter\n" | sudo tee /etc/modules-load.d/k8s.conf && sudo modprobe -a overlay br_netfilter && printf "net.bridge.bridge-nf-call-iptables = 1\nnet.bridge.bridge-nf-call-ip6tables = 1\nnet.ipv4.ip_forward = 1\n" | sudo tee /etc/sysctl.d/k8s.conf && sudo sysctl --system >/dev/null && echo LISTO'
```

Instalar containerd:

```bash
workers 'sudo apt-get update -qq && sudo apt-get install -y ca-certificates curl && sudo install -m 0755 -d /etc/apt/keyrings && sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc && sudo chmod a+r /etc/apt/keyrings/docker.asc && echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu noble stable" | sudo tee /etc/apt/sources.list.d/docker.list && sudo apt-get update -qq && sudo apt-get install -y containerd.io && containerd config default | sed "s/SystemdCgroup = false/SystemdCgroup = true/" | sudo tee /etc/containerd/config.toml >/dev/null && sudo systemctl enable containerd && sudo systemctl restart containerd && echo LISTO'
```

## Respaldar etcd

```bash
kubectl -n kube-system exec etcd-control1 -- etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key snapshot save /var/lib/etcd/snapshot.db
```

Si termina con `Snapshot saved`:

```bash
sudo install -d -m 700 /root/respaldo-k8s
sudo mv /var/lib/etcd/snapshot.db /root/respaldo-k8s/etcd-$(date +%F).db
sudo cp -a /etc/kubernetes/pki /root/respaldo-k8s/pki-$(date +%F)
sudo ls -lh /root/respaldo-k8s
```

Estos archivos contienen las claves del clúster. Guardar una copia fuera del servidor, con acceso restringido. Hacer además una copia de la VM.

## Actualizar Kubernetes

Ejemplo usado para el parche 1.33.13:

```bash
sudo apt-get update -qq; apt-cache madison kubeadm | head -3
sudo apt-mark unhold kubeadm && sudo apt-get install -y kubeadm='1.33.13-*' && sudo apt-mark hold kubeadm
sudo kubeadm upgrade plan
sudo kubeadm upgrade apply v1.33.13
```

Cuando aparezca `SUCCESS`:

```bash
sudo apt-mark unhold kubelet kubectl && sudo apt-get install -y kubelet='1.33.13-*' kubectl='1.33.13-*' && sudo apt-mark hold kubelet kubectl && sudo systemctl daemon-reload && sudo systemctl restart kubelet
kubectl get nodes
```

Para cambiar de versión menor hay que cambiar antes el repositorio de apt (`pkgs.k8s.io/core:/stable:/v1.XX`) y vaciar el nodo con `kubectl drain` antes de actualizar kubelet. Seguir la [guía oficial](https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/kubeadm-upgrade/).

El aviso `configmaps "kube-proxy" not found` es normal: Cilium reemplaza a kube-proxy.

## Actualizar Cilium

Usar siempre el archivo de valores y no `--reuse-values`. Definir primero la versión:

```bash
V=1.19.11
```

Comprobación previa:

```bash
helm repo update cilium
helm install cilium-preflight cilium/cilium --version $V -n kube-system --set preflight.enabled=true --set agent=false --set operator.enabled=false --set k8sServiceHost=192.0.2.10 --set k8sServicePort=6443
kubectl -n kube-system rollout status ds/cilium-pre-flight-check --timeout=300s
kubectl -n kube-system rollout status deploy/cilium-pre-flight-check --timeout=300s
```

Si ambas terminan bien, borrar la comprobación y actualizar:

```bash
helm -n kube-system uninstall cilium-preflight
helm upgrade cilium cilium/cilium --version $V -n kube-system -f cilium/values.yaml
kubectl -n kube-system rollout status ds/cilium --timeout=300s
kubectl -n kube-system rollout status deploy/cilium-operator --timeout=300s
kubectl -n kube-system rollout status deploy/hubble-relay --timeout=300s
```

Verificar:

```bash
cilium status
kubectl get pods -A
kubectl run prueba --rm -i --restart=Never --image=busybox:1.36 -- nslookup kubernetes.default.svc.cluster.local
```

La prueba de DNS debe responder `10.96.0.1`. Para volver atrás, buscar la revisión anterior y restaurarla:

```bash
helm -n kube-system history cilium
helm -n kube-system rollback cilium REVISION
```
