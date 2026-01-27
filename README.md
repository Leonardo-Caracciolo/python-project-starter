# Python Project Starter

Starter y plantillas para crear proyectos Python de forma rápida, consistente y con buenas prácticas.

Este repositorio permite:
- elegir **si usar o no** una estructura base
- elegir **qué tecnología** usar
- crear el proyecto directamente desde **VS Code**
- evitar setups manuales repetitivos

---

## 📦 Tecnologías soportadas

- FastAPI
- Django
- Tkinter
- Streamlit
- Qt (Qt Designer / PyQt)

Cada tecnología tiene su **estructura recomendada**, separando responsabilidades y evitando proyectos desordenados.

---

## 📁 Estructura del repositorio

python-project-starter/
├── starter/
│   ├── .vscode/
│   │   └── tasks.json
│   └── scripts/
│       └── new_project.ps1
├── templates/
│   └── python_project_structures/
│       ├── fastapi/
│       ├── django/
│       ├── tkinter/
│       ├── streamlit/
│       └── qt/
├── projects/           #Opcional
├── README.md
└── .gitignore



> ⚠️ La carpeta `projects/` **no se versiona**.  
> Es solo el destino donde se crean los proyectos.

---

## 🚀 Cómo usarlo (paso a paso)

### 1️⃣ Clonar el repositorio

```bash
git clone https://github.com/Leonardo-Caracciolo/python-project-starter.git
