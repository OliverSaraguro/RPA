
#!/bin/bash
set -e

# 🔒 Forzar configuración del proxy de confianza para evitar error de cabecera
# export N8N_EXPRESS_TRUST_PROXY=true

echo "🛑 Deteniendo cualquier instancia de ngrok..."
pkill ngrok 2>/dev/null || true

echo "🐳 Iniciando contenedor Docker..."
docker compose up -d

echo "🚀 Iniciando ngrok..."
ngrok http 5678 --log=stdout > ngrok.log 2>&1 &

# Detectar automáticamente si usa el puerto 4040 o 4041
NGROK_PORT=""
for PORT in 4040 4041; do
    for i in {1..10}; do
        if curl -s "http://localhost:$PORT/api/tunnels" | grep -q "public_url"; then
            NGROK_PORT=$PORT
            break 2
        fi
        sleep 1
    done
done
if [[ -z "$NGROK_PORT" ]]; then
    echo "❌ No se pudo detectar en qué puerto expuso ngrok su API."
    cat ngrok.log
    exit 1
fi
echo "✅ ngrok está usando el puerto $NGROK_PORT"
# Obtener la URL pública
NGROK_URL=$(curl -s "http://localhost:$NGROK_PORT/api/tunnels" | grep -o '"public_url":"https://[^"]*"' | cut -d '"' -f 4)

if [[ -z "$NGROK_URL" ]]; then
    echo "❌ No se pudo obtener la URL pública de ngrok."
    cat ngrok.log
    exit 1
fi
echo "🌍 URL pública de ngrok: $NGROK_URL"
# Guardar en .env
echo "WEBHOOK_URL=$NGROK_URL" > .env
echo "🔁 Reiniciando contenedor con la nueva URL..."
docker compose up -d
