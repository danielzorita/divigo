# 💸 DiviGo

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Spring Boot](https://img.shields.io/badge/Spring_Boot-6DB33F?style=for-the-badge&logo=spring-boot&logoColor=white)
![Java](https://img.shields.io/badge/Java_21-ED8B00?style=for-the-badge&logo=openjdk&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-316192?style=for-the-badge&logo=postgresql&logoColor=white)
![JWT](https://img.shields.io/badge/JWT-000000?style=for-the-badge&logo=JSON%20web%20tokens&logoColor=white)

**DiviGo** es una aplicación full-stack para dividir gastos compartidos entre amigos, familiares o compañeros de piso. Permite llevar un control exacto de quién ha pagado qué, calcula las deudas automáticamente y simplifica las liquidaciones para que nadie pague de más.

Frontend móvil desarrollado en **Flutter** + Backend REST API con **Spring Boot 4** y **PostgreSQL**.

---

## 📱 Capturas

<div align="center">
  <img src="docs/splash.png" width="220" alt="Pantalla de inicio">
  &nbsp;&nbsp;
  <img src="docs/inicio.png" width="220" alt="Pantalla de inicio">
  &nbsp;&nbsp;
  <img src="docs/login.png" width="220" alt="Añadir gasto">
  &nbsp;&nbsp;
  <img src="docs/gasto.png" width="220" alt="Detalle de grupo">
</div>

---

## 🏗️ Arquitectura del Proyecto

### Frontend (Flutter)
```text
lib/
├── core/           # Servicios, Tema, Constantes y Utilidades
│   ├── constants/  # Valores constantes de la app
│   ├── services/   # Servicios compartidos (Auth, Storage)
│   ├── theme/      # Configuración del tema visual
│   └── utils/      # Funciones de utilidad
├── data/           # Capa de datos
│   ├── api/        # ApiClient y configuración de Dio
│   ├── models/     # Modelos de datos (DTOs)
│   └── repositories/ # Repositorios (patrón Repository)
├── features/       # Módulos por funcionalidad
│   ├── auth/       # Login y Registro
│   ├── home/       # Pantalla principal / Dashboard
│   ├── groups/     # Creación y Detalle de Grupo
│   ├── expenses/   # Creación y Listado de Gastos
│   ├── activity/   # Actividad reciente
│   └── profile/    # Perfil de usuario
└── routes/         # Configuración de GoRouter
```

### Backend (Spring Boot)
```text
src/main/java/com/zorita/divigo/
├── controller/     # Endpoints REST (AuthController, GrupoController, etc.)
├── service/        # Lógica de negocio
├── repository/     # Interfaces Spring Data JPA
├── dto/            # Data Transfer Objects
├── entity/         # Entidades JPA (Tablas de BD)
├── security/       # Filtros JWT y configuración de seguridad
├── config/         # Configuración de Spring (SecurityConfig)
└── exception/      # Manejo global de errores
```

---

## 🛠️ Requisitos Previos

Antes de empezar, asegúrate de tener instalado:

| Herramienta | Versión mínima | Descarga |
|-------------|----------------|----------|
| **Java JDK** | 21 | [Oracle](https://www.oracle.com/java/technologies/downloads/) / [Adoptium](https://adoptium.net/) |
| **PostgreSQL** | 14+ | [postgresql.org](https://www.postgresql.org/download/) |
| **Flutter SDK** | 3.x | [flutter.dev](https://docs.flutter.dev/get-started/install) |
| **Android Studio** / Emulador | Última | [developer.android.com](https://developer.android.com/studio) |

> **Nota:** No necesitas instalar Maven. El proyecto incluye Maven Wrapper (`mvnw`).

---

## 🚀 Instalación y Uso Local

### 1. Clonar el repositorio

```bash
git clone https://github.com/danielzorita/divigo_project.git
cd divigo_project
```

### 2. Configurar la Base de Datos (PostgreSQL)

Crea la base de datos desde la terminal de PostgreSQL o pgAdmin:

```sql
CREATE DATABASE splitwise_db;
```

> El usuario y contraseña por defecto de PostgreSQL suelen ser `postgres` / `postgres`. Si los tuyos son diferentes, ajústalos en el paso siguiente.

### 3. Configurar el Backend

El archivo `application.properties` **no está incluido** por seguridad. Tienes que crearlo a partir de la plantilla:

```bash
cd backend/divigo-backend/src/main/resources

# Copiar la plantilla
cp application-example.properties application.properties
```

Edita `application.properties` y rellena con tus datos reales:

```properties
spring.datasource.url=jdbc:postgresql://localhost:5432/splitwise_db
spring.datasource.username=TU_USUARIO_DB       # ← Cambiar
spring.datasource.password=TU_PASSWORD_DB       # ← Cambiar

# JWT - Pon una clave secreta segura de al menos 64 caracteres
app.jwtSecret=TU_CLAVE_SECRETA_AQUI            # ← Cambiar
```

### 4. Ejecutar el Backend

```bash
cd backend/divigo-backend

# Linux / macOS
./mvnw spring-boot:run

# Windows
mvnw.cmd spring-boot:run
```

El servidor arrancará en `http://localhost:8080`.

> **Swagger UI** disponible en: `http://localhost:8080/swagger-ui.html`

### 5. Ejecutar el Frontend (Flutter)

```bash
cd frontend/divigo_app
flutter pub get
flutter run
```

> Asegúrate de tener un emulador Android/iOS corriendo o un dispositivo conectado.

### 6. ¡Listo! 🎉

La app se conectará automáticamente al backend en `localhost:8080`. Regístrate con un usuario nuevo y empieza a crear grupos y gastos.

---

## 🌐 API REST (Endpoints Principales)

| Método | Endpoint | Descripción |
|--------|----------|-------------|
| `POST` | `/api/auth/register` | Registrar nuevo usuario |
| `POST` | `/api/auth/login` | Iniciar sesión (devuelve JWT) |
| `GET` | `/api/grupos` | Listar grupos del usuario |
| `POST` | `/api/grupos` | Crear nuevo grupo |
| `GET` | `/api/gastos/grupo/{id}` | Historial de gastos de un grupo |
| `POST` | `/api/gastos` | Añadir nuevo gasto |
| `GET` | `/api/balances/grupo/{id}` | Obtener liquidaciones pendientes |

> Todos los endpoints (excepto auth) requieren el header: `Authorization: Bearer <token_jwt>`

---

## 🧮 El Algoritmo de Balances

La lógica core del proyecto reside en cómo se procesan los pagos:

1. **Identificación:** Se detecta quién ha pagado el total (Acreedor).
2. **Distribución:** Se divide el gasto equitativamente entre los participantes seleccionados.
3. **Generación de Deudas:** Se crean deudas individuales dinámicas.
4. **Consolidación:** El sistema cruza todas las deudas activas para mostrar de forma simplificada quién debe pagar a quién.

**Ejemplo:**
| Concepto | Detalle |
|----------|---------|
| Gasto | Cena de 100€ (Pagada por Dani) |
| Participantes | Dani, Juan, Zorita |
| **Resultado** | Juan → Dani = 33.33€, Zorita → Dani = 33.33€ |

---

## ✅ Funcionalidades Implementadas

- 🔐 Autenticación completa con JWT (Login / Registro)
- 👥 Gestión de grupos (crear, listar, añadir miembros)
- 💰 Creación de gastos con categorías y selección de participantes
- 📊 Algoritmo de cálculo de balances y deudas
- 💸 Sistema de liquidaciones (Pagar / Recibir)
- 📱 Interfaz móvil moderna y responsive
- 🔔 Sistema de notificaciones
- 👤 Perfil de usuario editable

---

## 🚧 Roadmap

- [ ] Docker Compose para levantar todo con un solo comando
- [ ] Refresh Tokens para mayor seguridad
- [ ] State Management con Riverpod
- [ ] Tests unitarios y de integración completos
- [ ] CI/CD con GitHub Actions
- [ ] Push Notifications con Firebase
- [ ] Deploy en cloud (AWS / GCP)

---

## 🧠 Stack Tecnológico

| Capa | Tecnología |
|------|------------|
| **Frontend** | Flutter + Dart |
| **Backend** | Spring Boot 4.0.6 + Java 21 |
| **Base de Datos** | PostgreSQL |
| **Autenticación** | JWT (jjwt 0.11.5) |
| **ORM** | Spring Data JPA / Hibernate |
| **API Docs** | Swagger / OpenAPI (springdoc) |
| **Build** | Maven Wrapper |

---

## 📂 Estructura del Repositorio

```text
divigo/
├── backend/
│   └── divigo-backend/        # API REST Spring Boot
│       ├── src/
│       │   ├── main/
│       │   │   ├── java/      # Código fuente Java
│       │   │   └── resources/ # application-example.properties
│       │   └── test/          # Tests
│       ├── pom.xml            # Dependencias Maven
│       └── mvnw / mvnw.cmd   # Maven Wrapper
├── frontend/
│   └── divigo_app/            # App Flutter
│       ├── lib/               # Código fuente Dart
│       ├── android/           # Config nativa Android
│       ├── ios/               # Config nativa iOS
│       └── assets/            # Recursos estáticos
├── docs/                      # Capturas de pantalla
├── .gitignore                 # Archivos ignorados (único para todo el proyecto)
└── README.md
```

---

## 📄 Licencia

Este proyecto es de código abierto con fines educativos y de portfolio.
