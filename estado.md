---
tipo: estado
estado: activo
actualizado: 2026-11-19
---
# estado.md — muyu (público: github.com/achalmed/muyu)

Lo primero que se lee y lo último que se escribe en cada sesión (regla 10 de la guía raíz). Lo pendiente, aquí, en
§Por hacer, con fecha y dueño.

## Hecho

| fecha | qué | dónde se ve |
|---|---|---|
| 2026-11-19 | **La rueda, con el acabado de la familia** (el autor: «sorpréndeme»; gui-comun 4.2, `97d087b`): juntas finas entre sectores y anillos (un filete del tema, no las rayas color pizarra del disco translúcido) y sin costura en un anillo de un solo sector; ninguna palabra partida («Redimensiona / r»): la letra se achica lo justo si la palabra no cabe; el color de cada clase, un rol de la paleta elegido por su nombre (igual en claro y en oscuro; nunca el rojo del acento); la tarjeta, el panel de opciones y el informe como superficies flotantes con sombra (`BarraFlotante`); la X neutra (`BotonCierre`, se retira el punto rojo de `BotonCerrar.qml`); «Aplicar» con `BotonPrincipal`; el foco del teclado teñido del acento y con su borde; en oscuro el anillo interior sin el velo marrón | `tests/run.sh` (34); `docs/capturas/acabado-antes-despues.png` (archivos de ejemplo, claro y oscuro) |
| 2026-11-19 | **Ñawinchay no salía en la rueda de un PDF** (lo vio el autor; M4): la residente arrancó antes de que se instalara y «Abrir con…» recordaba las aplicaciones y las preferencias para siempre (`lru_cache`). Ahora mientras no cambie la huella de los `.desktop` y de los `mimeapps.list` (unos 3 ms por rueda): lo instalado, quitado o editado sale en la rueda siguiente sin reiniciarla. Prueba nueva; captura sin pantalla sobre un PDF de muestra con Ñawinchay tercero; la residente, reiniciada | `muyu/proveedores/abrir.py`, `docs/decisiones.md` M4 |
| 2026-11-18 | **La forma propia del rediseño visual** (M3): la rueda sobre el escritorio atenuado; Intro, al centro, con el icono de la de siempre; al pasar por un sector, la tarjeta dice qué hace, su clase y qué hace el clic; el filo de la clase con la paleta categórica de gui-comun; cero colores propios (14 `Qt.rgba` y los `Qt.tint`/`Qt.darker`, al tema). Capturas sin pantalla sobre muestras, en claro y en oscuro, y el cambio de tema en vivo, aislado (bus propio) | `docs/decisiones.md` M3; `escritorio/qml/` |
| 2026-11-11 | **Publicado en GitHub** (M2): público con AGPL-3.0, la guarda del repo público (`scripts/escanear.py`, cada commit escaneado), README con capturas (KWin anidado, archivos de ejemplo) y sección en inglés, temas del repo y la versión 0.1.0. Corregido al hacer las capturas: el recorte medía la foto antes de cargarla (y, reducida a 1600 px, una foto grande se recortaba mal) | `README.md`, `docs/capturas/` |
| 2026-11-11 | **Varias pantallas** (lo vio el autor: la rueda salía siempre en una): la rueda deja que KWin elija la pantalla cada vez que aparece (`wantsToBeOnActiveScreen`: la activa, la del puntero) y la residente pone una franja en cada pantalla, en el borde que no toca a otro monitor (`pantallas.js`), con el QScreen de verdad que layer-shell necesita (`pantallasQt`; desde QML, `screen` no le llegaba y la capa nacía en la principal). Comprobado en el protocolo Wayland con un KWin anidado de dos salidas: cada franja en la suya y la rueda sin fijar ninguna | `escritorio/qml/SuperposicionCapa.qml`, `escritorio/qml/pantallas.js` |
| 2026-11-11 | **Lo que el autor vio en la sesión**: una imagen abierta con Gwenview desde la rueda salía sin marco ni botones y encima de todo (no se podía cerrar): heredaba `QT_WAYLAND_SHELL_INTEGRATION=layer-shell` de Muyu y nacía como capa de superposición. Muyu quita de su entorno lo que solo le sirve a él (la capa, su carpeta en PYTHONPATH, GUI_COMUN_DIR) en cuanto crea su ventana, y `lanzar` arma el entorno de cada aplicación sin eso y en la carpeta del archivo; comprobado en un KWin anidado (Gwenview sin la variable); prueba que lo vigila | `escritorio/aplicacion.py` (`entorno_limpio`), `tests/test_escritorio.py` |
| 2026-11-11 | **La macro de LibreOffice, probada de verdad** (con `libreoffice-script-provider-python`, que el autor instaló): un LibreOffice con perfil aparte carga un documento por UNO, la macro lanza Muyu y la rueda se abre con él. Corregido: con el documento oculto o desde el editor de macros `XSCRIPTCONTEXT.getDocument()` viene vacío; la macro toma el componente actual o el primero abierto con archivo | `muyu/instalar.py` (`contenido_macro`) |
| 2026-11-11 | **Probado con uso real**: enlace de YouTube → «MP3» (avance real de yt-dlp) → «SRT» (Whisper, 26 s) por el controlador; mat2 sobre una foto con GPS, autor y número de serie (quedan 5 de 23 campos, los del formato; el original intacto); ISO real (crear, insertar y comprobar el MD5, información, montar y desmontar con udisksctl); la rueda con layer-shell en un KWin anidado, Intro lanza KOReader y «Abrir con Okular» abre el PDF (y Okular dice por D-Bus qué muestra); la residente responde en 7 ms. Corregido: «Montar ISO» solo conectaba la imagen (ahora la monta y dice dónde); la consulta a Okular, sin la introspección que podía bloquear 25 s; las aplicaciones se lanzan sin heredar la salida de Muyu | `muyu/proveedores/sistema.py`, `escritorio/controlador.py` |
| 2026-11-11 | **Nace Muyu** (M1): la rueda de Raphi mudada aquí con proveedores (Raphi, «Abrir con…», studios, sistema), tres anillos con páginas, rueda vacía con las generales, predeterminada con respaldo y vuelta, Dolphin y Krusader, atajo, franja, macro de LibreOffice; 30 pruebas | `docs/decisiones.md` M1; `tests/` |

## En curso

nada en curso

## Por hacer

- 2026-11-11 · dueño: **el autor** · lo que solo se ve en la sesión real: el doble clic en Dolphin (la rueda bajo el puntero, Intro), Meta+Ctrl+R a mitad de un arrastre tras volver a entrar, la franja del borde, arrastrar el resultado a Dolphin, y lo que necesita el teléfono (Android) o un servidor (SSH, Samba).
- 2026-11-18 · dueño: **el autor** · ver el rediseño (M3) en la sesión real: el escritorio atenuado, Intro al centro, la tarjeta al pasar por un sector y el filo de las clases; y el cambio de claro a oscuro con la rueda abierta (probado solo sin pantalla).
- 2026-11-18 · dueño: director · regenerar las capturas del README (`docs/capturas/`, en un KWin anidado) cuando el autor dé el rediseño por bueno: muestran la rueda de antes.
- 2026-11-19 · dueño: **el autor** · ¿Ñawinchay como la de siempre de los PDF (Intro de la rueda)? Hoy lo es KOReader: Intro abre con la que Muyu guardó al hacerse predeterminado (`predeterminadas.json` de su carpeta de configuración, `application/pdf`), no con la de Dolphin, que es Muyu. Se cambia ahí, a `nawinchay.desktop`, y vale en la rueda siguiente (M4).
- 2026-11-18 · dueño: director · Raphi llama «Archivos» a una clase y el proveedor `sistema` «Archivo» a otra: en el anillo exterior salen como dos clases (dos colores). Unificar el nombre en uno de los dos.
- 2026-11-11 · dueño: director · el anillo interior de una carpeta tiene un solo sector (ZIP): pensar si llevar ahí
  las herramientas más usadas de la carpeta.

## Futuro

- Un remoto privado y, si sirve, otros proveedores (los demás proyectos del espacio de trabajo con CLI).
