#!/usr/bin/osascript -l JavaScript
//
// Tint the standard macOS folder icons to a theme's accent and apply them.
//
//   omacos-folders.js <shadow-hex> <highlight-hex> <cache-dir> <folder>::<icns> ...
//   omacos-folders.js --reset <folder> ...
//
// macOS has no API for recolouring Finder folders: AppleAccentColor only takes
// one of eight presets and does not touch the folder artwork at all. So we
// recolour the system icon ourselves and attach it to the folder as a custom
// icon, which is a plain per-folder attribute the user can also clear by hand
// (Get Info, select icon, delete).
//
// Each icon is desaturated and then mapped onto a two-point colour ramp, so the
// folder keeps Apple's shading and gradient instead of turning into a flat
// silhouette.
//
// JXA rather than Swift: no Xcode toolchain required on a fresh machine.

ObjC.import('Cocoa');
ObjC.import('CoreImage');

function ciColor(hex) {
  const r = parseInt(hex.substr(1, 2), 16) / 255,
        g = parseInt(hex.substr(3, 2), 16) / 255,
        b = parseInt(hex.substr(5, 2), 16) / 255;
  return $.CIColor.colorWithRedGreenBlueAlpha(r, g, b, 1.0);
}

// .icns holds several resolutions; take the largest so Finder's biggest icon
// view still looks sharp.
function loadLargest(path) {
  const img = $.NSImage.alloc.initWithContentsOfFile(path);
  if (img.isNil()) return null;
  const reps = img.representations;
  let best = null, bestPx = -1;
  for (let i = 0; i < reps.count; i++) {
    const rep = reps.objectAtIndex(i);
    // JXA hands these back as strings; compare them as numbers or "64" wins.
    const px = parseInt(rep.pixelsWide, 10);
    if (px > bestPx) { bestPx = px; best = rep; }
  }
  return best;
}

function tint(srcIcns, outPng, shadow, highlight) {
  const rep = loadLargest(srcIcns);
  if (!rep) return false;

  const ci = $.CIImage.alloc.initWithBitmapImageRep(rep);

  const mono = $.CIFilter.filterWithName('CIPhotoEffectMono');
  mono.setValueForKey(ci, 'inputImage');

  const ramp = $.CIFilter.filterWithName('CIFalseColor');
  ramp.setValueForKey(mono.outputImage, 'inputImage');
  ramp.setValueForKey(ciColor(shadow), 'inputColor0');
  ramp.setValueForKey(ciColor(highlight), 'inputColor1');

  // CIFalseColor returns an opaque image; punch the original alpha back in so
  // the folder keeps its shape instead of becoming a filled square.
  const masked = $.CIFilter.filterWithName('CISourceInCompositing');
  masked.setValueForKey(ramp.outputImage, 'inputImage');
  masked.setValueForKey(ci, 'inputBackgroundImage');

  const outRep = $.NSCIImageRep.imageRepWithCIImage(masked.outputImage);
  const outImg = $.NSImage.alloc.initWithSize(outRep.size);
  outImg.addRepresentation(outRep);

  const bmp = $.NSBitmapImageRep.imageRepWithData(outImg.TIFFRepresentation);
  const png = bmp.representationUsingTypeProperties($.NSBitmapImageFileTypePNG, $());
  return png.writeToFileAtomically(outPng, true);
}

function applyIcon(pngPath, folder) {
  const img = $.NSImage.alloc.initWithContentsOfFile(pngPath);
  if (img.isNil()) return false;
  return $.NSWorkspace.sharedWorkspace.setIconForFileOptions(img, folder, 0);
}

function resetIcon(folder) {
  return $.NSWorkspace.sharedWorkspace.setIconForFileOptions($(), folder, 0);
}

function run(argv) {
  const fm = $.NSFileManager.defaultManager;

  if (argv[0] === '--reset') {
    let n = 0;
    for (const folder of argv.slice(1)) {
      if (!fm.fileExistsAtPath(folder)) continue;
      if (resetIcon(folder)) n++;
    }
    return String(n);
  }

  const shadow = argv[0], highlight = argv[1], cacheDir = argv[2];
  fm.createDirectoryAtPathWithIntermediateDirectoriesAttributesError(cacheDir, true, $(), null);

  const cache = {};   // icns path -> tinted png, so shared icons render once
  let applied = 0;

  for (const pair of argv.slice(3)) {
    const sep = pair.indexOf('::');
    if (sep < 0) continue;
    const folder = pair.substring(0, sep);
    const icns = pair.substring(sep + 2);

    if (!fm.fileExistsAtPath(folder)) continue;
    if (!fm.fileExistsAtPath(icns)) continue;

    if (!cache[icns]) {
      const base = icns.split('/').pop().replace(/\.icns$/, '');
      const out = cacheDir + '/' + base + '.png';
      if (!tint(icns, out, shadow, highlight)) continue;
      cache[icns] = out;
    }

    if (applyIcon(cache[icns], folder)) applied++;
  }

  return String(applied);
}
