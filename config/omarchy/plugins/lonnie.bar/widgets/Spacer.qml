import QtQuick 6.11  // 6.12 adds a QtQuick Color type that shadows qs.Commons Color
import qs.Ui

BarWidget {
  id: root
  moduleName: "omarchy.spacer"

  readonly property int span: settings && settings.size !== undefined ? Number(settings.size) : 12

  implicitWidth: vertical ? barSize : span
  implicitHeight: vertical ? span : barSize
  visible: span > 0
}
