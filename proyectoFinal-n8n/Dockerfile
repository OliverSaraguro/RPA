# FROM n8nio/n8n

# # Instala el nodo de Apify
# RUN npm install --production --no-save @apify/n8n-nodes-apify


FROM n8nio/n8n

# Crear carpeta para extensiones personalizadas
RUN mkdir -p /home/node/.n8n/custom

# Instalar el nodo personalizado en esa carpeta
RUN npm install --prefix /home/node/.n8n/custom --production --no-save @apify/n8n-nodes-apify
