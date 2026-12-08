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
6) For further configuration, go to **Tools > Options > Enviornment > Dark Style**

### Checkboxes and radio buttons

The built-in **Dark** scheme uses native Windows checkboxes and radio buttons. Custom schemes use MetaDarkStyle controls by default.

In Lazarus, go to **Tools > Options > Environment > Dark Style**. Enable **Bold checkbox check marks** for a heavier mark on Windows-style checkboxes. Restart Lazarus to apply the change.

In a `.darkstylecolors` file, add these settings after `Scheme`:

- `CustomDrawCheckBoxRadioButtons := false;` uses Windows controls.
- `BoldCheckBoxMark := true;` enables bold check marks on Windows-style checkboxes.

Applications can set the same options through `DrawControl`.

### Lazarus component

Install `metadarkstyle.lpk` and add **TMetaDarkStyle** from the **MetaDarkStyle** component palette to the application's first auto-created data module. Put that data module before the main form in **Project Options > Forms**.

Set the app mode, color scheme, checkbox appearance, and border styles in the Object Inspector. To load a `.darkstylecolors` file, set **SchemeFile**. Relative paths start at the application executable's directory. The component applies its settings at startup.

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
