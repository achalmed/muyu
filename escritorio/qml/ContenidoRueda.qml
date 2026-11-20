// ContenidoRueda — la rueda de Muyu: el centro (lo que se suelta, el trabajo en curso, el resultado que se arrastra
// fuera), el anillo interior «Convertir a», el exterior «Herramientas», la tarjeta de abajo (qué hace el sector bajo el
// puntero, el mensaje, Abrir · Mostrar · Deshacer · Volver) y el panel de opciones. Todo lo que ofrece sale del motor
// (`rueda.interior`, `rueda.exterior`): aquí no se nombra ninguna operación.
//
// Se usa con el ratón (clic: correr; clic derecho: con opciones), soltando encima (desde Dolphin, Krusader o el escritorio)
// y con el teclado: ← → recorren los sectores, Intro corre, Menú o Espacio abre las opciones, 1–9 eligen en el anillo
// interior, Retroceso vuelve al archivo anterior, Ctrl+Z deshace, Esc cierra (un trabajo en curso sigue y avisa al acabar).
//
// La forma (rediseño del 2026-11-18): no es una ventana, es la rueda sobre el escritorio atenuado. Intro, al centro, abre
// con lo de siempre (el centro lo dice con el icono de esa aplicación); al pasar por un sector, la tarjeta de abajo
// dice qué hace, de qué clase es y qué hace el clic. Todo color sale del tema (Kirigami.Theme); el filo de la clase de
// cada herramienta, de la paleta categórica de gui-comun, que también se deriva del tema.
import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import QtQuick.Effects
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import GuiComun

FocusScope {
    id: raiz
    signal cerrar()

    readonly property real u: Kirigami.Units.gridUnit
    readonly property real r0: u * 4.4                 // el centro
    // la junta entre anillos y entre sectores: un filete fino del tema (antes, 5 px por donde se veía el disco translúcido
    // de la sombra: rayas gruesas color pizarra que hacían de la rueda un diagrama de tarta)
    readonly property real junta: 1.5
    readonly property real r1a: r0 + junta             // anillo interior
    readonly property real r1b: u * 8.4
    readonly property real r2a: r1b + junta            // anillo exterior
    readonly property real r2b: u * 13
    readonly property real r3a: r2b + junta            // anillo de afuera: «Abrir con…», solo iconos
    readonly property real r3b: r2b + u * 2.7
    readonly property real borde: rueda.apps.length ? r3b : r2b
    readonly property real margen: u * 1.5
    // el centro de la rueda: el de la ventana hasta que el puntero dice dónde está (solo justo al aparecer)
    property point puesto
    property bool colocada: false
    property bool aTiempo: true
    readonly property point centro: colocada ? puesto : Qt.point(width / 2, height / 2 - u * 2)
    property var hover: null                           // {anillo, indice, clave}
    property int foco: -1                              // el sector del teclado, en orden: interior y luego exterior
    property var panel: null                           // el sector cuyas opciones están abiertas
    property bool verInforme: false                    // el panel con lo que dijo una herramienta de información
    readonly property bool ampliado: panel !== null && panelOpciones.ampliado
    readonly property var todos: rueda.apps.map((s, i) => ({anillo: "apps", indice: i, s: s})).concat(rueda.interior.map((s, i) => ({anillo: "interior", indice: i, s: s})))
                                .concat(rueda.exterior.map((s, i) => ({anillo: "exterior", indice: i, s: s})))
    readonly property var sectorVisto: hover ? (hover.anillo === "interior" ? rueda.interior[hover.indice]
                                              : hover.anillo === "apps" ? rueda.apps[hover.indice] : rueda.exterior[hover.indice])
                                     : (foco >= 0 && foco < todos.length ? todos[foco].s : null)
    readonly property string anilloVisto: hover ? hover.anillo : (foco >= 0 && foco < todos.length ? todos[foco].anillo : "")
    readonly property color claseVista: sectorVisto && anilloVisto === "exterior" ? colorClase(sectorVisto.categoria) : "transparent"
    // la aplicación de siempre (la que abre Intro con nada elegido): su sector del anillo de afuera
    readonly property var deSiempre: rueda.apps.find(a => a.predeterminada) || null
    readonly property bool introAlCentro: deSiempre !== null && hover === null && foco < 0 && rueda.estado !== "corriendo"
    // las clases de las herramientas (el anillo exterior mezcla las de Raphi, los studios y el sistema): si hay más de
    // una, cada sector lleva el filo del color de la suya
    readonly property var clases: {
        const vistas = []
        for (const s of rueda.exterior)
            if (!s.mas && s.categoria && vistas.indexOf(s.categoria) < 0)
                vistas.push(s.categoria)
        return vistas.length > 1 ? vistas : []
    }
    // el color de una clase, el mismo en claro y en oscuro y en cada rueda: un rol con significado de la paleta de gui-comun
    // elegido por el nombre de la clase (antes, el orden en que aparecía y el tono girado desde el acento: «Medios» era
    // violeta en claro y amarillo en oscuro). Nunca el rojo, que en Lliphi Oscuro es el acento (el resaltado y el foco).
    readonly property var rolesClase: ["azul", "verde", "morado", "dorado", "cian"]
    function colorClase(categoria) {
        if (clases.indexOf(categoria) < 0)
            return "transparent"
        let h = 0
        for (let k = 0; k < categoria.length; ++k)
            h = (h * 31 + categoria.charCodeAt(k)) % 9973
        return paleta.rol(rolesClase[h % rolesClase.length])
    }
    // el ángulo (en grados) que ocupa la junta en un radio: la misma junta fina en el borde de cada anillo
    function huelgo(radio) { return raiz.junta / Math.max(1, radio) * 180 / Math.PI }
    readonly property bool oscuroTema: Kirigami.ColorUtils.brightnessForColor(Kirigami.Theme.backgroundColor) === Kirigami.ColorUtils.Dark
    // el color de los filetes: el fondo apenas mezclado con el texto
    readonly property color filete: Kirigami.ColorUtils.linearInterpolation(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, oscuroTema ? 0.2 : 0.14)
    PaletaCategorica { id: paleta }
    // el conjunto de colores oscuro del tema (Complementary): el velo sobre el escritorio y la sombra de la rueda
    Item { id: oscuro; visible: false; Kirigami.Theme.colorSet: Kirigami.Theme.Complementary; Kirigami.Theme.inherit: false }

    focus: true

    // solo en las capturas del README (MUYU_FONDO): un escritorio de mentira detrás, con los colores del tema
    Rectangle {
        anchors.fill: parent
        visible: fondoCaptura
        z: -2
        color: Kirigami.Theme.backgroundColor
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.alpha(Kirigami.Theme.highlightColor, 0.45) }
                GradientStop { position: 1; color: Qt.alpha(Kirigami.Theme.alternateBackgroundColor, 0.6) }
            }
        }
    }
    // el escritorio, atenuado: la rueda se lee sobre cualquier fondo (se quita mientras el resultado se arrastra fuera,
    // para ver bien dónde se suelta)
    Rectangle {
        anchors.fill: parent
        z: -1
        color: Qt.alpha(oscuro.Kirigami.Theme.backgroundColor, 0.4)
        opacity: asa.Drag.active ? 0 : rueda_.opacity
        Behavior on opacity { NumberAnimation { duration: Kirigami.Units.shortDuration } }
    }

    // --- al mostrarse: bajo el puntero, si llega pronto (Wayland manda la posición al aparecer)
    function preparar() {
        colocada = false
        aTiempo = true
        hover = null
        foco = -1
        panel = null
        colocacion.restart()
        aparecer.restart()
        rueda.refrescarOkular()
        raiz.forceActiveFocus()
    }
    function colocar(x, y) {
        if (colocada || !aTiempo || width === 0 || Qt.platform.pluginName === "offscreen")   // sin pantalla no hay puntero
            return
        const rx = borde + margen, abajo = u * 6
        puesto = Qt.point(Math.max(rx, Math.min(width - rx, x)), Math.max(rx, Math.min(height - rx - abajo, y)))
        colocada = true
    }
    Timer { id: colocacion; interval: 600; onTriggered: raiz.aTiempo = false }
    Component.onCompleted: { preparar(); Qt.callLater(abrirPrueba) }

    // pruebas y capturas: MUYU_PANEL=exterior:2 abre las opciones de ese sector en cuanto hay anillos; MUYU_FOCO=exterior:2
    // pone ahí el foco del teclado (la tarjeta dice qué hace, como al pasar el puntero, que sin pantalla no hay)
    function abrirPrueba() {
        if (pruebaFoco !== "" && rueda.estado === "lista" && raiz.foco < 0) {
            const [anillo, i] = pruebaFoco.split(":")
            const base = anillo === "apps" ? 0 : anillo === "interior" ? rueda.apps.length : rueda.apps.length + rueda.interior.length
            if (base + Number(i) < raiz.todos.length)
                raiz.foco = base + Number(i)
        }
        if (pruebaPanel === "" || rueda.estado !== "lista" || raiz.panel)
            return
        const partes = pruebaPanel.split(":"), lista = partes[0] === "interior" ? rueda.interior : rueda.exterior
        if (lista.length > Number(partes[1])) {
            raiz.panel = rueda.sector(lista[Number(partes[1])].clave)
            panelOpciones.ampliado = partes[2] === "ampliado"
        }
    }

    // --- geometría
    function sectorEn(x, y) {
        const dx = x - centro.x, dy = y - centro.y, d = Math.sqrt(dx * dx + dy * dy)
        let anillo = "", lista = []
        if (d < r0)
            return {anillo: "centro", indice: -1, clave: ""}
        if (d >= r1a - 2 && d <= r1b + 2) { anillo = "interior"; lista = rueda.interior }
        else if (d >= r2a - 2 && d <= r2b + 2) { anillo = "exterior"; lista = rueda.exterior }
        else if (d >= r3a - 2 && d <= r3b + 2) { anillo = "apps"; lista = rueda.apps }
        if (!anillo || lista.length === 0)
            return null
        const paso = 360 / lista.length
        const a = ((Math.atan2(dx, -dy) * 180 / Math.PI) + 360 + paso / 2) % 360
        const i = Math.min(lista.length - 1, Math.floor(a / paso))
        return {anillo: anillo, indice: i, clave: lista[i].clave}
    }
    // lo que trae un arrastre: sus URL (archivos de Dolphin, un enlace del navegador) o los enlaces de un texto
    function soltado(evento) {
        if (evento.hasUrls && evento.urls.length)
            return evento.urls.map(u => String(u))
        if (evento.hasText)
            return String(evento.text).split(/\s+/).filter(t => /^https?:\/\//.test(t))
        return []
    }
    function dentro(x, y) {
        const dx = x - centro.x, dy = y - centro.y
        return Math.sqrt(dx * dx + dy * dy) <= borde + 4
    }
    function elegir(clave, conOpciones) {
        if (clave)
            rueda.elegir(clave, conOpciones)
    }

    // --- con el panel abierto, si no cabe a ningún lado de la rueda, la rueda se aparta
    onPanelChanged: if (panel) { verInforme = false; Qt.callLater(acomodar) }
    function acomodar() {
        const ancho = panelOpciones.width, hace = borde * 2 + u + ancho + margen * 2
        const derecha = centro.x + borde + u + ancho + margen <= width
        const izquierda = centro.x - borde - u - ancho >= margen
        if (width >= hace && !derecha && !izquierda) {
            puesto = Qt.point(margen + borde + (width - hace) / 2, centro.y)
            colocada = true
        }
    }

    // --- pedir opciones: el panel
    Connections {
        target: rueda
        function onAbierto(nombre) { raiz.cerrar() }
        function onPedirOpciones(sector) { raiz.panel = sector }
        function onCambiada() {
            if (raiz.foco >= raiz.todos.length)
                raiz.foco = -1
            raiz.abrirPrueba()
        }
    }

    // --- el puntero sobre la ventana: elegir, cerrar fuera
    MouseArea {
        id: puntero
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onPositionChanged: mouse => {
            raiz.colocar(mouse.x, mouse.y)
            const s = raiz.sectorEn(mouse.x, mouse.y)
            raiz.hover = s && s.clave ? s : null
        }
        onExited: raiz.hover = null
        onClicked: mouse => {
            const s = raiz.sectorEn(mouse.x, mouse.y)
            if (s && s.clave)
                raiz.elegir(s.clave, mouse.button === Qt.RightButton)
            else if (!s && !raiz.dentro(mouse.x, mouse.y) && !tarjeta.contains(mapToItem(tarjeta, mouse.x, mouse.y)))
                raiz.cerrar()
        }
    }

    // --- lo que se suelta encima (de Dolphin, de Krusader, del escritorio o el resultado de la propia rueda)
    DropArea {
        anchors.fill: parent
        onEntered: drag => {
            raiz.colocar(drag.x, drag.y)
            const lista = raiz.soltado(drag)
            if (lista.length)
                rueda.cargar(lista)
            drag.accept(Qt.CopyAction)
        }
        onPositionChanged: drag => {
            const s = raiz.sectorEn(drag.x, drag.y)
            raiz.hover = s && s.clave ? s : null
            if (raiz.hover && raiz.hover.clave.startsWith("mas:") || raiz.hover && raiz.hover.clave.startsWith("volver:"))
                resorte.restart()
            else
                resorte.stop()
        }
        onExited: { raiz.hover = null; resorte.stop() }
        onDropped: drop => {
            const lista = raiz.soltado(drop)
            if (lista.length)
                rueda.cargar(lista)
            const s = raiz.sectorEn(drop.x, drop.y)
            raiz.hover = null
            if (s && s.clave)
                raiz.elegir(s.clave, false)
            drop.accept(Qt.CopyAction)
        }
    }
    Timer { id: resorte; interval: 650; onTriggered: if (raiz.hover) rueda.elegir(raiz.hover.clave, false) }   // «Más» se abre al pasar encima arrastrando

    // --- la rueda
    Item {
        id: rueda_
        x: raiz.centro.x - raiz.borde
        y: raiz.centro.y - raiz.borde
        width: raiz.borde * 2
        height: width
        transformOrigin: Item.Center
        visible: opacity > 0 && !raiz.ampliado
        Behavior on x { enabled: raiz.colocada; NumberAnimation { duration: Kirigami.Units.shortDuration; easing.type: Easing.OutCubic } }
        Behavior on y { enabled: raiz.colocada; NumberAnimation { duration: Kirigami.Units.shortDuration; easing.type: Easing.OutCubic } }
        ParallelAnimation {
            id: aparecer
            NumberAnimation { target: rueda_; property: "scale"; from: 0.82; to: 1; duration: Kirigami.Units.longDuration; easing.type: Easing.OutBack }
            NumberAnimation { target: rueda_; property: "opacity"; from: 0; to: 1; duration: Kirigami.Units.shortDuration }
        }

        // la sombra de toda la rueda
        Rectangle {
            id: disco
            anchors.fill: parent
            radius: width / 2
            color: raiz.filete
            visible: false
        }
        MultiEffect {
            source: disco
            anchors.fill: disco
            shadowEnabled: true
            shadowBlur: 1.0
            shadowOpacity: 0.45
            shadowVerticalOffset: raiz.u * 0.3
            shadowColor: oscuro.Kirigami.Theme.backgroundColor
        }

        readonly property real c: raiz.borde
        Repeater {
            model: rueda.interior
            delegate: Sector {
                rotulo: false
                required property var modelData
                required property int index
                anchors.fill: parent
                cx: rueda_.c; cy: rueda_.c
                radioIn: raiz.r1a; radioOut: raiz.r1b
                readonly property real paso: 360 / Math.max(1, rueda.interior.length)
                inicio: rueda.interior.length === 1 ? -90 : -90 - paso / 2 + index * paso + raiz.huelgo(raiz.r1a) / 2
                barrido: rueda.interior.length === 1 ? 360 : paso - raiz.huelgo(raiz.r1a)
                icono: modelData.icono
                etiqueta: modelData.etiqueta
                especial: modelData.mas
                apagado: modelData.faltan.length > 0
                tinte: raiz.oscuroTema ? Kirigami.Theme.textColor : Kirigami.Theme.highlightColor; velo: raiz.oscuroTema ? 0.06 : 0.10   // en oscuro, por luminancia: el acento rojo al 10 % daba un marrón
                resaltado: raiz.hover !== null && raiz.hover.anillo === "interior" && raiz.hover.indice === index
                enFoco: raiz.foco === rueda.apps.length + index
            }
        }
        Repeater {
            model: rueda.exterior
            delegate: Sector {
                rotulo: false
                required property var modelData
                required property int index
                anchors.fill: parent
                cx: rueda_.c; cy: rueda_.c
                radioIn: raiz.r2a; radioOut: raiz.r2b
                readonly property real paso: 360 / Math.max(1, rueda.exterior.length)
                inicio: rueda.exterior.length === 1 ? -90 : -90 - paso / 2 + index * paso + raiz.huelgo(raiz.r2a) / 2
                barrido: rueda.exterior.length === 1 ? 360 : paso - raiz.huelgo(raiz.r2a)
                icono: modelData.icono
                etiqueta: modelData.etiqueta
                especial: modelData.mas
                apagado: modelData.faltan.length > 0
                marca: raiz.colorClase(modelData.categoria)
                resaltado: raiz.hover !== null && raiz.hover.anillo === "exterior" && raiz.hover.indice === index
                enFoco: raiz.foco === rueda.apps.length + rueda.interior.length + index
            }
        }

        Repeater {
            model: rueda.apps
            delegate: Sector {
                required property var modelData
                required property int index
                rotulo: false
                anchors.fill: parent
                cx: rueda_.c; cy: rueda_.c
                radioIn: raiz.r3a; radioOut: raiz.r3b
                readonly property real paso: 360 / Math.max(1, rueda.apps.length)
                inicio: rueda.apps.length === 1 ? -90 : -90 - paso / 2 + index * paso + raiz.huelgo(raiz.r3a) / 2
                barrido: rueda.apps.length === 1 ? 360 : paso - raiz.huelgo(raiz.r3a)
                icono: modelData.icono
                etiqueta: ""
                soloIcono: true
                marcado: modelData.predeterminada
                especial: modelData.mas
                tinte: Kirigami.Theme.textColor; velo: 0.04
                resaltado: raiz.hover !== null && raiz.hover.anillo === "apps" && raiz.hover.indice === index
                enFoco: raiz.foco === index
            }
        }
        // las etiquetas, encima de todas las formas
        Repeater {
            model: rueda.apps
            delegate: Sector {
                required property var modelData
                required property int index
                forma: false
                anchors.fill: parent
                cx: rueda_.c; cy: rueda_.c
                radioIn: raiz.r3a; radioOut: raiz.r3b
                readonly property real paso: 360 / Math.max(1, rueda.apps.length)
                inicio: rueda.apps.length === 1 ? -90 : -90 - paso / 2 + index * paso + raiz.huelgo(raiz.r3a) / 2
                barrido: rueda.apps.length === 1 ? 360 : paso - raiz.huelgo(raiz.r3a)
                icono: modelData.icono
                etiqueta: ""
                soloIcono: true
                marcado: modelData.predeterminada
                especial: modelData.mas
                tinte: Kirigami.Theme.textColor; velo: 0.04
                resaltado: raiz.hover !== null && raiz.hover.anillo === "apps" && raiz.hover.indice === index
                enFoco: raiz.foco === index
            }
        }
        Repeater {
            model: rueda.interior
            delegate: Sector {
                forma: false
                required property var modelData
                required property int index
                anchors.fill: parent
                cx: rueda_.c; cy: rueda_.c
                radioIn: raiz.r1a; radioOut: raiz.r1b
                readonly property real paso: 360 / Math.max(1, rueda.interior.length)
                inicio: rueda.interior.length === 1 ? -90 : -90 - paso / 2 + index * paso + raiz.huelgo(raiz.r1a) / 2
                barrido: rueda.interior.length === 1 ? 360 : paso - raiz.huelgo(raiz.r1a)
                icono: modelData.icono
                etiqueta: modelData.etiqueta
                especial: modelData.mas
                apagado: modelData.faltan.length > 0
                tinte: raiz.oscuroTema ? Kirigami.Theme.textColor : Kirigami.Theme.highlightColor; velo: raiz.oscuroTema ? 0.06 : 0.10   // en oscuro, por luminancia: el acento rojo al 10 % daba un marrón
                resaltado: raiz.hover !== null && raiz.hover.anillo === "interior" && raiz.hover.indice === index
                enFoco: raiz.foco === rueda.apps.length + index
            }
        }
        Repeater {
            model: rueda.exterior
            delegate: Sector {
                forma: false
                required property var modelData
                required property int index
                anchors.fill: parent
                cx: rueda_.c; cy: rueda_.c
                radioIn: raiz.r2a; radioOut: raiz.r2b
                readonly property real paso: 360 / Math.max(1, rueda.exterior.length)
                inicio: rueda.exterior.length === 1 ? -90 : -90 - paso / 2 + index * paso + raiz.huelgo(raiz.r2a) / 2
                barrido: rueda.exterior.length === 1 ? 360 : paso - raiz.huelgo(raiz.r2a)
                icono: modelData.icono
                etiqueta: modelData.etiqueta
                especial: modelData.mas
                apagado: modelData.faltan.length > 0
                resaltado: raiz.hover !== null && raiz.hover.anillo === "exterior" && raiz.hover.indice === index
                enFoco: raiz.foco === rueda.apps.length + rueda.interior.length + index
            }
        }

        // el anillo vacío mientras llegan las opciones (o si no hay ninguna)
        Rectangle {
            visible: rueda.interior.length === 0 && rueda.exterior.length === 0
            anchors.centerIn: parent
            width: raiz.borde * 2; height: width; radius: width / 2
            color: Qt.alpha(Kirigami.Theme.backgroundColor, 0.9)
            border.color: Kirigami.Theme.highlightColor
            border.width: rueda.estado === "vacia" ? 2 : 0
            QQC2.Label {
                anchors.horizontalCenter: parent.horizontalCenter
                y: parent.height - raiz.u * 3.2
                text: rueda.estado === "cargando" ? "Preguntando al motor…" : "Suelta un archivo o una carpeta"
            }
        }

        // --- el centro
        Rectangle {
            id: centro_
            anchors.centerIn: parent
            width: raiz.r0 * 2; height: width; radius: width / 2
            color: Kirigami.Theme.backgroundColor
            // el borde dice qué pasa en el centro: hecho, error, o que Intro abre aquí con lo de siempre
            border.color: rueda.estado === "hecha" ? Kirigami.Theme.positiveTextColor
                        : rueda.estado === "error" ? Kirigami.Theme.negativeTextColor
                        : raiz.introAlCentro ? Kirigami.Theme.highlightColor : "transparent"
            border.width: 2
            Behavior on border.color { ColorAnimation { duration: Kirigami.Units.shortDuration } }

            // la miniatura (o el icono del tipo) — se arrastra fuera
            Item {
                id: miniatura
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -raiz.u * (raiz.deSiempre ? 1.0 : 0.6)
                width: raiz.r0 * (raiz.deSiempre ? 0.95 : 1.05); height: width
                visible: rueda.estado !== "corriendo" && rueda.estado !== "cargando"
                Image {
                    id: imagen
                    anchors.fill: parent
                    visible: rueda.primeraEsImagen && status === Image.Ready
                    source: rueda.primeraEsImagen ? rueda.url(rueda.primera) : ""
                    sourceSize.width: 256
                    fillMode: Image.PreserveAspectFit
                    asynchronous: true
                    autoTransform: true
                    cache: false
                }
                Kirigami.Icon {
                    anchors.fill: parent
                    anchors.margins: raiz.u * 0.4
                    visible: !imagen.visible
                    source: rueda.estado === "error" ? "dialog-error" : rueda.icono
                }
                Rectangle {        // cuántos
                    visible: rueda.cuantos > 1
                    anchors.right: parent.right; anchors.top: parent.top
                    width: Math.max(height, cuenta.implicitWidth + 8); height: raiz.u * 1.1; radius: height / 2
                    color: Kirigami.Theme.highlightColor
                    QQC2.Label { id: cuenta; anchors.centerIn: parent; text: rueda.cuantos; color: Kirigami.Theme.highlightedTextColor; font.pointSize: Kirigami.Theme.smallFont.pointSize }
                }
                Kirigami.Icon {    // listo
                    visible: rueda.estado === "hecha" || rueda.estado === "informe"
                    anchors.right: parent.right; anchors.bottom: parent.bottom
                    width: Kirigami.Units.iconSizes.smallMedium; height: width
                    source: "emblem-success"
                }
            }
            QQC2.Label {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: miniatura.bottom
                anchors.topMargin: 2
                width: raiz.r0 * 1.6
                horizontalAlignment: Text.AlignHCenter
                visible: miniatura.visible
                text: rueda.texto
                elide: Text.ElideMiddle
                font.pointSize: Kirigami.Theme.smallFont.pointSize
            }
            // Intro, al centro: abre con lo de siempre (el icono de esa aplicación; un clic hace lo mismo)
            QQC2.ToolButton {
                id: intro
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: raiz.u * 0.35
                visible: miniatura.visible && raiz.deSiempre !== null && rueda.cuantos > 0
                icon.name: raiz.deSiempre ? raiz.deSiempre.icono : ""
                text: "Intro"
                display: QQC2.AbstractButton.TextBesideIcon
                flat: true
                font.pointSize: Kirigami.Theme.smallFont.pointSize
                onClicked: rueda.abrirPredeterminada()
                Accessible.name: raiz.deSiempre ? "Abrir con " + raiz.deSiempre.etiqueta + " (Intro)" : ""
                QQC2.ToolTip.text: Accessible.name
                QQC2.ToolTip.visible: hovered
                QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
            }
            // el asa invisible del arrastre hacia fuera (a Dolphin, al escritorio, a otra app o a un sector)
            Item {
                id: asa
                width: miniatura.width; height: miniatura.height
                x: miniatura.x; y: miniatura.y
                enabled: rueda.cuantos > 0 && miniatura.visible
                Drag.active: arrastre.drag.active
                Drag.dragType: Drag.Automatic
                Drag.supportedActions: Qt.CopyAction
                Drag.mimeData: ({"text/uri-list": rueda.uriList})
                Drag.onDragStarted: {
                    const p = rueda_.mapToItem(raiz, 0, 0)
                    ventanaRueda.soloCirculo(Math.round(p.x), Math.round(p.y), Math.round(rueda_.width), Math.round(rueda_.height))
                }
                Drag.onDragFinished: dropAction => {
                    ventanaRueda.todaLaPantalla()
                    asa.x = miniatura.x; asa.y = miniatura.y
                }
                MouseArea {
                    id: arrastre
                    anchors.fill: parent
                    drag.target: asa
                    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                    onPressed: miniatura.grabToImage(r => asa.Drag.imageSource = r.url)
                    onDoubleClicked: rueda.abrirPredeterminada()
                    QQC2.ToolTip.visible: containsMouse && !pressed
                    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
                    QQC2.ToolTip.text: "Arrástralo a Dolphin, al escritorio o a otra aplicación (doble clic: abrir)"
                    hoverEnabled: true
                }
            }

            // trabajando: el anillo de progreso y cancelar
            Shape {
                anchors.fill: parent
                visible: rueda.estado === "corriendo" && rueda.progreso > 0
                preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    fillColor: "transparent"
                    strokeColor: Kirigami.Theme.highlightColor
                    strokeWidth: 5
                    capStyle: ShapePath.RoundCap
                    PathAngleArc { centerX: raiz.r0; centerY: raiz.r0; radiusX: raiz.r0 - 6; radiusY: raiz.r0 - 6; startAngle: -90; sweepAngle: rueda.progreso * 3.6 }
                }
            }
            QQC2.BusyIndicator {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -raiz.u * 0.6
                running: visible
                visible: rueda.estado === "cargando" || (rueda.estado === "corriendo" && rueda.progreso === 0)
            }
            ColumnLayout {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: raiz.u * (rueda.progreso === 0 ? 1.6 : 0)
                visible: rueda.estado === "corriendo"
                spacing: 0
                QQC2.Label { Layout.alignment: Qt.AlignHCenter; visible: rueda.progreso > 0; text: rueda.progreso + " %"; font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.4; font.weight: Font.DemiBold }
                QQC2.ToolButton {
                    Layout.alignment: Qt.AlignHCenter
                    icon.name: "process-stop"
                    text: "Cancelar"
                    display: QQC2.AbstractButton.IconOnly
                    onClicked: rueda.cancelar()
                    QQC2.ToolTip.text: text; QQC2.ToolTip.visible: hovered
                }
            }
        }
    }

    // --- la tarjeta de abajo: qué hace lo que está bajo el puntero, el mensaje, las acciones del resultado
    Item {
        id: tarjeta
        width: Math.min(raiz.borde * 2, raiz.width - raiz.margen * 2)
        x: Math.max(raiz.margen, Math.min(raiz.width - width - raiz.margen, raiz.centro.x - width / 2))
        y: raiz.centro.y + raiz.borde + raiz.u * 0.6
        height: columna.implicitHeight + raiz.u
        opacity: rueda_.opacity
        // la superficie flotante de la familia (radio, borde y sombra del tema), como la rueda tiene la suya
        BarraFlotante { anchors.fill: parent }
        visible: raiz.panel === null                     // con el panel abierto, el panel dice lo mismo (y no se tapan)
        ColumnLayout {
            id: columna
            anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
            anchors.margins: raiz.u * 0.5
            spacing: 2
            // la primera línea: el icono y el título de lo que está bajo el puntero (o el estado de la rueda), y su clase
            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
                Kirigami.Icon {
                    visible: raiz.sectorVisto !== null || rueda.estado === "error"
                    source: raiz.sectorVisto ? raiz.sectorVisto.icono : "dialog-error"
                    Layout.preferredWidth: Kirigami.Units.iconSizes.small
                    Layout.preferredHeight: Layout.preferredWidth
                }
                QQC2.Label {
                    Layout.fillWidth: true
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                    text: raiz.sectorVisto ? raiz.sectorVisto.titulo + (raiz.sectorVisto.junta ? " · todos en uno" : "")
                        : rueda.estado === "hecha" ? "Listo: " + rueda.mensaje
                        : rueda.estado === "corriendo" ? rueda.mensaje
                        : rueda.estado === "error" ? "No se pudo"
                        : rueda.estado === "vacia" ? "Muyu"
                        : rueda.cadena
                }
                // la clase (Seguridad, PDF, Studios…): el punto lleva el color del filo de su sector
                Rectangle {
                    visible: raiz.claseVista.a > 0
                    implicitWidth: Kirigami.Units.smallSpacing * 2.5
                    implicitHeight: implicitWidth
                    radius: width / 2
                    color: raiz.claseVista
                    border.width: 1
                    border.color: Kirigami.ColorUtils.linearInterpolation(raiz.claseVista, Kirigami.Theme.textColor, 0.3)
                    Accessible.ignored: true
                }
                QQC2.Label {
                    visible: raiz.claseVista.a > 0
                    text: raiz.sectorVisto ? raiz.sectorVisto.categoria : ""
                    font.pointSize: Kirigami.Theme.smallFont.pointSize
                }
            }
            // lo que hace (con el color del texto: es lo que se viene a leer), o lo que le falta a la máquina
            RowLayout {
                Layout.fillWidth: true
                spacing: Kirigami.Units.smallSpacing
                visible: descripcion.text !== ""
                Kirigami.Icon {
                    readonly property bool falta: raiz.sectorVisto !== null && raiz.sectorVisto.faltan.length > 0
                    visible: falta
                    source: "dialog-warning"
                    Layout.preferredWidth: Kirigami.Units.iconSizes.small
                    Layout.preferredHeight: Layout.preferredWidth
                    Layout.alignment: Qt.AlignTop
                }
                QQC2.Label {
                    id: descripcion
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                    text: raiz.sectorVisto ? (raiz.sectorVisto.faltan.length ? "Falta en esta máquina: " + raiz.sectorVisto.faltan.join(", ") : raiz.sectorVisto.descripcion)
                        : rueda.estado === "vacia" ? "Arrastra aquí un archivo desde Dolphin, Krusader o el escritorio, o un enlace desde el navegador (o pégalo con Ctrl+V), y suéltalo sobre lo que quieras hacer."
                        : rueda.estado === "hecha" ? "Arrástralo desde el centro a donde quieras, o sigue: los anillos ya son para el resultado."
                        : rueda.estado === "lista" ? (rueda.mensaje || ((raiz.deSiempre ? "Intro abre con " + raiz.deSiempre.etiqueta + ". " : rueda.predeterminada ? "Intro abre con " + rueda.predeterminada + ". " : "")
                                                     + (rueda.apps.length ? "Afuera: abrir con otra aplicación. " : "")
                                                     + "Interior: " + (rueda.sonEnlaces ? "la calidad" : "convertir") + ". Exterior: herramientas."))
                        : rueda.mensaje
                }
            }
            // qué hace el clic (con el puntero) o Intro (con el teclado) en ese sector: la pista, en letra pequeña
            QQC2.Label {
                readonly property bool teclado: raiz.hover === null
                Layout.fillWidth: true
                visible: raiz.sectorVisto !== null && raiz.sectorVisto.faltan.length === 0
                elide: Text.ElideRight
                font.pointSize: Kirigami.Theme.smallFont.pointSize
                text: !raiz.sectorVisto ? ""
                    : (teclado ? "Intro: " : "Clic: ") + (raiz.sectorVisto.mas ? (raiz.sectorVisto.clave.startsWith("volver:") ? "la página anterior" : "las que siguen, en el mismo anillo")
                       : raiz.sectorVisto.anillo === "apps" ? "abrir"
                       : raiz.sectorVisto.pide ? "pide sus opciones antes de hacerlo"
                       : "hacerlo · " + (teclado ? "Espacio" : "clic derecho") + ": con opciones")
            }
            Repeater {
                model: rueda.estado === "vacia" && !raiz.sectorVisto ? rueda.okular.slice(0, 3) : []
                delegate: QQC2.ToolButton {
                    required property var modelData
                    Layout.fillWidth: true
                    icon.name: "okular"
                    text: "Desde Okular: " + modelData.nombre + (modelData.pagina ? " (pág. " + modelData.pagina + ")" : "")
                    onClicked: rueda.cargar([modelData.ruta])
                }
            }
            RowLayout {
                Layout.fillWidth: true
                visible: !raiz.sectorVisto && (rueda.estado === "hecha" || rueda.hayHistorial || rueda.cuantos > 0)
                spacing: 0
                QQC2.ToolButton { icon.name: "document-open"; text: "Abrir"; visible: rueda.cuantos > 0 && !rueda.sonEnlaces; onClicked: rueda.abrirPredeterminada() }
                QQC2.ToolButton { icon.name: "okular"; text: "Okular"; display: QQC2.AbstractButton.IconOnly
                                  visible: rueda.cuantos === 1 && rueda.primera.toLowerCase().endsWith(".pdf"); onClicked: rueda.abrirEnOkular(rueda.primera)
                                  QQC2.ToolTip.text: "Abrir en Okular"; QQC2.ToolTip.visible: hovered }
                QQC2.ToolButton { icon.name: "mail-message-new"; text: "Enviar"; display: QQC2.AbstractButton.IconOnly
                                  visible: rueda.estado === "hecha"; onClicked: rueda.enviarPorCorreo()
                                  QQC2.ToolTip.text: "Enviar por correo"; QQC2.ToolTip.visible: hovered }
                QQC2.ToolButton { icon.name: "edit-copy"; text: "Copiar"; display: QQC2.AbstractButton.IconOnly
                                  visible: rueda.cuantos > 0 && !rueda.sonEnlaces; onClicked: rueda.copiarArchivos()
                                  QQC2.ToolTip.text: "Copiar el archivo (para pegarlo en Dolphin o en un chat)"; QQC2.ToolTip.visible: hovered }
                QQC2.ToolButton { icon.name: "system-file-manager"; text: "Mostrar"; visible: rueda.cuantos > 0 && !rueda.sonEnlaces; onClicked: escritorio.mostrarEnDolphin(rueda.primera) }
                Item { Layout.fillWidth: true }
                QQC2.ToolButton { icon.name: "go-previous"; text: "Volver"; visible: rueda.hayHistorial && rueda.estado !== "corriendo"; onClicked: rueda.volver()
                                  QQC2.ToolTip.text: "Al archivo anterior, sin borrar nada (Retroceso)"; QQC2.ToolTip.visible: hovered }
                QQC2.ToolButton { icon.name: "documentinfo"; text: "Ver informe"; visible: rueda.informe.length > 0; onClicked: raiz.verInforme = true }
                QQC2.ToolButton { icon.name: "edit-undo"; text: "Deshacer"; visible: rueda.estado === "hecha"; onClicked: rueda.deshacer()
                                  QQC2.ToolTip.text: "El resultado, a la papelera (Ctrl+Z)"; QQC2.ToolTip.visible: hovered }
            }
        }
    }

    // --- el panel de opciones
    PanelOpciones {
        id: panelOpciones
        sector: raiz.panel
        visible: raiz.panel !== null
        readonly property bool aLaDerecha: raiz.centro.x + raiz.borde + raiz.u + width + raiz.margen <= raiz.width
        x: aLaDerecha ? raiz.centro.x + raiz.borde + raiz.u : Math.max(raiz.margen, raiz.centro.x - raiz.borde - raiz.u - width)
        y: Math.max(raiz.margen, Math.min(raiz.height - height - raiz.margen, raiz.centro.y - height / 2))
        width: ampliado ? raiz.width - raiz.margen * 2 : Math.min(Math.max(raiz.u * 28, raiz.width * 0.32), raiz.width - raiz.margen * 2)
        height: ampliado ? raiz.height - raiz.margen * 2 : Math.min(raiz.u * 40, raiz.height - raiz.margen * 2)
        states: State {
            when: panelOpciones.ampliado
            PropertyChanges { target: panelOpciones; x: raiz.margen; y: raiz.margen }
        }
        onCerrar: { raiz.panel = null; ampliado = false; rueda.limpiarVista(); raiz.forceActiveFocus() }
    }

    // --- el informe de una herramienta de información (metadatos, información de un PDF o un vídeo, sumas…)
    PanelInforme {
        id: panelInforme
        visible: raiz.verInforme && raiz.panel === null
        readonly property bool aLaDerecha: raiz.centro.x + raiz.borde + raiz.u + width + raiz.margen <= raiz.width
        x: aLaDerecha ? raiz.centro.x + raiz.borde + raiz.u : Math.max(raiz.margen, raiz.centro.x - raiz.borde - raiz.u - width)
        y: Math.max(raiz.margen, Math.min(raiz.height - height - raiz.margen, raiz.centro.y - height / 2))
        width: Math.min(Math.max(raiz.u * 26, raiz.width * 0.3), raiz.width - raiz.margen * 2)
        height: Math.min(raiz.u * 34, raiz.height - raiz.margen * 2)
        onCerrar: { raiz.verInforme = false; raiz.forceActiveFocus() }
    }
    Connections {
        target: rueda
        function onTerminado(ok, mensaje) { if (rueda.estado === "informe") raiz.verInforme = true }
    }

    // --- el teclado
    Keys.onPressed: evento => {
        const n = raiz.todos.length
        if (evento.key === Qt.Key_Escape) {
            if (raiz.panel) { raiz.panel = null; panelOpciones.ampliado = false; rueda.limpiarVista() }
            else if (raiz.verInforme) raiz.verInforme = false
            else raiz.cerrar()
        } else if (evento.key === Qt.Key_Right || evento.key === Qt.Key_Down || evento.key === Qt.Key_Tab) {
            if (n) raiz.foco = (raiz.foco + 1) % n
        } else if (evento.key === Qt.Key_Left || evento.key === Qt.Key_Up || evento.key === Qt.Key_Backtab) {
            if (n) raiz.foco = (raiz.foco - 1 + n) % n
        } else if ((evento.key === Qt.Key_Return || evento.key === Qt.Key_Enter) && raiz.foco >= 0 && raiz.foco < n) {
            raiz.elegir(raiz.todos[raiz.foco].s.clave, false)
        } else if (evento.key === Qt.Key_Return || evento.key === Qt.Key_Enter) {
            rueda.abrirPredeterminada()                  // Intro sin nada elegido: con la de siempre (el doble clic de antes)
        } else if ((evento.key === Qt.Key_Menu || evento.key === Qt.Key_Space) && raiz.foco >= 0 && raiz.foco < n) {
            raiz.elegir(raiz.todos[raiz.foco].s.clave, true)
        } else if (evento.key >= Qt.Key_1 && evento.key <= Qt.Key_9 && evento.key - Qt.Key_1 < rueda.interior.length) {
            raiz.elegir(rueda.interior[evento.key - Qt.Key_1].clave, (evento.modifiers & Qt.ShiftModifier) !== 0)
        } else if (evento.key === Qt.Key_Backspace) {
            rueda.volver()
        } else if (evento.key === Qt.Key_Z && (evento.modifiers & Qt.ControlModifier)) {
            rueda.deshacer()
        } else if (evento.key === Qt.Key_V && (evento.modifiers & Qt.ControlModifier)) {
            rueda.pegar()
        } else {
            return
        }
        evento.accepted = true
    }
}
