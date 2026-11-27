import QtQuick
import "Model.js" as Model

// Epoch-based scheduling avoids negative local-time delays during the repeated
// hour when daylight saving time ends.
Timer {
  id: root
  property int step: 60000
  property date date: new Date()

  function arm() {
    interval = Model.msUntilNextTick(Date.now(), step)
    restart()
  }

  onStepChanged: arm()
  onTriggered: {
    date = new Date()
    arm()
  }
  Component.onCompleted: arm()
}
