package com.tazk.tazk

/** The habits left today. */
class TazkHabitsOnlyWidgetProvider :
    TazkListWidgetProvider(
        list = WidgetList.HABITS,
        titleKey = "habits_title",
        titleFallback = R.string.widget_habits_title,
        restingMascot = "mascot/otter-water")
