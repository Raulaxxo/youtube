


# ArgoCD

Este proyecto contiene archivos y scripts relacionados con la gestión e instalación de ArgoCD.

## Estructura del directorio

- `argocd-manager.yml`: Archivo de configuración principal para la gestión de ArgoCD.
- `installargo.sh`: Script para instalar ArgoCD en tu entorno.

## Uso

1. **Instalación de ArgoCD**

   Ejecuta el script de instalación:
   ```bash
   bash installargo.sh
   ```

2. **Gestión de ArgoCD**

   Utiliza el archivo `argocd-manager.yml` para gestionar la configuración y el despliegue de ArgoCD.

## Requisitos

- Un clúster de Kubernetes
- Acceso a la terminal con permisos de administrador

## Recursos

- [Documentación oficial de ArgoCD](https://argo-cd.readthedocs.io/)
## Ejemplo práctico

Para un ejemplo práctico, debes hacer un fork de este repositorio. Incluye una app Nginx que muestra el pod utilizado.

Repositorio de ejemplo: [miapp](https://github.com/Raulaxxo/miapp.git)

### Comandos para pruebas

Escalar el deployment:
```bash
kubectl scale deployment mi-app --replicas=5
```

**Explicación rápida:**
- `deployment mi-app`: indica qué Deployment quieres escalar.
- `--replicas=5`: número total de pods que deseas tener.

Verifica el estado del deployment y los pods:
```bash
kubectl get deployment mi-app
kubectl get pods
```
Esto mostrará los pods creados y su estado.
