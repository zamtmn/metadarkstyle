# MetaDarkStyle

## What is this?

MetaDarkStyle adds dark theme to LCL/QT apps under Windows 10 or later.

## Packages

- `metadarkstyle.lpk` is the base package and contains the basic logic to apply the dark theme.
- `metadarkstyledsgn226.lpk` is for adding dark theme to Lazarus IDE 2.2.6
- `metadarkstyledsgn.lpk` is for adding dark theme to Lazarus IDE trunk (i.e latest version)

<details>
<summary>Screenshots</summary>

![MetaDarkStyle preview](docs/2.png)

![MetaDarkStyle preview](docs/1.png)

</details>

## System requirements

- Windows 10 1809 or later
- FPC 3.2.2 or trunk
- Lazarus 2.2.6 or trunk

## Installation/Updating from older versions

1. To use this package, you will need Lazarus 2.2.6 or trunk on Windows 10
2. If you have the old version of `metadarkstyledsgn` on Lazarus 2.2.6 - uninstall it before you update the package
3. Open `metadarkstyle.lpk` as a package, compile it, and install it
4. If you're using Lazarus 2.2.6, compile and install `metadarkstyledsgn226.lpk`. If you're using Lazarus from trunk, compile and install `metadarkstyledsgn.lpk` instead
5. Restart the IDE and you should be seeing your IDE in dark mode
6. Go to **Tools > Options > Environment > Dark Style** to configure the IDE. Restart Lazarus to apply changes.

**Use light form designer** shows forms in the native Windows light style while the IDE stays dark. **Always use native** prefers native control drawing where available.

## Use in an application

Install `metadarkstyle.lpk` and add `TMetaDarkStyle` from the MetaDarkStyle palette to a data module. In Project Options > Forms, auto-create that module before the main form.

Set `AppMode` and `ColorScheme` in the Object Inspector. The default app mode follows Windows at startup. For a custom palette, set `SchemeFile` to a `.darkstylecolors` file. Relative paths start at the executable's directory.

You can also create the component in Pascal, set its properties, and call `Apply` before creating your forms.

Set `AlwaysUseNative` to prefer native Win32 control drawing where available. On Qt for Windows it keeps the current Qt style and palette.

### Win32 options

The Dark scheme uses Windows checkboxes and radio buttons. Set `CheckMark` to `mcmBold` for a heavier Windows check mark.

`ControlBorderStyle` and `PopupMenuBorderStyle` can inherit the scheme or use Native, Palette, or None. Palette is the built-in default. See the [control border](examples/controlborders) and [popup menu](examples/popupmenuborders) examples.

`TabSurfaceStyle` applies to visible tab strips in Palette and None modes. The built-in schemes default to **Original (no fill)**, with a lighter selected tab and the base page color. **Light fill** carries the selected tab's color across its edge. **Dark fill** matches the selected tab to the page.

Qt uses the scheme colors with its own borders and indicators.

## License

GNU Lesser General Public License as published by the Free Software Foundation either version 2.1
of the License, or (at your option) any later version with the following modification:

As a special exception, the copyright holders of this library give you
permission to link this library with independent modules to produce an
executable, regardless of the license terms of these independent modules,and
to copy and distribute the resulting executable under terms of your choice,
provided that you also meet, for each linked independent module, the terms
and conditions of the license of that module. An independent module is a
module which is not derived from or based on this library. If you modify
this library, you may extend this exception to your version of the library,
but you are not obligated to do so. If you do not wish to do so, delete this
exception statement from your version.
