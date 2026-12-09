# MetaDarkStyle Theme Designer

Open `themedesigner.lpi` in Lazarus and run it with the Win32 widgetset.

Choose Dark or CustomDark and click New, or open an existing `.darkstylecolors` file. Select a color to enter a hex value or open the color picker. The Borders tab lists the default and each control type's border style.

Click Clone to save the current theme and any unsaved edits as a separate file. The designer switches to the copy and leaves the original file alone.

Click Preview or press F5 to open the preview. It updates as you edit colors and options. To use the theme in an application, save it and set `TMetaDarkStyle.SchemeFile` to that file.

Saved schemes contain all palette entries and options. Imported colors that refer to Windows system colors are saved as the RGB values currently shown in the designer.
