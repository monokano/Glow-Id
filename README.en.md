![Glow Id icon](img/icon.png)

[日本語](README.md) | **English**

# Glow Id

A desktop app for macOS

## Download

[Glow-Id-341.zip](https://github.com/monokano/Glow-Id/releases/download/3.4.1/Glow-Id-341.zip)
<br>[Release notes](https://github.com/monokano/Glow-Id/releases)

## What it does

Glow Id is a utility app that automatically opens Adobe InDesign files (.indd / .indt / .indb / .indl / .idml) in the same version of InDesign that created them.

An InDesign file cannot be opened in an older version of InDesign. And if you open it in a newer version than the one it was created in, the layout may change. To avoid trouble, you need to know exactly which version created the file and open it in that same version of InDesign.

Glow Id reads the version recorded inside the file, picks the InDesign of the same version, and opens the file in it automatically.

![Glow Id screenshot](img/window-340.png)

## How to use

### Setup

If you associate .indd / .indt / .indb / .indl / .idml files with Glow Id, just double-clicking a file launches Glow Id, which identifies the version and opens the file in the right InDesign.

1. Launch Glow Id and choose "Preferences…" from its Dock menu
2. Under "File association" in the preferences, select Glow Id and click the "Associate" button
3. If the "Import Icons" button is enabled, click it

If this does not change the association, select an .indd file in the Finder, choose "Get Info", select Glow Id under "Open with", and click "Change All…". Do the same for .indt / .indb / .indl / .idml files.

### Use

1. Double-click an .indd / .indt / .indb / .indl / .idml file
2. Glow Id launches and identifies the file's version
	- If an InDesign of the matching version is found, the file opens in it automatically
	- If no InDesign of the matching version is installed, or your confirmation is needed, a notification window appears

For details, choose "Glow Id Help" from Glow Id's Help menu.

## Requirements

macOS 13.5 Ventura or later (Universal Binary)

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
