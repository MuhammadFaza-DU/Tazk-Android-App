package com.tazk.tazk

/** What is left of today: tasks first, then habits. */
class TazkTasksHabitsWidgetProvider :
    TazkListWidgetProvider(
        list = WidgetList.TODAY,
        titleKey = "today_title",
        titleFallback = R.string.widget_today_title,
        restingMascot = "mascot/otter-sleep")
