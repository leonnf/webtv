#!/usr/bin/env bash
echo "=== Apache2 status ==="
sudo systemctl status apache2 2>&1 | head -10

echo ""
echo "=== Escuchando en puerto 80 ==="
sudo ss -tlnp | grep :80 || echo "  No hay nada en puerto 80"

echo ""
echo "=== Contenido de /var/www/html/ ==="
ls -la /var/www/html/ 2>/dev/null || echo "  No existe"

echo ""
echo "=== IP local ==="
hostname -I
