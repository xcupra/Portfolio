package cz.pef.mendelu.examtemplate2024.ui.elements

sealed class BottomNavBarState{

    class NothingChanged() : BottomNavBarState()
    class IndexChanged(val index: Int) : BottomNavBarState()
}

