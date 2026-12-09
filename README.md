# 🛸 Rick and Morty – Flutter
##  Integrantes
- Amy Díaz
- Carlos Puente
  
![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white)
![API](https://img.shields.io/badge/API-Rick%20and%20Morty-97CE4C)
![Material Design](https://img.shields.io/badge/Material-Design%203-757575)
![Version](https://img.shields.io/badge/version-1.1.0-blue)

Aplicación móvil hecha con Flutter que consume la API pública de
[Rick and Morty](https://rickandmortyapi.com/). Muestra los personajes de la
serie, con su estado, especie, ubicación y los episodios en los que aparecen.
Todo el contenido se presenta en español.

## 📸 Capturas

<table>
  <tr>
    <th>Lista de personajes</th>
    <th>Detalle del personaje</th>
    <th>Ubicación y episodios</th>
  </tr>
  <tr>
    <td><img src="docs/screenshots/lista.png" alt="Lista de personajes" width="260"></td>
    <td><img src="docs/screenshots/detalle.png" alt="Detalle de Rick Sanchez" width="260"></td>
    <td><img src="docs/screenshots/episodios.png" alt="Ubicación y episodios de Rick Sanchez" width="260"></td>
  </tr>
</table>

## ✨ Funcionalidades

**Lista de personajes**
- Muestra los 826 personajes del multiverso en tarjetas con imagen, estado,
  especie, última ubicación y primera aparición.
- Scroll infinito: carga la siguiente página (20 personajes) al acercarse al final.
- Tirar hacia abajo para recargar la lista.
- Tarjetas de esqueleto mientras se hace la primera carga.

**Detalle del personaje**
- Imagen grande con animación *Hero* desde la lista.
- Etiquetas de estado (con color), especie, género y tipo.
- Descripción en español generada a partir de los datos del personaje.
- Origen y última ubicación conocida.
- Lista de todos los episodios en los que aparece, con código (`T1 · E1`) y
  fecha de emisión en español (`2 de diciembre de 2013`).

**Manejo de errores**
- Pantalla con botón *Reintentar* si no hay conexión en la primera carga.
- Si falla una página posterior o los episodios, se muestra un aviso y la
  opción de reintentar sin perder lo ya cargado.
- Las imágenes que no cargan muestran un ícono en lugar de romper el diseño.
- Los valores vacíos o desconocidos de la API se muestran como `-` o `Desconocido`.

**Diseño**
- Tema oscuro con verde "portal" inspirado en la serie.
- Diseño adaptable: en pantallas anchas el contenido se centra (máx. 720 px).
- Respeta el tamaño de texto del sistema (hasta 1.3×).

## 🛠️ Tecnologías

| Tecnología | Uso |
|---|---|
| [Flutter](https://flutter.dev/) / Dart | Framework y lenguaje |
| [`material_ui`](https://pub.dev/packages/material_ui) | Componentes de Material Design 3 |
| [`http`](https://pub.dev/packages/http) | Peticiones a la API REST |
| [`intl`](https://pub.dev/packages/intl) | Formato de números y fechas en español |
| [Rick and Morty API](https://rickandmortyapi.com/documentation) | Fuente de datos |

## 📂 Estructura del proyecto

```text
lib/
├── main.dart                         # Punto de entrada, tema y manejo de errores de widgets
├── models/
│   ├── character.dart                # Personaje y página de resultados
│   └── episode.dart                  # Episodio
├── services/
│   └── rick_and_morty_api.dart       # Cliente HTTP de la API
├── screens/
│   ├── character_list_screen.dart    # Lista con scroll infinito y recarga
│   └── character_detail_screen.dart  # Detalle y episodios
├── widgets/
│   ├── character_card.dart           # Tarjeta de la lista
│   ├── message_view.dart             # Vista de error / mensaje
│   ├── network_image_box.dart        # Imagen de red con carga y error
│   └── status_badge.dart             # Punto de color + estado
├── theme/
│   └── app_theme.dart                # Colores y tema oscuro
└── utils/
    ├── formatters.dart               # Números, fechas y códigos de episodio
    └── spanish.dart                  # Traducciones y descripción del personaje
test/
└── widget_test.dart                  # Pruebas de modelos, formato y widgets
```

## 🔌 Endpoints usados

| Endpoint | Para qué |
|---|---|
| `GET /api/character?page={n}` | Una página de 20 personajes |
| `GET /api/episode/{id1,id2,...}` | Varios episodios en una sola petición |

URL base: `https://rickandmortyapi.com/api`

## 🚀 Instalación y ejecución

### Requisitos

- Flutter SDK 3.50 o superior (incluye Dart).
- Android SDK (para Android) o el navegador / plataforma que se quiera usar.
- Conexión a Internet.

```bash
flutter doctor -v
```

### Pasos

```bash
git clone https://github.com/jzaldumbide/pokemonapi_flutter.git
cd pokemonapi_flutter
flutter pub get
flutter run
```

Para elegir un dispositivo concreto:

```bash
flutter devices
flutter run -d <device-id>
```

### Pruebas y análisis

```bash
flutter analyze
flutter test
```

## ⚙️ Configuración de Android

El proyecto usa:

| Herramienta | Versión |
|---|---|
| Gradle | 9.5.0 |
| Android Gradle Plugin | 9.3.1 |
| Kotlin | 2.4.20 |
| Java (destino de compilación) | 17 |

> **Error `Unsupported class file major version 69`:** aparece cuando se
> compila con Java 25 y una versión antigua de Gradle. Con las versiones de la
> tabla el proyecto compila con Java 25. Si se usa otro JDK, se puede indicar
> a Flutter con `flutter config --jdk-dir=<ruta-del-jdk>`.

## 🙏 Créditos

- Datos e imágenes: [The Rick and Morty API](https://rickandmortyapi.com/).
- Proyecto base: [jzaldumbide/pokemonapi_flutter](https://github.com/jzaldumbide/pokemonapi_flutter).

*Rick and Morty* y sus personajes pertenecen a sus respectivos titulares de
derechos. Este proyecto tiene fines educativos y no está afiliado
oficialmente con Adult Swim.
