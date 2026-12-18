#!/bin/bash
# Une UN worker al clúster. Uso: bash scripts/unir-worker.sh 192.0.2.11
# Necesita el mismo usuario en las dos máquinas y la clave ~/.ssh/k8s-lab ya copiada.
# El token dura 15 minutos, no se muestra y se borra al terminar.
set -uo pipefail
ip=${1:?Falta la IP del worker}
JOIN=$(kubeadm token create --kubeconfig ~/.kube/config --ttl 15m --print-join-command 2>/dev/null)
[ -n "$JOIN" ] || { echo "No se pudo crear el token: me detengo"; exit 1; }
TOKEN_ID=$(echo "$JOIN" | grep -o -- '--token [a-z0-9]*' | cut -d' ' -f2 | cut -d. -f1)
echo "=== Uniendo $ip (pide la contraseña de sudo)"
ssh -t -o BatchMode=yes -o ConnectTimeout=5 -i ~/.ssh/k8s-lab $ip "sudo $JOIN"; rc=$?
kubeadm token delete --kubeconfig ~/.kube/config "$TOKEN_ID" >/dev/null 2>&1 && echo "Token borrado"
unset JOIN
[ $rc -eq 0 ] && echo "JOIN LISTO" || echo "JOIN FALLÓ (código $rc)"
