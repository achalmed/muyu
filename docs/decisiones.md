---
tipo: decision
estado: activo
genero: explicacion
---
# Decisiones — muyu

### 2026-11-11 · M1: nace Muyu, la rueda universal; la rueda de Raphi se muda aquí

Encargo del autor: que la rueda de soltar (R13 de Raphi) sea la aplicación predeterminada de casi todos los archivos,
con «Abrir con» para las aplicaciones del sistema, que reúna las capacidades de Filesystem, Git, Huella, LaTeX y Quarto
Studio y las de KDE-Services (todas menos MEGA), y que cambie de nombre. Decidido con el autor (2026-11-11):

1. **Proyecto propio y privado**, no dentro de Raphi: Raphi es público (AGPL) y no puede integrar Huella (sensible), y
   la regla de la plataforma impide importar otros proyectos. Muyu llama a cada uno por su CLI (`suite.yml`); Raphi
   sigue siendo el motor de documentos y medios y conserva el corredor como su API de proceso.
2. **Nombre: Muyu** («círculo, giro»), en la línea quechua del ecosistema.
3. **Predeterminada con «Abrir con»**: el doble clic abre la rueda con la aplicación de siempre primero (Intro la
   abre); se respalda `mimeapps.list` y `quitar` lo devuelve todo. Fuera: carpetas, enlaces web, ejecutables, `.desktop`.
4. **KDE-Services, todo menos MEGA**: lo de documentos y medios ya estaba en el motor de Raphi; lo demás (red, ISO,
   seguridad, Android, copias, búsquedas, sistema) es el proveedor `sistema` de Muyu. Diferencias a propósito: carpetas
   cifradas con gocryptfs (EncFS está abandonado), grabar con xorriso (wodim es de 2010), el reemplazo de texto en una
   copia, y lo destructivo con confirmación.

Arquitectura: proveedores (`muyu/proveedores/`) que dicen qué ofrecen y cómo se corre; anillos por páginas; la ventana
(QML + Kirigami sobre gui-comun, layer-shell en Wayland) no nombra operaciones.

### 2026-11-11 · M2: Muyu se publica; varias pantallas

Encargo del autor: publicarlo en GitHub «para que sea mundial», con capturas y etiquetas. Revisa el punto 1 de M1
(privado): Muyu es público como Raphi (AGPL-3.0), con su guarda (`scripts/escanear.py`, el escáner de Tiqsi en cada
envío) y toda su historia, escaneada antes de salir. Nada del repo depende del espacio de trabajo: los proyectos se
encuentran por el manifiesto o al lado, y los studios del autor (privados) son proveedores opcionales. El README va en
español con una sección en inglés para quien llegue de fuera. En el mismo encargo: varias pantallas (la rueda en la del
puntero, que elige KWin; una franja por pantalla en su borde libre), visto por el autor con dos monitores.

### 2026-11-18 · M3: la forma propia en el rediseño visual de los studios

Encargo del autor (el rediseño visual de diez programas, aprobado el 2026-11-18): Muyu conserva su forma, que no es una
ventana sino la rueda sobre el escritorio; el color sale de su tema de KDE y los avisos van a las notificaciones de KDE.
Decidido al implementarlo:

1. **El escritorio, atenuado detrás de la rueda**, con el fondo del conjunto oscuro del tema (`Complementary`) al 40 %;
   se quita mientras el resultado se arrastra fuera, para ver dónde se suelta. Los sectores llevan el fondo opaco de la
   ventana y encima un velo (el acento al 10 % en «Convertir a», el texto al 4 % en «Abrir con»): así el texto de un
   sector se lee igual sobre cualquier fondo. Medido con Lliphi: texto sobre sector 13,5 : 1 (claro) y 11,3 : 1
   (oscuro); el resaltado, 5,4 y 4,6 : 1.
2. **Intro, al centro**: con nada elegido, el borde del centro toma el acento y debajo del nombre va el icono de la
   aplicación de siempre con «Intro» (un clic hace lo mismo). Con un sector en el foco del teclado, Intro es de ese sector.
3. **Al pasar por un sector**, la tarjeta de abajo dice su icono y título, su clase, lo que hace (con el color del
   texto: es lo que se viene a leer) y qué hace el clic o, con el teclado, Intro y Espacio. Lo que falta en la máquina
   va con el icono de aviso y el texto normal: el neutro del tema no llega a 3 : 1 sobre el fondo claro.
4. **La clase de cada herramienta** (Seguridad, Editar, Organizar…: el anillo exterior mezcla las de Raphi, los studios y
   el sistema) es un filo en el borde de afuera del sector, del color de `PaletaCategorica` de gui-comun (se deriva del
   acento del tema y cambia con él), y el mismo punto en la tarjeta. Solo si en el anillo hay más de una clase; nunca
   el tono 0, que es el acento del resaltado. Los colores se reparten por página: «Más» puede cambiar el de una clase.
5. **Cero colores propios**: los 14 `Qt.rgba` pasan a colores del tema con `Qt.alpha`; tampoco quedan `Qt.tint`,
   `Qt.darker` ni el negro de la sombra (`tests/test_nucleo.py` lo vigila). La cruz del botón de cerrar va en el texto
   sobre el acento (4,3 : 1 sobre el rojo negativo, en claro y en oscuro).
6. **Avisos**: un trabajo que acaba con la rueda cerrada va a las notificaciones de KDE (ya era así). Con la rueda a la
   vista, la tarjeta de abajo hace de barra de estado de la rueda (lo efímero: «Copiado», «Listo»); el resultado con
   sus acciones queda en el centro. La nota de la vista previa sin calcular deja el `InlineMessage` (no pide decisión)
   y pasa a la línea de estado de la vista.

