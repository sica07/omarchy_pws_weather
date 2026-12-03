import QtQuick
import qs.Ui as Ui

Ui.BarWidget {
  id: root
  moduleName: "omarchy_pws_weather"

  readonly property var panelItem: panelLoader.item
  readonly property bool opened: panelItem ? panelItem.opened === true : false
  readonly property bool popoutSwitchClosing: panelItem ? panelItem.popoutSwitchClosing === true : false

  function injectPanel() {
    var target = panelItem
    if (!target) return
    if ("bar" in target) target.bar = root.bar
    if ("settings" in target) target.settings = root.settings
    if ("anchorItem" in target) target.anchorItem = button
    if ("hostWidget" in target) target.hostWidget = root
  }

  function open() { if (panelItem) panelItem.open() }
  function close() { if (panelItem) panelItem.close() }
  function toggle() { if (panelItem) panelItem.toggle() }
  function refresh() { if (panelItem) panelItem.refresh(true) }
  function closeForPopoutSwitch() { if (panelItem) panelItem.closeForPopoutSwitch() }

  implicitWidth: root.vertical ? root.barSize : button.implicitWidth
  implicitHeight: button.implicitHeight

  onBarChanged: injectPanel()
  onSettingsChanged: injectPanel()

  Loader {
    id: panelLoader
    active: true
    source: Qt.resolvedUrl("Panel.qml")
    visible: false
    onLoaded: {
      root.injectPanel()
      Qt.callLater(function() {
        root.injectPanel()
        if (root.panelItem && !root.panelItem.initialized) root.panelItem.refresh(true)
      })
    }
  }

  Ui.WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    // Keep side bars within their cross-axis width; details stay in the tooltip.
    text: root.vertical
      ? (root.panelItem ? root.panelItem.glyph : "󰖐")
      : (root.panelItem ? root.panelItem.barLabel : "󰖐 —")
    tooltipText: root.panelItem
      ? (root.vertical ? root.panelItem.temperature + " · " : "") + root.panelItem.barTooltip
      : "Omarchy PWS Weather"
    dimmed: root.panelItem ? root.panelItem.loading : false

    onPressed: function(code) {
      if (code === Qt.LeftButton) root.toggle()
      else if (code === Qt.MiddleButton) root.refresh()
      else if (code === Qt.RightButton && root.panelItem) root.panelItem.openStationDashboard()
    }
  }
}
