# MetaDarkStyle

## What is this?
MetaDarkStyle adds dark theme to LCL/QT apps under Windows 10 or later.

## Packages
- `metadarkstyle.lpk` is the base package and contains the basic logic to apply the dark theme.
- `metadarkstyledsgn226.lpk` is for adding dark theme to Lazarus IDE 2.2.6
- `metadarkstyledsgn.lpk` is for adding dark theme to Lazarus IDE trunk (i.e latest version)

<details>
  <summary>Screenshots/Preview</summary>
  <img src="https://github.com/zamtmn/metadarkstyle/blob/main/docs/2.png" />
  <img src="https://github.com/zamtmn/metadarkstyle/blob/main/docs/1.png" />
</details>

## System requirements
- Windows 10 1809 or later
- FPC 3.2.2 or trunk
- Lazarus 2.2.6 or trunk

## Installation/Updating from older versions
0) To use this package, you will need Lazarus 2.2.6 or trunk on Windows 10
1) If you have the old version of `metadarkstyledsgn` on Lazarus 2.2.6 - uninstall it before you update the package
2) Open `metadarkstyle.lpk` as a package, compile it, and install it
3) If you're using Lazarus 2.2.6, compile and install `metadarkstyledsgn226.lpk`. If you're using Lazarus from trunk, compile and install `metadarkstyledsgn.lpk` instead
5) Restart the IDE and you should be seeing your IDE in dark mode
6) Go to **Tools > Options > Environment > Dark Style** to configure the IDE. Restart Lazarus to apply changes.

### Checkboxes and radio buttons

The built-in **Dark** scheme uses native Windows checkboxes and radio buttons. Custom schemes use MetaDarkStyle controls by default.

Set **Windows check mark** to **Bold** for a heavier mark on Windows-style checkboxes. **Use color scheme** inherits the scheme's choice. The matching component property is **CheckMark**.

In a `.darkstylecolors` file, add these settings after `Scheme`:

- `CustomDrawCheckBoxRadioButtons := false;` uses Windows controls.
- `BoldCheckBoxMark := true;` enables bold check marks on Windows-style checkboxes.

Applications can set the same options through `DrawControl`.

### Lazarus component

Install `metadarkstyle.lpk` and add **TMetaDarkStyle** from the **MetaDarkStyle** component palette to the application's first auto-created data module. Put that data module before the main form in **Project Options > Forms**.

The component configures the application. Lazarus keeps its own settings under **Tools > Options > Environment > Dark Style**.

Set **AppMode** and **ColorScheme** in the Object Inspector. **Allow dark** uses the Windows preference at startup. Set **SchemeFile** to load a custom scheme and use paths relative to the application executable. Explicit component options override the scheme. Apply the theme once, before creating the application's forms.

### Borders

**Control borders** and **Popup menu border** can each use the scheme, native Windows styling, palette colors, or no outline. Palette is the default in the built-in schemes. Control borders respect controls set to have no border. `Colors[COLOR_ACTIVEBORDER]` sets the normal control outline and `Colors[COLOR_HIGHLIGHT]` sets the focused outline where supported.

The [control borders](examples/controlborders) and [popup menu borders](examples/popupmenuborders) examples restart when you apply a setting. Existing scheme files can still use `BorderStyleOverride`. An explicit `ControlBorderStyle` takes precedence.

### Widgetsets

The border and checkbox options apply to Win32. Qt uses the same scheme colors through its Fusion style when dark mode is enabled. It uses Qt's own borders and indicators.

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
