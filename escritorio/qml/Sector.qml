// Sector — un sector anular de la rueda (entre dos radios y dos ángulos) con su icono y su etiqueta en el medio.
// Los ángulos van en grados desde las 3 en punto y en el sentido del reloj, como PathAngleArc.
// Todo color sale del tema: el fondo es el de la ventana con un velo (`tinte` a `velo` de opacidad) encima, el
// resaltado es el acento y la `marca` (un filo en el borde de afuera) es un color de la paleta categórica, si el
// anillo agrupa sectores de varias clases.
import QtQuick
import QtQuick.Shapes
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

Item {
    id: s
    z: resaltado ? 2 : 0                 // la etiqueta del resaltado, encima de los vecinos
    property real cx: 0
    property real cy: 0
    property real radioIn: 0
    property real radioOut: 0
    property real inicio: 0
    property real barrido: 0
    property string icono: ""
    property string etiqueta: ""
    property bool resaltado: false
    property bool enFoco: false          // el teclado está aquí
    property bool apagado: false         // le falta algo a la máquina
    property bool especial: false        // «Más» y «Volver»
    property color tinte: "transparent"  // el velo sobre el fondo del tema (el acento en «Convertir a», el texto afuera)
    property real velo: 0
    property color marca: "transparent"  // el filo de afuera: la clase del sector (PaletaCategorica), si hace falta
    property bool soloIcono: false       // el anillo de las aplicaciones: el icono grande, el nombre en la tarjeta
    property bool marcado: false         // la aplicación de siempre (la que abre Intro)
    property bool forma: true            // la rueda dibuja primero todas las formas y luego todas las etiquetas:
    property bool rotulo: true           // así ninguna forma vecina tapa una etiqueta larga

    readonly property real medio: (inicio + barrido / 2) * Math.PI / 180
    readonly property real radioMedio: (radioIn + radioOut) / 2
    readonly property real cuerda: 2 * radioMedio * Math.sin(Math.min(barrido, 179) * Math.PI / 360)
    // la palabra más larga de la etiqueta, medida en la letra de la rueda (en negrita: la del resaltado)
    TextMetrics {
        id: palabraLarga
        font.pointSize: Kirigami.Theme.smallFont.pointSize
        font.weight: Font.DemiBold
        text: s.etiqueta.split(/\s+/).reduce((a, b) => b.length > a.length ? b : a, "")
    }

    Shape {
        anchors.fill: parent
        visible: s.forma
        preferredRendererType: Shape.CurveRenderer
        // el fondo del tema, opaco: sobre el escritorio atenuado el texto se lee igual en claro y en oscuro
        ShapePath {
            fillColor: Kirigami.Theme.backgroundColor
            strokeColor: "transparent"
            PathAngleArc { centerX: s.cx; centerY: s.cy; radiusX: s.radioOut; radiusY: s.radioOut; startAngle: s.inicio; sweepAngle: s.barrido }
            PathAngleArc { centerX: s.cx; centerY: s.cy; radiusX: s.radioIn; radiusY: s.radioIn; startAngle: s.inicio + s.barrido; sweepAngle: -s.barrido; moveToStart: false }
        }
        // el velo del anillo («Más» y «Volver», un poco más) o el acento si el puntero está encima
        // el foco del teclado, como en las opciones de la familia: teñido del acento y con su borde (antes, un trazo de
        // 2 px del color de foco, más débil que el paso del ratón)
        ShapePath {
            fillColor: s.resaltado ? Kirigami.Theme.highlightColor
                     : s.enFoco ? Kirigami.ColorUtils.tintWithAlpha(Kirigami.Theme.backgroundColor, Kirigami.Theme.highlightColor, 0.26)
                     : s.especial ? Qt.alpha(Kirigami.Theme.textColor, 0.035) : Qt.alpha(s.tinte, s.velo)
            // un anillo de un solo sector (360°) no lleva borde: el trazo cerraría con una raya radial
            strokeColor: s.enFoco && !s.resaltado && s.barrido < 360 ? Kirigami.Theme.highlightColor : "transparent"
            strokeWidth: s.enFoco && !s.resaltado && s.barrido < 360 ? 2 : 0
            Behavior on fillColor { ColorAnimation { duration: Kirigami.Units.shortDuration } }
            PathAngleArc { centerX: s.cx; centerY: s.cy; radiusX: s.radioOut; radiusY: s.radioOut; startAngle: s.inicio; sweepAngle: s.barrido }
            PathAngleArc { centerX: s.cx; centerY: s.cy; radiusX: s.radioIn; radiusY: s.radioIn; startAngle: s.inicio + s.barrido; sweepAngle: -s.barrido; moveToStart: false }
        }
        // la marca de la clase: un filo en el borde de afuera
        ShapePath {
            fillColor: "transparent"
            strokeColor: s.marca
            strokeWidth: s.marca.a > 0 ? Kirigami.Units.smallSpacing * 0.75 : 0
            capStyle: ShapePath.FlatCap
            PathAngleArc { centerX: s.cx; centerY: s.cy; radiusX: s.radioOut - Kirigami.Units.smallSpacing * 0.5; radiusY: radiusX; startAngle: s.inicio + 1; sweepAngle: s.barrido - 2 }
        }
    }

    Column {
        visible: s.rotulo
        x: s.cx + s.radioMedio * Math.cos(s.medio) - width / 2
        y: s.cy + s.radioMedio * Math.sin(s.medio) - height / 2
        spacing: 2
        // a los lados el anillo es angosto en horizontal: el ancho cabe en el sector en ese ángulo
        width: Math.min(s.cuerda - Kirigami.Units.smallSpacing * 2,
                        (s.radioOut - s.radioIn - Kirigami.Units.smallSpacing) / Math.max(Math.abs(Math.cos(s.medio)), 0.4))
        Kirigami.Icon {
            anchors.horizontalCenter: parent.horizontalCenter
            source: s.icono
            width: s.soloIcono ? Kirigami.Units.iconSizes.medium : Kirigami.Units.iconSizes.smallMedium
            height: width
            color: s.resaltado ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.textColor
            isMask: s.resaltado && !s.soloIcono
            opacity: s.apagado && !s.resaltado ? 0.5 : 1      // le falta algo: el icono se apaga, el texto no (se lee)
        }
        Rectangle {                      // la marca de la de siempre
            visible: s.marcado
            anchors.horizontalCenter: parent.horizontalCenter
            width: Kirigami.Units.smallSpacing * 1.5; height: width; radius: width / 2
            color: s.resaltado ? Kirigami.Theme.highlightedTextColor : Kirigami.Theme.highlightColor
        }
        QQC2.Label {
            visible: !s.soloIcono
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: s.etiqueta
            font.weight: s.resaltado || s.enFoco ? Font.DemiBold : Font.Normal
            color: s.resaltado ? Kirigami.Theme.highlightedTextColor : s.apagado ? Kirigami.Theme.disabledTextColor : Kirigami.Theme.textColor
            // entre palabras, nunca a mitad de una («Redimensiona / r»): si la palabra más larga no cabe en el sector, la
            // letra se achica lo justo (hasta un 80 %) para que quepa entera; el resto se reparte en dos líneas
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
            font.pointSize: Kirigami.Theme.smallFont.pointSize * Math.max(0.8, Math.min(1, width / Math.max(1, palabraLarga.advanceWidth)))
        }
    }
}
