---
tipo: changelog
estado: activo
---
# CHANGELOG — muyu

Según [Keep a Changelog 1.1.0](https://keepachangelog.com/es-ES/1.1.0/) y [SemVer 2.0.0](https://semver.org/lang/es/).
La versión vigente se declara en `muyu/__init__.py`.

## [Unreleased]

### Changed

- 2026-11-19: el acabado de la familia (gui-comun 4.2): juntas finas entre sectores y anillos, sin costura en un anillo
  de un solo sector; ninguna palabra partida a mitad (la letra se achica lo justo si una palabra no cabe); el color de
  cada clase es un rol de la paleta elegido por su nombre, el mismo en claro y en oscuro; la tarjeta, el panel de
  opciones y el informe flotan con sombra (`BarraFlotante`); la X es neutra (`BotonCierre`; se retira `BotonCerrar`, el
  punto rojo); «Aplicar» con el relleno del acento (`BotonPrincipal`); el foco del teclado, teñido y con borde; en
  oscuro el anillo interior se distingue por luminancia (el acento rojo al 10 % daba un marrón).

### Fixed

- 2026-11-19: «Abrir con…» ve las aplicaciones instaladas y las preferencias cambiadas después de que arrancó la
  residente (decisión M4): la lista se recuerda mientras no cambie la huella de los `.desktop` y de los
  `mimeapps.list`, en lugar de para siempre. Ñawinchay no salía en la rueda de un PDF.

### Changed

- 2026-11-18: la forma propia del rediseño visual (decisión M3): la rueda sobre el escritorio atenuado; Intro, al
  centro, con el icono de la aplicación de siempre; al pasar por un sector, la tarjeta dice qué hace, su clase y qué
  hace el clic; la clase de cada herramienta, un filo de la paleta categórica de gui-comun; cero colores propios en el
  QML (los 14 `Qt.rgba`, `Qt.tint`, `Qt.darker` y el negro de la sombra, al tema); la nota de la vista previa, en su
  línea de estado y no en un mensaje en línea. `MUYU_FOCO` pone el foco del teclado en un sector en las capturas.

## [0.1.0] - 2026-11-11

Primera versión pública (decisión M2).

### Added

- 2026-11-11: varias pantallas (la rueda en la del puntero; una franja en el borde libre de cada una); las
  aplicaciones abiertas desde la rueda nacen como ventanas normales (sin heredar la capa de Muyu); «Montar ISO» monta
  de verdad; la macro de LibreOffice encuentra el documento; la guarda del repo público y las capturas del README.

- 2026-11-11: nace Muyu (decisión M1): la rueda de Raphi (R13) mudada aquí con proveedores — Raphi (por su corredor),
  «Abrir con…» (las aplicaciones del sistema, la de siempre a un Intro), los studios (Filesystem, Git, LaTeX, Quarto,
  Huella) y el sistema (63 acciones de KDE-Services: red, ISO, seguridad, Android, copias, búsquedas, sistema; sin
  MEGA); tres anillos y páginas; la rueda vacía con las herramientas generales; Muyu como aplicación predeterminada
  (con respaldo y vuelta), «Abrir en Muyu…» en Dolphin y Krusader, el atajo, la franja del borde, la macro de
  LibreOffice; limpia lo que puso la «Rueda de Raphi».
