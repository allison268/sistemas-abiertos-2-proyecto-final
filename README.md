# Memory Honduras

Juego de memoria con los símbolos patrios y los departamentos de Honduras. Proyecto final de Programación para Sistemas Abiertos II, Universidad Tecnológica de Honduras (UTH).

La app en Flutter solo muestra la interfaz. Los usuarios, las partidas, los puntajes, el ranking y los datos curiosos viven en un servidor Rocky Linux con una API en Node.js y una base de datos MySQL.

## Qué trae

- Tres niveles de dificultad: 4, 8 y 13 pares. Cada nivel ganado desbloquea el siguiente.
- Dos modos de juego: símbolos patrios y departamentos (cartas con la forma de cada departamento).
- Registro e inicio de sesión con contraseña cifrada y sesión con token.
- Ranking global y estadísticas por jugador, calculadas en el servidor.
- Datos curiosos al encontrar cada pareja, generados por Gemini desde el servidor.
- Tienda con pago real por PayPal: premium, insignia catracha, donación y diseño dorado de cartas. El servidor verifica cada pago con PayPal antes de aprobarlo. Cada compra genera un recibo y queda en el historial de pagos del jugador.
- Pantalla de bienvenida animada, mensaje de bienvenida al iniciar sesión y recuperación de contraseña con ayuda del administrador.
- Animaciones en las cartas, confeti y serpentinas al ganar, efectos de sonido y vibración.
- Configuración: sonido, vibración, icono de perfil, cambio de contraseña y acerca de.
- Dos tipos de acceso. El jugador ve las cartas, la tienda y el ranking. El administrador además ve las métricas, la lista de jugadores (con contraseña temporal y eliminar usuario) y todos los pagos. El servidor rechaza esas rutas a cualquier cuenta que no sea administrador.

## Estructura

```
lib/            App Flutter (pantallas, widgets, servicios y modelos)
assets/sonidos/ Efectos de sonido
servidor/       API Node.js + Express, scripts SQL y panel web
servidor/sql/   Scripts de la base de datos, en orden del 00 al 07
manuales/       Manual de usuario y manual de aplicación (LaTeX, para Overleaf)
```

## Cómo correr el servidor (Rocky Linux)

Requisitos: Node.js 20, MySQL 8.

```
cd servidor
npm install
cp .env.example .env        # llena los datos de tu base y una clave JWT
sudo mysql -e "CREATE DATABASE IF NOT EXISTS memory_honduras CHARACTER SET utf8mb4;"
for f in sql/*.sql; do sudo mysql --force memory_honduras < "$f"; done
node server.js
```

La API queda en el puerto 3000. El panel del administrador está en `http://IP_DEL_SERVIDOR:3000`.

Para crear la cuenta de administrador, regístrate normal desde la app y luego:

```
sudo mysql memory_honduras -e "UPDATE usuarios SET rol='admin' WHERE nombre_usuario='TU_USUARIO';"
```

## Cómo correr la app

```
flutter pub get
flutter run -d chrome --web-port 8080 --dart-define=API_URL=http://IP_DEL_SERVIDOR:3000
```

## Rutas principales de la API

| Ruta | Para qué |
| --- | --- |
| `POST /api/registro`, `POST /api/login` | Crear cuenta e iniciar sesión |
| `GET /api/usuarios/me` | Perfil, rol y progreso |
| `POST /api/usuarios/me/contrasena` | Cambiar contraseña |
| `POST /api/partidas` | Guardar una partida |
| `GET /api/ranking` | Ranking global |
| `GET /api/simbolos`, `GET /api/departamentos` | Catálogos de cartas |
| `GET /api/tienda/productos`, `GET /api/tienda/mis-compras` | Tienda y recibos |
| `POST /api/paypal/crear-orden`, `GET /api/paypal/retorno` | Pago con PayPal |
| `GET /api/metricas`, `GET /api/admin/usuarios`, `GET /api/admin/pagos` | Panel del administrador |
| `DELETE /api/admin/usuarios/:id`, `POST /api/admin/usuarios/:id/contrasena-temporal` | Eliminar jugador y contraseña temporal |

## Pago con PayPal

En `servidor/.env` se pone `PAYPAL_MODE` (`sandbox` para pruebas, `live` para cobrar de verdad), `PAYPAL_CLIENT_ID` y `PAYPAL_CLIENT_SECRET`. Sin esas claves la tienda muestra que los pagos no están disponibles.

## Que el servidor arranque solo

```
cd servidor
bash scripts/instalar_servicios.sh https://TU-DOMINIO.ngrok-free.dev
```

## Manuales

Están en la carpeta `manuales/`. Se suben a Overleaf como un proyecto y se compilan con pdfLaTeX. Las capturas de pantalla van en `manuales/imagenes/`.

## Equipo

- Allison Gisele Nuñez Aguilar
- Yarely Hissell Hernández Vigil
- Carlos Roberto Martínez Santamaria

Docente: Ing. Luis Valle.
