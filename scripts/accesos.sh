#!/bin/bash
# Publica Prometheus (9090), Alertmanager (9093) y VictoriaMetrics (8428) en la IP de control1 para la red local.
# Lo arranca el crontab del usuario al encender control1 (@reboot). Si un pod se reinicia
# o la API aún no responde, vuelve a intentar cada 5 segundos.
# Detener: pkill -f scripts/accesos.sh; pkill -f "port-forward --address 192.0.2.10"

IP=192.0.2.10
LOGS=$HOME/.local/state/accesos-monitoreo
mkdir -p "$LOGS"

# No arrancar dos veces. Se usa un archivo de bloqueo y no pgrep: cron lanza el
# script con un sh que lleva el mismo nombre, y pgrep lo contaba como otra copia.
exec 9>"$LOGS/.lock"
# Los hijos cierran el bloqueo (9>&-) para que no lo retengan al reiniciar.
flock -n 9 || { echo "Ya está corriendo"; exit 0; }

publicar() {  # servicio puerto
  while true; do
    kubectl -n monitoring port-forward --address $IP svc/$1 $2:$2 >> "$LOGS/$2.log" 2>&1 9>&-
    sleep 5 9>&-
  done
}

publicar prometheus-kube-prometheus-prometheus 9090 &
publicar prometheus-kube-prometheus-alertmanager 9093 &
publicar victoria-metrics 8428 &
wait
