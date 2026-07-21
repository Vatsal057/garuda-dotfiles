function unMax() {
  const window = workspace.activeWindow;
  const area = workspace.clientArea(KWin.MaximizeArea, window);

  const isMaxed = window.width >= area.width && window.height >= area.height;

  if (window.tile !== null || window.fullScreen || isMaxed) {
    window.fullScreen = false;
    window.setMaximize(false, false);
    window.tile = null;
  } else {
    window.minimized = true;
  }
}

registerShortcut("Unmaximize", "Unmaximize", "Meta+Down", unMax);
