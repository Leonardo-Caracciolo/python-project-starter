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



2) Ejecutá:
- `Ctrl + Shift + P`
- `Tasks: Run Task`
- `New Python Project (choose structure)`

3) Completá el wizard:
- Use a predefined structure? (yes/no)
- Technology (fastapi/django/tkinter/streamlit/qt)
- Project folder name
- Package manager (pip/uv)
- Create .venv? (yes/no)
- Install dependencies? (yes/no)
- Add Ruff config? (yes/no)
- Install Ruff? (yes/no)
- Add tests skeleton? (yes/no)
- Install pytest deps? (yes/no)
- Open in VS Code? (yes/no)

---

## Output

Se genera en:
python-project-starter/projects/<ProjectName>



---

## Notas importantes

### UV (opcional)
Si seleccionás `uv` pero no está instalado, el sistema hace fallback a `pip` con warning.

### Ruff (opcional)
- `Add Ruff config`: copia `.editorconfig` y crea `pyproject.toml` desde `templates_extras/common`.
- `Install Ruff`: instala `ruff` dentro del `.venv`.

### Pytest (opcional)
- `Add tests skeleton`: copia `pytest.ini` y `tests/` desde `templates_extras/tests`.
- `Install pytest deps`: instala `pytest` y `pytest-cov` dentro del `.venv`.

### Abrir proyecto en VS Code (opcional)
Si `Open in VS Code = yes`, intenta ejecutar:
- `code "<projectPath>" -n`

Si el comando `code` no está disponible, muestra warning y no falla.

---

## Requisitos

- Windows
- PowerShell
- Python instalado (`py` o `python` en PATH)
- VS Code

`uv` es opcional.
