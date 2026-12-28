package com.tazk.tazk

/** The tasks left today. */
class TazkTasksOnlyWidgetProvider :
    TazkListWidgetProvider(
        list = WidgetList.TASKS,
        titleKey = "tasks_title",
        titleFallback = R.string.widget_tasks_title,
        restingMascot = "mascot/otter-sleep")
