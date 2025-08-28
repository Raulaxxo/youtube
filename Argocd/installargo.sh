#!/bin/bash
set -e

echo "🚀 Preparando instalación limpia de Minikube + Argo CD..."
# Este script prepara un entorno Kubernetes local y luego instala ArgoCD

# --- Revisar si Minikube ya está instalado ---
if command -v minikube &> /dev/null; then
    echo "⚠️ Minikube detectado, eliminando clúster previo..."
    echo "Ejecutando: minikube delete"
    minikube delete || true
    echo "Eliminando binario antiguo de Minikube"
    sudo rm -f /usr/local/bin/minikube
fi

# --- Revisar si Docker está instalado ---
if ! command -v docker &> /dev/null; then
    echo "🐳 Docker no encontrado, instalando..."
    echo "Ejecutando: sudo apt-get install docker.io"
    sudo apt-get update -y
    sudo apt-get install -y docker.io
    sudo systemctl enable docker
    sudo systemctl start docker
    sudo usermod -aG docker $USER
    echo "✅ Docker instalado y iniciado"
fi

# --- Instalar dependencias necesarias ---
echo "🔧 Instalando dependencias adicionales..."
echo "Ejecutando: sudo apt-get install curl apt-transport-https conntrack"
sudo apt-get install -y curl apt-transport-https conntrack
echo "✅ Dependencias instaladas"

# --- Instalar Minikube ---
echo "📦 Descargando e instalando Minikube..."
echo "Ejecutando: curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64"
curl -LO https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64
echo "Ejecutando: sudo install minikube-linux-amd64 /usr/local/bin/minikube"
sudo install minikube-linux-amd64 /usr/local/bin/minikube
rm minikube-linux-amd64
echo "✅ Minikube instalado"

# --- Instalar kubectl ---
if ! command -v kubectl &> /dev/null; then
    echo "📥 kubectl no encontrado, instalando..."
    echo "Descargando kubectl..."
    curl -LO "https://dl.k8s.io/release/$(curl -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
    echo "Instalando kubectl..."
    sudo install kubectl /usr/local/bin/
    rm kubectl
    echo "✅ kubectl instalado"
fi

# --- Iniciar Minikube con driver Docker ---
echo "☸️ Iniciando Minikube con Docker como driver..."
echo "Ejecutando: minikube start --driver=docker"
minikube start --driver=docker
echo "✅ Minikube iniciado"

# --- Crear namespace para Argo CD ---
echo "🌀 Creando namespace 'argocd'..."
echo "Ejecutando: kubectl create namespace argocd"
kubectl create namespace argocd || true
echo "✅ Namespace creado"

# --- Instalar Argo CD ---
echo "📌 Instalando Argo CD en el namespace 'argocd'..."
echo "Ejecutando: kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml"
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml
echo "✅ Argo CD instalado"

# --- Aplicar ServiceAccount y permisos desde YAML separado ---
echo "🔑 Aplicando ServiceAccount 'argocd-manager' desde archivo YAML..."
echo "Ejecutando: kubectl apply -f argocd-manager.yml"
kubectl apply -f argocd-manager.yml
echo "✅ ServiceAccount creado"

# --- Obtener token del ServiceAccount para Argo CD ---
echo "🔑 Obteniendo token del ServiceAccount para registrar el cluster en ArgoCD..."
echo "Ejecutando: kubectl -n argocd get secret ..."
ARGO_TOKEN=$(kubectl -n argocd get secret $(kubectl -n argocd get sa/argocd-manager -o jsonpath="{.secrets[0].name}") -o jsonpath="{.data.token}" | base64 --decode)
echo "✅ Token obtenido"

# --- Registrar el cluster local en Argo CD ---
echo "🌐 Registrando cluster local 'minikube' en Argo CD..."
echo "Ejecutando: argocd cluster add minikube --name local-cluster --insecure --token \$ARGO_TOKEN"
argocd cluster add minikube --name local-cluster --insecure --token $ARGO_TOKEN || true
echo "✅ Cluster registrado en Argo CD"

# --- Mostrar instrucciones finales ---
echo "🎉 Instalación completada con éxito"
echo "Para acceder a la UI de Argo CD ejecuta en otra terminal:"
echo "  kubectl port-forward svc/argocd-server -n argocd 8080:443"
echo "Usuario inicial: admin"
echo "Contraseña:"
echo "  kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath=\"{.data.password}\" | base64 -d"
echo "Luego abre en tu navegador: https://localhost:8080"
