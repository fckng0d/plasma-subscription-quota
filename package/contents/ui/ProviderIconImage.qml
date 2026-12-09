import QtQuick
import org.kde.ksvg as KSvg

Item {
    id: iconRoot

    enum DisplayContext {
        NormalContext,
        SelectedContext,
        ContrastingContext
    }

    property string iconFile: ""
    property int displayContext: ProviderIconImage.NormalContext

    implicitWidth: 16
    implicitHeight: 16

    KSvg.SvgItem {
        anchors.fill: parent
        svg: KSvg.Svg {
            imagePath: iconRoot.iconFile !== ""
                ? Qt.resolvedUrl("../icons/" + iconRoot.iconFile) : ""
            status: iconRoot.displayContext === ProviderIconImage.SelectedContext
                ? KSvg.Svg.Selected : KSvg.Svg.Normal
            colorSet: iconRoot.displayContext === ProviderIconImage.ContrastingContext
                ? KSvg.Svg.Complementary : KSvg.Svg.Window
        }
    }
}
