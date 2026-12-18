#!/bin/bash
# Muestra la contraseña de admin de Grafana, guardada en el Secret grafana-admin.
kubectl -n monitoring get secret grafana-admin -o jsonpath='{.data.admin-password}' | base64 -d; echo
