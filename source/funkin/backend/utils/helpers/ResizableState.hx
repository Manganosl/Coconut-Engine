package funkin.backend.utils.helpers;

/**
 * What is this for?
 * Any state that implements this interface will resize depending on the window's scale
 * All the handling is done in EditorScaleMode
 * 
 * This interface is only made so the signal added at Init knows if the state has to be resized or not
 */
interface ResizableState {}