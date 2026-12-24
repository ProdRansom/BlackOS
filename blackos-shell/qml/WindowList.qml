import QtQuick
import org.kde.taskmanager as TaskManager

Item {
    id: wl
    visible: false
    property alias model: tm
    property int count: counter.count

    TaskManager.TasksModel {
        id: tm
        groupMode: TaskManager.TasksModel.GroupDisabled
        sortMode: TaskManager.TasksModel.SortManual
        filterByVirtualDesktop: false
        filterByScreen: false
        filterByActivity: false
        filterNotMinimized: false
    }
    Repeater { id: counter; model: tm; delegate: Item {} }

    function activate(row) { tm.requestActivate(tm.index(row, 0)) }
    function close(row) { tm.requestClose(tm.index(row, 0)) }
    function minimize(row) {
        var ix = tm.index(row, 0)
        if (!tm.data(ix, TaskManager.AbstractTasksModel.IsMinimized)) tm.requestToggleMinimized(ix)
    }
}
