# MetaDarkStyle Theme Designer

Open `themedesigner.lpi` in Lazarus and run it with the Win32 widgetset.

Choose a preset and click New, or open an existing `.darkstylecolors` file. Select a color to enter a hex value or open the color picker. The Controls tab contains the scheme's rendering options.

Click Clone to save the current theme and any unsaved edits as a separate file. The designer switches to the copy and leaves the original file alone.

Click Preview to see the current edits on Lazarus controls. Press F5 to refresh the separate preview window. To use the theme in an application, save it and set `TMetaDarkStyle.SchemeFile` to that file.

Saved schemes contain all palette entries and options. Imported colors that refer to Windows system colors are saved as the RGB values currently shown in the designer.
