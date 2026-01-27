# python-project-starter

Starter profesional para crear proyectos Python desde VS Code (Windows + PowerShell), sin rutas hardcodeadas.

Repositorio personal: `Leonardo-Caracciolo/python-project-starter`  
Uso: equipo interno (templates de estructuras + automatización de creación).

---

## Objetivo

Tener un “starter” reutilizable para proyectos Python que permita, desde VS Code:

- Elegir si se genera o no una estructura base (templates)
- Elegir tecnología (FastAPI, Django, Tkinter, Streamlit, Qt)
- Crear el proyecto automáticamente en `../projects/<nombre>`
- (Opcional) Crear `.venv`
- (Opcional) Instalar dependencias según tecnología
- Sin hardcodear rutas (todo se resuelve con `${workspaceFolder}` + paths relativos)

---

## Estructura del repo

python-project-starter/
├── starter/
│   ├── .vscode/
│   │   └── tasks.json
│   └── scripts/
│       ├── new_project.ps1
│       ├── config/
│       │   └── technologies.json
│       └── lib/
│           ├── paths.ps1
│           ├── config.ps1
│           ├── templates.ps1
│           ├── extras.ps1
│           ├── uv.ps1
│           ├── venv.ps1
│           └── deps.ps1
│
├── templates/
│   └── python_project_structures/
│       ├── fastapi/
│       ├── django/
│       ├── tkinter/
│       ├── streamlit/
│       └── qt/
│
├── templates_extras/          👈 ACÁ
│   ├── common/
│   │   ├── .editorconfig
│   │   └── pyproject_base.toml
│   └── tests/
│       ├── pytest.ini
│       └── tests/
│           └── unit/
│               └── test_smoke.py
│
├── projects/                  # output (NO se versiona)
├── README.md
└── .gitignore



📌 `projects/` es solo output local. No se versiona.

---

## Cómo se usa (VS Code)

1) Abrir **solo** la carpeta:

python-project-starter/starter


2) Ejecutar el task:
- `Ctrl + Shift + P`
- `Tasks: Run Task`
- `New Python Project (choose structure)`

3) Completar el wizard:
- Use a predefined structure? (yes/no)
- Choose technology (fastapi/django/tkinter/streamlit/qt)
- Project folder name
- Package manager (pip/uv)
- Create .venv? (yes/no)
- Install dependencies? (yes/no)

---

## Output

El proyecto se crea en:

python-project-starter/projects/<ProjectName>


---

## Comportamiento importante

### Rutas sin hardcode
El script recibe `-WorkspaceFolder ${workspaceFolder}` y resuelve:
- repo root (`..`)
- `templates/python_project_structures`
- `projects/`

### UV (opcional)
Si seleccionás `uv` pero **no está instalado**, el sistema hace fallback:

- Muestra warning
- Continúa usando `pip` (no falla)

### Instalación de dependencias
Si `InstallDeps=yes`, usa el `deps` configurado en:

`starter/scripts/config/technologies.json`

---

## Requisitos

- Windows
- PowerShell
- Python instalado (`py` o `python` en PATH)
- VS Code

`uv` es opcional (solo se usa si está disponible).

---

## Próximos features (roadmap)

- Quality layer (ruff + editorconfig)
- Tests + coverage (pytest + pytest-cov)
- Abrir el proyecto creado en otra ventana VS Code
- Docker opt-in (FastAPI/Django/Streamlit)
- Observabilidad (logging standard)
- Onboarding para trainees (docs)
