#!/usr/bin/osascript -l JavaScript
//
// Set the desktop picture on every screen.
//
//   omacos-wallpaper.js <image-path>
//   omacos-wallpaper.js --current
//
// Uses NSWorkspace directly rather than telling System Events to do it. The
// AppleScript route needs an Automation grant the user has to click through;
// this API needs nothing, so theme switching stays silent. bin/omacos still
// falls back to System Events if this fails.

ObjC.import('Cocoa');

function run(argv) {
  const ws = $.NSWorkspace.sharedWorkspace;
  const screens = $.NSScreen.screens;

  if (argv[0] === '--current') {
    if (parseInt(screens.count, 10) === 0) return '';
    const url = ws.desktopImageURLForScreen(screens.objectAtIndex(0));
    return url.isNil() ? '' : ObjC.unwrap(url.path);
  }

  const path = argv[0];
  if (!path) throw new Error('usage: omacos-wallpaper.js <image-path>');
  if (!$.NSFileManager.defaultManager.fileExistsAtPath(path)) {
    throw new Error('no such image: ' + path);
  }

  const url = $.NSURL.fileURLWithPath(path);
  // Scale to fill and letterbox with the image's own edge colour, which suits
  // the wide photographic backgrounds the themes ship.
  const opts = $.NSMutableDictionary.alloc.init;
  opts.setObjectForKey($.NSNumber.numberWithInt(1), 'NSWorkspaceDesktopImageScalingKey');
  opts.setObjectForKey($.NSNumber.numberWithBool(true), 'NSWorkspaceDesktopImageAllowClippingKey');

  let set = 0;
  const err = Ref();
  for (let i = 0; i < parseInt(screens.count, 10); i++) {
    if (ws.setDesktopImageURLForScreenOptionsError(url, screens.objectAtIndex(i), opts, err)) {
      set++;
    }
  }
  if (set === 0) throw new Error('could not set desktop image');
  return String(set);
}
